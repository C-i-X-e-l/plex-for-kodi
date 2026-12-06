#!/usr/bin/env python3
"""
Build an installable Kodi addon zip (script.plexmod-<version>.zip) and optionally
push the unpacked addon directly to an Android TV / Shield Kodi install via ADB.

Usage:
    .venv\\Scripts\\python.exe scripts\\build_zip.py
    .venv\\Scripts\\python.exe scripts\\build_zip.py --adb 10.10.10.42:5555
"""
from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
ADDON_ID = "script.plexmod"

EXCLUDED_DIRS = {
    ".git",
    ".github",
    ".idea",
    ".vscode",
    ".claude",
    ".venv",
    ".pytest_cache",
    "__pycache__",
    "tests",
    "scripts",
    "docs",
    "dist",
}

EXCLUDED_FILES = {
    ".gitignore",
    ".gitattributes",
    "pytest.ini",
    "TESTING_SQUAD.md",
    "fixRepo.py",
    "TexturePacker.exe",
    "packtex.bat",
}


def read_addon_version() -> str:
    root = ET.parse(REPO_ROOT / "addon.xml").getroot()
    return root.attrib.get("version", "0.0.0")


def iter_addon_files():
    for root, dirs, files in os.walk(REPO_ROOT):
        rel_root = Path(root).relative_to(REPO_ROOT)
        # Skip excluded top-level or nested directories
        dirs[:] = [
            d for d in sorted(dirs)
            if d not in EXCLUDED_DIRS and not d.endswith(".egg-info")
        ]
        for fn in sorted(files):
            if fn in EXCLUDED_FILES or fn.endswith((".pyc", ".pyo", ".zip")):
                continue
            full = Path(root) / fn
            rel = rel_root / fn
            # Do not package locally compiled 1080i/*.xml; PM4K compiles on device from templates/
            if (
                rel.parts[:4] == ("resources", "skins", "Main", "1080i")
                and len(rel.parts) == 5
                and fn.endswith(".xml")
            ):
                continue
            yield full, rel


def build_zip(out_dir: Path) -> Path:
    version = read_addon_version()
    out_dir.mkdir(parents=True, exist_ok=True)
    zip_path = out_dir / f"{ADDON_ID}-{version}.zip"
    count = 0
    with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for full, rel in iter_addon_files():
            arcname = Path(ADDON_ID) / rel
            zf.write(full, arcname.as_posix())
            count += 1
    size_mb = zip_path.stat().st_size / (1024 * 1024)
    print(f"Built {zip_path} ({count} files, {size_mb:.2f} MB)")
    return zip_path


def deploy_adb(zip_path: Path, target: str) -> None:
    adb = os.path.join(
        os.environ.get("LOCALAPPDATA", ""),
        "Android",
        "Sdk",
        "platform-tools",
        "adb.exe",
    )
    if not os.path.exists(adb):
        adb = "adb"
    remote_zip = f"/sdcard/Download/{zip_path.name}"
    subprocess.run([adb, "connect", target], check=False)
    subprocess.run([adb, "-s", target, "push", str(zip_path), remote_zip], check=True)
    print(f"Pushed {zip_path.name} to {target}:{remote_zip}")
    print("Install in Kodi via Settings -> Add-ons -> Install from zip file -> External Storage -> Download.")


def main() -> int:
    parser = argparse.ArgumentParser(description="Package PM4K fork into an installable Kodi zip.")
    parser.add_argument("--out", default=str(REPO_ROOT / "dist"), help="Output directory (default: dist/)")
    parser.add_argument("--adb", default="", help="Optional ADB target (e.g. 10.10.10.42:5555) to push zip")
    args = parser.parse_args()

    zip_path = build_zip(Path(args.out))
    if args.adb:
        deploy_adb(zip_path, args.adb)
    return 0


if __name__ == "__main__":
    sys.exit(main())
