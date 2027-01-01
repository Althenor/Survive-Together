"""Link the active sandbox into DST's mods folder as a symbolic link. Dry run unless --apply.

On Windows this needs Developer Mode or an administrator terminal.

Usage: python Tools/deploy.py --dst "<path to Don't Starve Together>" [--apply]
"""
import argparse
import sys
from pathlib import Path

from bench_lua import active_sandbox

ap = argparse.ArgumentParser()
ap.add_argument("--dst", required=True, type=Path)
ap.add_argument("--apply", action="store_true")
a = ap.parse_args()
src, link = active_sandbox() / "survive_together", a.dst / "mods" / "survive_together"
if not link.parent.is_dir():
    sys.exit(f"no mods folder at {link.parent}")
if link.exists() or link.is_symlink():
    sys.exit(f"{link} already exists (points to {link.resolve()}); remove it yourself first")
print(f"{link}  ->  {src}")
if a.apply:
    try:
        link.symlink_to(src, target_is_directory=True)
    except OSError as e:
        sys.exit(f"could not create the symbolic link: {e}")
    print("linked")
else:
    print("dry run; add --apply to create the link")
