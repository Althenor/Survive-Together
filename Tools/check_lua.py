"""G0: every Lua file compiles, uses only names DST provides, and the entry files load. The balance numbers
in manifests/, scripts/defs/ and review/ agree.

Usage: python Tools/check_lua.py [--target <sandbox>]
Entry files are loaded with stubbed engine calls, so this does not replace a real game boot.
"""
import argparse
import json
import sys
from pathlib import Path

import build_defs
from bench_lua import ENV_FILE, Scanner, active_sandbox, lua51

ap = argparse.ArgumentParser()
ap.add_argument("--target", type=Path)
mod = (ap.parse_args().target or active_sandbox()).resolve() / "survive_together"
names = json.loads(ENV_FILE.read_text(encoding="utf-8"))
mod_env, script_globals = set(names["mod_env"]), set(names["script_globals"])
errors = []
scanner = Scanner()
files = sorted(mod.rglob("*.lua"))
if not files:
    sys.exit(f"FAIL no Lua files in {mod}")

for path in files:
    rel = path.relative_to(mod).as_posix()
    try:
        reads, writes = scanner.globals_of(path.read_bytes(), rel)
    except SyntaxError as e:
        errors.append(f"syntax: {e}")
        continue
    if rel == "modinfo.lua":
        continue
    allowed = mod_env if rel in ("modmain.lua", "modworldgenmain.lua") else script_globals
    for name, line in sorted(reads.items()):
        if name not in allowed and name not in writes:
            errors.append(f"{rel}:{line}: '{name}' is not provided by DST here")

LOAD = r"""
return function(src, name, scripts, env_names)
  package.path = scripts .. "/?.lua;" .. package.path
  local function noop() end
  local function new() return {} end
  function Class(ctor)
    local c = {}; c.__index = c
    return setmetatable(c, {__call = function(_, ...) local o = setmetatable({}, c); ctor(o, ...); return o end})
  end
  TheNet = {IsDedicated = function() return false end}
  TheInput = {AddKeyDownHandler = noop}
  TheSim, AllPlayers, SpawnPrefab, STRINGS, TUNING = {}, {}, noop, {NAMES = {}, ACTIONS = {}}, {}
  State, EventHandler, ActionHandler = noop, noop, noop -- stategraph.lua
  ACTIONS = {DROP = {}, DEPLOY = {}}
  package.preload["widgets/redux/characterselect"] = function() return {} end -- a Klei file that modmain changes
  WORLD_TILES = setmetatable({}, {__index = function() return 1 end})
  local env = {}
  for n in env_names:gmatch("%S+") do
    local g = rawget(_G, n)
    if g == nil then g = noop end
    env[n] = g
  end
  env.GLOBAL, env.env, env.AddAction = _G, env, new
  local f, e = loadstring(src, "@" .. name)
  if not f then return e end
  setfenv(f, env)
  local ok, err = pcall(f)
  return ok and "" or tostring(err)
end
"""
for entry in ("modmain.lua", "modworldgenmain.lua"):
    load = lua51.LuaRuntime().execute(LOAD)
    err = load((mod / entry).read_text(encoding="utf-8"), entry, (mod / "scripts").as_posix(), " ".join(mod_env))
    if err:
        errors.append(f"load: {err}")

if (mod.parent / "manifests").is_dir():
    errors += build_defs.run(mod.parent, "check")

for e in errors:
    print("FAIL", e)
print(f"G0 {'FAIL' if errors else 'PASS'}: {len(files)} files, {len(errors)} errors (names from DST build {names['dst_build']})")
sys.exit(bool(errors))
