"""Where Don't Starve Together is installed: asks Steam."""
import re
import sys
from pathlib import Path

GAME = "steamapps/common/Don't Starve Together"


def find_dst():
    import winreg
    with winreg.OpenKey(winreg.HKEY_CURRENT_USER, r"Software\Valve\Steam") as key:
        steam = Path(winreg.QueryValueEx(key, "SteamPath")[0])
    text = (steam / "steamapps/libraryfolders.vdf").read_text(encoding="utf-8")
    for lib in re.findall(r'"path"\s+"([^"]+)"', text):
        if (Path(lib.replace("\\\\", "/")) / GAME).is_dir():
            return Path(lib.replace("\\\\", "/")) / GAME
    sys.exit("FAIL: DST not found, pass --dst")
