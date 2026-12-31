"""G1: headless Lua tests from <sandbox>/tests/test_*.lua.

Usage: python tools/run_tests.py [--target <sandbox>]
known_bug(id, name, fn) must fail; if it starts passing, the run fails until it is changed to test().
"""
import argparse
import sys
from pathlib import Path

from bench_lua import active_sandbox, lua51

ap = argparse.ArgumentParser()
ap.add_argument("--target", type=Path)
box = (ap.parse_args().target or active_sandbox()).resolve()
files = sorted((box / "tests").glob("test_*.lua"))
if not files:
    sys.exit("FAIL no tests found")
bad = total = 0
for f in files:
    rt = lua51.LuaRuntime()
    rt.globals().SCRIPTS = (box / "bastion_survivors/scripts").as_posix()
    rt.globals().TESTS = (box / "tests").as_posix()
    rt.execute("package.path = SCRIPTS..'/?.lua;'..TESTS..'/?.lua;'..package.path; RESULTS = {}; require('stubs')")
    rt.execute(f.read_text(encoding="utf-8"))
    for r in rt.globals().RESULTS.values():
        total += 1
        ok = bool(r.ok)
        if r.bug:
            status = "FIXED?" if ok else "KNOWN-BUG"
            bad += ok
        else:
            status = "PASS" if ok else "FAIL"
            bad += not ok
        print(f"{status:9} {(r.bug + ' ') if r.bug else ''}{r.name}" + ("" if ok else f"\n          {r.err}"))
print(f"G1 {'FAIL' if bad else 'PASS'}: {total} tests, {bad} unexpected")
sys.exit(bool(bad))
