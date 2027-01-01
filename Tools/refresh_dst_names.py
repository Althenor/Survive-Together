"""Record which Lua names DST provides, read from an installed game. Read-only on the game.

Usage: python Tools/refresh_dst_names.py --dst "<path to Don't Starve Together>"
Re-run after a game update. Only names are stored, no Klei code.
"""
import argparse
import json
import re
import zipfile
from pathlib import Path

from bench_lua import ENV_FILE, Scanner

args = argparse.ArgumentParser()
args.add_argument("--dst", required=True, type=Path)
dst = args.parse_args().dst

with zipfile.ZipFile(dst / "data/databundles/scripts.zip") as z:
    files = {n: z.read(n) for n in z.namelist() if n.endswith(".lua")}

mods = files["scripts/mods.lua"].decode(errors="replace")
body = mods[mods.index("local env =", mods.index("CreateEnvironment")):]
env = set(re.findall(r"^\s*(\w+)\s*=", body[body.index("{"):body.index("\n\t}")], re.M))
env |= set(re.findall(r"\benv\.(\w+)\s*=", body[:body.index("return env")]))
env |= set(re.findall(r"\benv\.(\w+)\s*=", files["scripts/modutil.lua"].decode(errors="replace")))

scanner, names, skipped = Scanner(), set(), []
for name, src in files.items():
    try:
        reads, writes = scanner.globals_of(src, name)
        names |= reads.keys() | writes.keys()
    except SyntaxError:
        skipped.append(name)

ENV_FILE.write_text(json.dumps({
    "dst_build": (dst / "version.txt").read_text().strip(),
    "mod_env": sorted(env), "script_globals": sorted(names), "unparsed_files": skipped,
}, indent=1) + "\n", encoding="utf-8", newline="\n")
print(f"{len(env)} mod-env names, {len(names)} script globals, {len(skipped)} unparsed -> {ENV_FILE.name}")
