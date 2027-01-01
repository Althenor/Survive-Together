"""Every check of the mod. The quick ones run side by side; with --bot the real-engine bot follows.

  python .claude/skills/check-and-publish/scripts/checks.py [--bot]
"""
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[4]
QUICK = {"manifests": ["build_defs.py", "--check"], "G0": ["check_lua.py"], "G1": ["run_tests.py"], "drawings": ["art/draw.py", "--check"]}


def start(args):
    return subprocess.Popen([sys.executable, str(ROOT / "Tools" / args[0]), *args[1:]], cwd=ROOT, text=True, encoding="utf-8", errors="replace",
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT)


def finish(name, process, quiet):
    lines = [x for x in process.communicate()[0].splitlines() if x and not x.startswith(quiet)]
    print(f"{'PASS' if process.returncode == 0 else 'FAIL'}  {name}: " + "\n      ".join(lines[-30:] or ["all good"]))
    return process.returncode == 0


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    running = {name: start(args) for name, args in QUICK.items()}
    good = all([finish(name, process, ("PASS ", "same ")) for name, process in running.items()])
    if good and "--bot" in sys.argv:
        good = finish("bot", start(["playtest_bot.py"]), ("PASS", "INFO", "---"))
    elif "--bot" in sys.argv:
        print("SKIP  bot: fix the quick checks first")
    sys.exit(0 if good else 1)


if __name__ == "__main__":
    main()
