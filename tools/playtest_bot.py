"""Starts a private offline DST server with the linked mod and lets a simulated player test it.

Usage: python tools/playtest_bot.py [--dst "<Don't Starve Together folder>"] [--log <file>]
The bot (tools/bot/bot.lua) gathers, crafts, builds and fights. Fails on any failed step or Lua error.
It uses its own save folder and port, so your worlds are untouched. It has no screen: it cannot judge looks or fun.
"""
import argparse
import json
import re
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

GAME = "steamapps/common/Don't Starve Together"
SERVER = "dontstarve_dedicated_server_nullrenderer_x64.exe"
MOD = "survive_together"
LIMIT = 170  # seconds, for everything


def find_dst():
    import winreg
    with winreg.OpenKey(winreg.HKEY_CURRENT_USER, r"Software\Valve\Steam") as key:
        steam = Path(winreg.QueryValueEx(key, "SteamPath")[0])
    text = (steam / "steamapps/libraryfolders.vdf").read_text(encoding="utf-8")
    for lib in re.findall(r'"path"\s+"([^"]+)"', text):
        if (Path(lib.replace("\\\\", "/")) / GAME).is_dir():
            return Path(lib.replace("\\\\", "/")) / GAME
    sys.exit("FAIL: DST not found, pass --dst")


def write_cluster(root):
    shard = root / "DST" / "Bot" / "Master"
    shard.mkdir(parents=True)
    (shard.parent / "cluster.ini").write_text(
        f"[GAMEPLAY]\ngame_mode = {MOD}\nmax_players = 1\npause_when_empty = false\n\n"
        "[NETWORK]\ncluster_name = bot_test\ncluster_password = bot\noffline_cluster = true\nlan_only_cluster = true\n\n"
        "[MISC]\nconsole_enabled = true\n\n[SHARD]\nshard_enabled = false\nbind_ip = 127.0.0.1\n")
    (shard / "server.ini").write_text(
        "[NETWORK]\nserver_port = 11010\n\n[STEAM]\nmaster_server_port = 27116\nauthentication_port = 8866\n\n[SHARD]\nis_master = true\n")
    (shard / "modoverrides.lua").write_text(f'return {{ ["{MOD}"] = {{ enabled = true }} }}\n')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dst", type=Path)
    ap.add_argument("--log", type=Path, help="also save the full server log here")
    args = ap.parse_args()
    dst = args.dst or find_dst()
    if not (dst / "mods" / MOD / "modmain.lua").exists():
        sys.exit("FAIL: the mod is not linked into DST, run tools/deploy.py first")
    source = (Path(__file__).parent / "bot" / "bot.lua").read_text(encoding="ascii")

    with tempfile.TemporaryDirectory(prefix="st_bot_", ignore_cleanup_errors=True) as tmp:
        write_cluster(Path(tmp))
        proc = subprocess.Popen(
            [str(dst / "bin64" / SERVER), "-offline", "-persistent_storage_root", tmp, "-conf_dir", "DST",
             "-cluster", "Bot", "-shard", "Master", "-console", "-skip_update_server_mods"],
            cwd=dst / "bin64", stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
            creationflags=subprocess.CREATE_NO_WINDOW)
        lines, start, sent_at = [], time.time(), None
        threading.Thread(target=read_lines, args=(proc, lines), daemon=True).start()
        try:
            while time.time() - start < LIMIT and proc.poll() is None:
                time.sleep(0.5)
                text = "\n".join(lines)
                if sent_at is None and re.search(r"Sim paused|Telling Client our new session", text):
                    time.sleep(3)
                    # The game cannot read files outside its own folders, so the bot goes in through the console
                    for i in range(0, len(source), 600):
                        send(proc, f'rawset(_G, "BOT", (rawget(_G, "BOT") or "") .. {json.dumps(source[i:i + 600])})')
                    send(proc, 'assert(loadstring(rawget(_G, "BOT"), "@bot.lua"))()')
                    sent_at = time.time()
                started = re.search(r"\]: BOT (PASS|FAIL|INFO)", text)
                if re.search(r"\]: BOT DONE|LUA ERROR", text) or (sent_at and not started and time.time() - sent_at > 15):
                    time.sleep(1)
                    break
        finally:
            if proc.poll() is None:
                try:
                    send(proc, "c_shutdown(false)")
                    proc.wait(15)
                except (OSError, subprocess.TimeoutExpired):
                    proc.kill()
                    proc.wait(10)

    if args.log:
        args.log.write_text("\n".join(lines), encoding="utf-8")
    found = re.findall(r"\]: BOT ((?:PASS|FAIL|INFO) .*)", "\n".join(lines))
    print("\n".join(found))
    errors = [i for i, line in enumerate(lines) if "LUA ERROR" in line or "stack traceback" in line]
    if errors:
        print("\n".join(lines[max(0, errors[0] - 5):errors[0] + 15]))
    done = any("]: BOT DONE" in line for line in lines)
    failed = sum(f.startswith("FAIL") for f in found) + len(errors) + (not done)
    print(f"BOT {'FAIL' if failed else 'PASS'}: {sum(f.startswith('PASS') for f in found)} steps passed, "
          f"{failed} problems, {time.time() - start:.0f}s" + ("" if done else " (the bot did not finish)"))
    sys.exit(bool(failed))


def read_lines(proc, lines):
    for raw in proc.stdout:
        lines.append(raw.decode(errors="replace").rstrip())


def send(proc, line):
    proc.stdin.write((line + "\n").encode())
    proc.stdin.flush()


main()
