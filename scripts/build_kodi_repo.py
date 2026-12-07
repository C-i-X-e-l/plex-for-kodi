#!/usr/bin/env python3
"""
Build a self-contained Kodi addon repository for C-i-X-e-l/plex-for-kodi.

Produces:
  - <out_repo>/zips/script.plexmod/script.plexmod-<version>.zip (+ addon.xml, artwork)
  - <out_repo>/zips/repository.cixel.plexmod/repository.cixel.plexmod-<repo_ver>.zip
  - <out_repo>/zips/addons.xml and addons.xml.md5
  - <out_repo>/repository.cixel.plexmod-<repo_ver>.zip (convenience copy)
  - <dist_dir>/script.plexmod-<version>.zip and repository.cixel.plexmod-<repo_ver>.zip

Usage:
    .venv\\Scripts\\python.exe scripts\\build_kodi_repo.py
"""
from __future__ import annotations

import argparse
import hashlib
import os
import shutil
import stat
import subprocess
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_zip import ADDON_ID, REPO_ROOT, build_zip, read_addon_version  # noqa: E402

REPO_ADDON_ID = "repository.cixel.plexmod"
REPO_ADDON_VERSION = "1.0.0"
GITHUB_OWNER = "C-i-X-e-l"
GITHUB_REPO = "plex-for-kodi"
KODI_REPO_BRANCH = "kodi-repo"


def make_repo_addon_xml() -> str:
    raw_base = (
        f"https://raw.githubusercontent.com/{GITHUB_OWNER}/{GITHUB_REPO}/"
        f"{KODI_REPO_BRANCH}/zips"
    )
    return (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
        f'<addon id="{REPO_ADDON_ID}" name="PM4K Modern Fork Repository" '
        f'version="{REPO_ADDON_VERSION}" provider-name="{GITHUB_OWNER}">\n'
        '    <extension point="xbmc.addon.repository" name="PM4K Modern Fork Kodi Repo">\n'
        '        <dir minversion="19.0.0">\n'
        f'            <info compressed="false">{raw_base}/addons.xml</info>\n'
        f'            <checksum>{raw_base}/addons.xml.md5</checksum>\n'
        f'            <datadir zip="true">{raw_base}/</datadir>\n'
        '        </dir>\n'
        '    </extension>\n'
        '    <extension point="xbmc.addon.metadata">\n'
        '        <summary lang="en_GB">PM4K Modern (Vertical) Fork Repository</summary>\n'
        '        <description lang="en_GB">Automatic Kodi updates for the Modern (Vertical) fork of PlexMod for Kodi.</description>\n'
        '        <platform>all</platform>\n'
        '        <assets>\n'
        '            <icon>icon.png</icon>\n'
        '            <fanart>fanart.png</fanart>\n'
        '        </assets>\n'
        '    </extension>\n'
        '</addon>\n'
    )


def strip_xml_declaration(xml_text: str) -> str:
    lines = xml_text.strip().splitlines()
    if lines and lines[0].lstrip().startswith("<?xml"):
        lines = lines[1:]
    return "\n".join(lines).strip()


def build_repo_addon_zip(dest_zip: Path, repo_addon_xml: str) -> Path:
    dest_zip.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(dest_zip, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        zf.writestr(f"{REPO_ADDON_ID}/addon.xml", repo_addon_xml.encode("utf-8"))
        icon_src = REPO_ROOT / "icon2.png"
        if icon_src.is_file():
            zf.write(icon_src, f"{REPO_ADDON_ID}/icon.png")
        fanart_src = REPO_ROOT / "fanart.png"
        if fanart_src.is_file():
            zf.write(fanart_src, f"{REPO_ADDON_ID}/fanart.png")
    return dest_zip


def _rmtree_force(path: Path) -> None:
    if not path.exists():
        return

    def _on_err(func, p, _exc):
        try:
            os.chmod(p, stat.S_IWRITE)
            func(p)
        except OSError:
            pass

    shutil.rmtree(path, onerror=_on_err)


def build_kodi_repo(out_repo: Path, dist_dir: Path) -> tuple[Path, Path]:
    _rmtree_force(out_repo)
    zips_root = out_repo / "zips"
    addon_dir = zips_root / ADDON_ID
    repo_dir = zips_root / REPO_ADDON_ID
    addon_dir.mkdir(parents=True, exist_ok=True)
    repo_dir.mkdir(parents=True, exist_ok=True)

    # 1. Build script.plexmod-<version>.zip into dist_dir and copy into repo
    addon_zip = build_zip(dist_dir)
    shutil.copy2(addon_zip, addon_dir / addon_zip.name)
    addon_xml_text = (REPO_ROOT / "addon.xml").read_text(encoding="utf-8")
    (addon_dir / "addon.xml").write_text(addon_xml_text, encoding="utf-8")
    for art in ("icon2.png", "fanart.png"):
        src = REPO_ROOT / art
        if src.is_file():
            shutil.copy2(src, addon_dir / art)

    # 2. Build repository.cixel.plexmod-<ver>.zip
    repo_addon_xml = make_repo_addon_xml()
    repo_zip_name = f"{REPO_ADDON_ID}-{REPO_ADDON_VERSION}.zip"
    repo_zip_dist = dist_dir / repo_zip_name
    build_repo_addon_zip(repo_zip_dist, repo_addon_xml)
    shutil.copy2(repo_zip_dist, repo_dir / repo_zip_name)
    shutil.copy2(repo_zip_dist, out_repo / repo_zip_name)
    (repo_dir / "addon.xml").write_text(repo_addon_xml, encoding="utf-8")
    if (REPO_ROOT / "icon2.png").is_file():
        shutil.copy2(REPO_ROOT / "icon2.png", repo_dir / "icon.png")
    if (REPO_ROOT / "fanart.png").is_file():
        shutil.copy2(REPO_ROOT / "fanart.png", repo_dir / "fanart.png")

    # 3. Generate addons.xml + addons.xml.md5
    addons_xml = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
        "<addons>\n"
        f"{strip_xml_declaration(repo_addon_xml)}\n"
        f"{strip_xml_declaration(addon_xml_text)}\n"
        "</addons>\n"
    )
    addons_xml_bytes = addons_xml.encode("utf-8")
    (zips_root / "addons.xml").write_bytes(addons_xml_bytes)
    md5_hex = hashlib.md5(addons_xml_bytes).hexdigest()
    (zips_root / "addons.xml.md5").write_text(md5_hex, encoding="utf-8")

    # 4. Minimal index.html for Kodi HTTP source browsing
    version = read_addon_version()
    index_html = (
        "<!DOCTYPE html>\n"
        "<html><head><meta charset=\"utf-8\"><title>PM4K Modern Fork Kodi Repo</title></head>\n"
        "<body><h1>PM4K Modern Fork Kodi Repo</h1><ul>\n"
        f"<li><a href=\"{repo_zip_name}\">{repo_zip_name}</a></li>\n"
        f"<li><a href=\"zips/{ADDON_ID}/{addon_zip.name}\">{addon_zip.name}</a> (v{version})</li>\n"
        "</ul></body></html>\n"
    )
    (out_repo / "index.html").write_text(index_html, encoding="utf-8")

    print(f"Built Kodi repo in {out_repo} (addon={version}, md5={md5_hex})")
    print(f"Repo installer zip: {repo_zip_dist}")
    return addon_zip, repo_zip_dist


def publish_kodi_repo(out_repo: Path, remote: str = "origin", branch: str = KODI_REPO_BRANCH) -> None:
    remote_url = subprocess.check_output(
        ["git", "-C", str(REPO_ROOT), "remote", "get-url", remote],
        text=True,
    ).strip()
    version = read_addon_version()
    git_dir = out_repo / ".git"
    _rmtree_force(git_dir)
    subprocess.run(["git", "-C", str(out_repo), "init", "-b", branch], check=True)
    # Copy local repo author identity if configured
    for key in ("user.name", "user.email"):
        val = subprocess.run(
            ["git", "-C", str(REPO_ROOT), "config", "--get", key],
            capture_output=True,
            text=True,
            check=False,
        ).stdout.strip()
        if val:
            subprocess.run(["git", "-C", str(out_repo), "config", key, val], check=True)
    subprocess.run(["git", "-C", str(out_repo), "add", "-A"], check=True)
    subprocess.run(
        ["git", "-C", str(out_repo), "commit", "-m", f"Publish Kodi repository for {ADDON_ID} {version}"],
        check=True,
    )
    subprocess.run(
        ["git", "-C", str(out_repo), "push", "--force", remote_url, f"HEAD:refs/heads/{branch}"],
        check=True,
    )
    _rmtree_force(git_dir)
    print(f"Published Kodi repo branch '{branch}' to {remote_url}")


def main() -> int:
    parser = argparse.ArgumentParser(description="Build Kodi repository layout for PM4K Modern Fork.")
    parser.add_argument("--out-repo", default=str(REPO_ROOT / "dist" / "kodi-repo"))
    parser.add_argument("--dist", default=str(REPO_ROOT / "dist"))
    parser.add_argument("--publish", action="store_true", help="Force-push orphan kodi-repo branch to origin")
    parser.add_argument("--remote", default="origin", help="Git remote to publish kodi-repo to (default: origin)")
    args = parser.parse_args()
    out_repo = Path(args.out_repo)
    build_kodi_repo(out_repo, Path(args.dist))
    if args.publish:
        publish_kodi_repo(out_repo, remote=args.remote)
    return 0


if __name__ == "__main__":
    sys.exit(main())
