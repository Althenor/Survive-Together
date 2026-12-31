"""Link the active sandbox into DST's mods folder as a junction (Windows). Dry run unless --apply.

Usage: python tools/deploy.py --dst "<path to Don't Starve Together>" [--apply]
"""
import argparse
import subprocess
import sys
from pathlib import Path

from bench_lua import active_sandbox

ap = argparse.ArgumentParser()
ap.add_argument("--dst", required=True, type=Path)
ap.add_argument("--apply", action="store_true")
a = ap.parse_args()
src, link = active_sandbox() / "bastion_survivors", a.dst / "mods" / "bastion_survivors"
if not link.parent.is_dir():
    sys.exit(f"no mods folder at {link.parent}")
if link.exists():
    sys.exit(f"{link} already exists (points to {link.resolve()}); remove it yourself first")
print(f"{link}  ->  {src}")
if a.apply:
    subprocess.run(["cmd", "/c", "mklink", "/J", str(link), str(src)], check=True)
else:
    print("dry run; add --apply to create the link")
