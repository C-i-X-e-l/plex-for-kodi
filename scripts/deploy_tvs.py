#!/usr/bin/env python3
"""
Build and deploy script.plexmod (PM4K Modern Fork) to local Android TV / Shield
Kodi instances via ADB, plus optional SMB backup share copy.

Reads device list from `local_tvs.json` (git-ignored) or `--targets`.

Example `local_tvs.json`:
{
  "share_dir": "\\\\media\\Backup\\Kodi\\cixel",
  "devices": [
    {"name": "Family Room Shield", "target": "10.10.10.42:5555", "package": "org.xbmc.kodi"},
    {"name": "Living Room Shield", "target": "10.10.10.43:5555", "package": "org.xbmc.kodi"}
  ]
}

Usage:
    .venv\\Scripts\\python.exe scripts\\deploy_tvs.py
    .venv\\Scripts\\python.exe scripts\\deploy_tvs.py --no-restart
    .venv\\Scripts\\python.exe scripts\\deploy_tvs.py --targets 10.10.10.42:5555 10.10.10.43:5555
"""
from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tarfile
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_kodi_repo import build_kodi_repo  # noqa: E402
from build_zip import ADDON_ID, REPO_ROOT, iter_addon_files, read_addon_version  # noqa: E402

DEFAULT_CONFIG = REPO_ROOT / "local_tvs.json"


def find_adb() -> str:
    candidate = os.path.join(
        os.environ.get("LOCALAPPDATA", ""),
        "Android",
        "Sdk",
        "platform-tools",
        "adb.exe",
    )
    if os.path.isfile(candidate):
        return candidate
    found = shutil.which("adb")
    if found:
        return found
    raise FileNotFoundError("adb executable not found in PATH or Android SDK platform-tools")


def run_adb(adb: str, target: str, *args: str, check: bool = True) -> subprocess.CompletedProcess:
    cmd = [adb, "-s", target, *args]
    return subprocess.run(cmd, capture_output=True, text=True, check=check)


def build_tarball(out_dir: Path, version: str) -> Path:
    out_dir.mkdir(parents=True, exist_ok=True)
    tar_path = out_dir / f"{ADDON_ID}-{version}.tar.gz"
    count = 0
    seen_dirs: set[str] = set()
    with tarfile.open(tar_path, "w:gz", format=tarfile.GNU_FORMAT) as tf:
        def ensure_dir(dir_posix: str) -> None:
            if not dir_posix or dir_posix == "." or dir_posix in seen_dirs:
                return
            parent = Path(dir_posix).parent.as_posix()
            if parent and parent != ".":
                ensure_dir(parent)
            dti = tarfile.TarInfo(dir_posix)
            dti.type = tarfile.DIRTYPE
            dti.mode = 0o755
            dti.uid = 0
            dti.gid = 0
            tf.addfile(dti)
            seen_dirs.add(dir_posix)

        for full, rel in iter_addon_files():
            arc_path = Path(ADDON_ID) / rel
            ensure_dir(arc_path.parent.as_posix())
            ti = tf.gettarinfo(str(full), arcname=arc_path.as_posix())
            ti.uid = 0
            ti.gid = 0
            ti.uname = ""
            ti.gname = ""
            ti.mode = 0o644
            with open(full, "rb") as fh:
                tf.addfile(ti, fh)
            count += 1
    size_mb = tar_path.stat().st_size / (1024 * 1024)
    print(f"Built {tar_path.name} ({count} files, {size_mb:.2f} MB)")
    return tar_path


def probe_writable(adb: str, target: str, addons_dir: str) -> bool:
    probe = f"{addons_dir}/.adb_write_probe"
    res = run_adb(
        adb,
        target,
        "shell",
        f"touch '{probe}' 2>/dev/null && rm -f '{probe}' && echo OK || echo RO",
        check=False,
    )
    return "OK" in (res.stdout or "")


def fix_update_source_to_fork(adb: str, target: str, kodi_root: str) -> bool:
    settings_path = f"{kodi_root}/userdata/addon_data/{ADDON_ID}/settings.xml"
    res = run_adb(adb, target, "shell", f"cat '{settings_path}' 2>/dev/null", check=False)
    content = res.stdout or ""
    if not content:
        return False
    # Only switch default="true" beta/repository entries; preserve explicit user choices
    updated, n = re.subn(
        r'(<setting id="update_source" default="true">)(beta|stable|repository)(</setting>)',
        r"\1fork\3",
        content,
    )
    if n == 0:
        return False
    tmp_local = REPO_ROOT / "dist" / f".settings_{target.replace(':', '_')}.xml"
    tmp_local.write_text(updated, encoding="utf-8", newline="\n")
    try:
        run_adb(adb, target, "push", str(tmp_local), settings_path, check=True)
    finally:
        tmp_local.unlink(missing_ok=True)
    return True


def deploy_device(
    adb: str,
    device: dict,
    version: str,
    addon_zip: Path,
    repo_zip: Path,
    tar_path: Path,
    *,
    allow_restart: bool = True,
    force_launch: bool = False,
    fix_update_source: bool = True,
) -> tuple[str, str]:
    name = device.get("name", device["target"])
    target = device["target"]
    pkg = device.get("package", "org.xbmc.kodi")
    kodi_root = f"/sdcard/Android/data/{pkg}/files/.kodi"
    addons_dir = f"{kodi_root}/addons"

    subprocess.run([adb, "connect", target], capture_output=True, text=True, check=False)
    state = run_adb(adb, target, "get-state", check=False)
    if state.returncode != 0 or "device" not in (state.stdout or ""):
        return ("OFFLINE", f"{name} ({target}): could not connect via ADB")

    # Verify Kodi package exists
    pkg_check = run_adb(adb, target, "shell", f"pm path {pkg}", check=False)
    if pkg_check.returncode != 0 or "package:" not in (pkg_check.stdout or ""):
        return ("SKIPPED", f"{name} ({target}): package {pkg} not installed")

    # Always drop repo installer zip into /sdcard/Download for convenience
    run_adb(adb, target, "push", str(repo_zip), f"/sdcard/Download/{repo_zip.name}", check=False)

    if not probe_writable(adb, target, addons_dir):
        # Android 14+ restricts ADB writes inside .kodi/addons; stage zips in /sdcard/Download
        run_adb(adb, target, "push", str(addon_zip), f"/sdcard/Download/{addon_zip.name}", check=True)
        return (
            "STAGED",
            f"{name} ({target}): Android scoped storage blocks direct write; "
            f"pushed {addon_zip.name} + {repo_zip.name} to /sdcard/Download/ "
            f"(install once via Kodi -> Install from zip file)",
        )

    pid_res = run_adb(adb, target, "shell", f"pidof {pkg}", check=False)
    was_running = bool((pid_res.stdout or "").strip())
    if was_running:
        if not allow_restart:
            return ("SKIPPED", f"{name} ({target}): Kodi is running and --no-restart was set")
        run_adb(adb, target, "shell", f"am force-stop {pkg}", check=True)
        time.sleep(1.5)

    remote_tar = f"/data/local/tmp/{ADDON_ID}.tar.gz"
    run_adb(adb, target, "push", str(tar_path), remote_tar, check=True)

    install_cmd = (
        f"set -e; "
        f"rm -rf '{addons_dir}/.{ADDON_ID}.staging' '{addons_dir}/.{ADDON_ID}.bak'; "
        f"mkdir -p '{addons_dir}/.{ADDON_ID}.staging'; "
        f"tar -xzf '{remote_tar}' -C '{addons_dir}/.{ADDON_ID}.staging'; "
        f"if [ -d '{addons_dir}/{ADDON_ID}' ]; then mv '{addons_dir}/{ADDON_ID}' '{addons_dir}/.{ADDON_ID}.bak'; fi; "
        f"mv '{addons_dir}/.{ADDON_ID}.staging/{ADDON_ID}' '{addons_dir}/{ADDON_ID}'; "
        f"rm -rf '{addons_dir}/.{ADDON_ID}.staging' '{addons_dir}/.{ADDON_ID}.bak' '{remote_tar}'"
    )
    run_adb(adb, target, "shell", install_cmd, check=True)

    switched_updater = False
    if fix_update_source:
        switched_updater = fix_update_source_to_fork(adb, target, kodi_root)

    # Verify installed version (skip <?xml version="1.0"?>)
    ver_res = run_adb(
        adb, target, "shell", f"head -n 6 '{addons_dir}/{ADDON_ID}/addon.xml'", check=True
    )
    m = re.search(r'<addon\b[^>]*\bversion="([^"]+)"', ver_res.stdout or "", flags=re.DOTALL)
    installed_ver = m.group(1) if m else "unknown"
    if installed_ver != version:
        return ("ERROR", f"{name} ({target}): expected {version}, found {installed_ver}")

    relaunched = False
    if was_running or force_launch:
        run_adb(
            adb,
            target,
            "shell",
            f"monkey -p {pkg} -c android.intent.category.LEANBACK_LAUNCHER 1",
            check=False,
        )
        relaunched = True

    notes = [f"v{installed_ver}"]
    if switched_updater:
        notes.append("update_source->fork")
    if relaunched:
        notes.append("Kodi restarted")
    return ("INSTALLED", f"{name} ({target}): " + ", ".join(notes))


def main() -> int:
    parser = argparse.ArgumentParser(description="Build and deploy PM4K Modern Fork to local Android TVs.")
    parser.add_argument("--config", default=str(DEFAULT_CONFIG), help="Path to local_tvs.json")
    parser.add_argument("--targets", nargs="*", help="Override ADB targets (e.g. 10.10.10.42:5555)")
    parser.add_argument("--no-restart", action="store_true", help="Skip TVs where Kodi is currently running")
    parser.add_argument("--launch", action="store_true", help="Launch Kodi on all installed TVs afterward")
    parser.add_argument("--no-share", action="store_true", help="Skip copying zips to configured share_dir")
    parser.add_argument("--skip-build", action="store_true", help="Reuse existing dist/ artifacts")
    args = parser.parse_args()

    cfg = {}
    cfg_path = Path(args.config)
    if cfg_path.is_file():
        cfg = json.loads(cfg_path.read_text(encoding="utf-8"))

    if args.targets:
        devices = [{"name": t, "target": t, "package": "org.xbmc.kodi"} for t in args.targets]
    else:
        devices = cfg.get("devices", [])
    if not devices:
        print(f"No devices configured. Create {DEFAULT_CONFIG} or pass --targets.", file=sys.stderr)
        return 1

    dist_dir = REPO_ROOT / "dist"
    version = read_addon_version()
    if args.skip_build:
        addon_zip = dist_dir / f"{ADDON_ID}-{version}.zip"
        repo_zip = dist_dir / "repository.cixel.plexmod-1.0.0.zip"
        tar_path = dist_dir / f"{ADDON_ID}-{version}.tar.gz"
        if not tar_path.is_file():
            tar_path = build_tarball(dist_dir, version)
    else:
        addon_zip, repo_zip = build_kodi_repo(dist_dir / "kodi-repo", dist_dir)
        tar_path = build_tarball(dist_dir, version)

    share_dir = cfg.get("share_dir")
    if share_dir and not args.no_share:
        share_path = Path(share_dir)
        if share_path.is_dir():
            shutil.copy2(addon_zip, share_path / addon_zip.name)
            shutil.copy2(repo_zip, share_path / repo_zip.name)
            print(f"Copied {addon_zip.name} and {repo_zip.name} -> {share_dir}")
        else:
            print(f"Warning: share_dir not reachable: {share_dir}", file=sys.stderr)

    adb = find_adb()
    print(f"\nDeploying {ADDON_ID} v{version} to {len(devices)} TV(s)...")
    errors = 0
    for dev in devices:
        status, msg = deploy_device(
            adb,
            dev,
            version,
            addon_zip,
            repo_zip,
            tar_path,
            allow_restart=not args.no_restart,
            force_launch=args.launch,
        )
        print(f"  [{status}] {msg}")
        if status == "ERROR":
            errors += 1

    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
