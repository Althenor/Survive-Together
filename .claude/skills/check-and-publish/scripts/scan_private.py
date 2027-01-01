"""Look for private data in what is about to be committed. Exit code 1 if there is any.

Searches the staged lines and file names for the computer's user name, the git email, local paths and secrets.
More words, one per line, can stand in .claude/private-words.txt, which git ignores.
"""
import getpass
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[4]
PATTERNS = [r"[A-Z]:[\\/]+(Users|Steam|AI)", r"/[a-z]/(Users|AI)", r"/home/\w+", r"api[_-]?key\s*[=:]", r"password\s*[=:]\s*\S{6}", r"secret\s*[=:]", r"gh[pousr]_\w{20}", r"-----BEGIN", r"[\w.+-]+@(gmail|outlook|hotmail|icloud|proton)\."]


def git(*args):
    return subprocess.run(["git", *args], cwd=ROOT, capture_output=True).stdout.decode("utf-8", "replace")


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    words = {getpass.getuser(), git("config", "user.email").strip()}
    extra = ROOT / ".claude/private-words.txt"
    words |= set(extra.read_text(encoding="utf-8").split()) if extra.exists() else set()
    # the first five letters also find other forms of a name
    look = re.compile("|".join(PATTERNS + [re.escape(w if "@" in w else w[:5]) for w in words if len(w) > 3]), re.I)
    file, found = "", []
    for line in git("diff", "--cached", "--text", "--unified=0").splitlines():
        if line.startswith("+++ "):
            file = line[6:]
            if look.search(file):
                found.append(f"file name: {file}")
        elif line.startswith("+") and look.search(line) and "scan_private.py" not in file:
            found.append(f"{file}: {line[1:160].strip()}")
    print("\n".join(found) or "PASS: nothing private in the staged changes")
    sys.exit(1 if found else 0)


if __name__ == "__main__":
    main()
