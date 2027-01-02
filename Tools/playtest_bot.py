"""Starts a private offline DST server with the linked mod and lets a simulated player test it.

Usage: python Tools/playtest_bot.py [--dst "<Don't Starve Together folder>"] [--part <name>] [--log <file>]
The bot (Tools/bot/bot.lua) gathers, crafts, builds and fights. Fails on any failed step or Lua error.
The steps are split into parts that do not depend on each other; each runs on its own server at the same time.
Every server has its own save folder and ports, so your worlds are untouched. It has no screen: it cannot judge looks or fun.
"""
import argparse
import json
import re
import subprocess
import sys
import tempfile
import threading
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from find_game import find_dst

SERVER = "dontstarve_dedicated_server_nullrenderer_x64.exe"
MOD = "survive_together"
LIMIT = 180  # seconds for one server
PARTS = {
    "fort": "fortress fort_art doors ring boxes",
    "gather": "climb towers gather backpack tool_fight eat craft upgrade",
    "fight": "upgrade fight siege dawn",
    "waves": "waves mole",
    "crowd": "crowd keep_weapons newcomers bosses winona win",
    "characters": "cards stats firestarter berserk paladin damage_types new_weapons firewall werewolf knockback game_over",
    "skills": "new_skills fort_upgrades other_side",
    "screens": "dst_skills interface frog fires marble bait wall_fire wild respawn",
    "save": "save_out|save_back",  # the server starts a second time with the saved world
}


def write_cluster(root, index):
    shard = root / "DST" / "Bot" / "Master"
    shard.mkdir(parents=True)
    (shard.parent / "cluster.ini").write_text(
        f"[GAMEPLAY]\ngame_mode = {MOD}\nmax_players = 1\npause_when_empty = false\n\n"
        "[NETWORK]\ncluster_name = bot_test\ncluster_password = bot\noffline_cluster = true\nlan_only_cluster = true\n\n"
        "[MISC]\nconsole_enabled = true\n\n[SHARD]\nshard_enabled = false\nbind_ip = 127.0.0.1\n")
    (shard / "server.ini").write_text(
        f"[NETWORK]\nserver_port = {11010 + index}\n\n[STEAM]\nmaster_server_port = {27116 + index}\nauthentication_port = {8866 + index}\n\n[SHARD]\nis_master = true\n")
    # A medium world is ready sooner than a full one; DST often fails to make a small one and starts over
    (shard / "worldgenoverride.lua").write_text('return { override_enabled = true, worldgen_preset = "SURVIVAL_TOGETHER", overrides = { world_size = "medium" } }\n')
    (shard / "modoverrides.lua").write_text(f'return {{ ["{MOD}"] = {{ enabled = true }} }}\n')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dst", type=Path)
    ap.add_argument("--part", choices=PARTS, help="run only this part")
    ap.add_argument("--log", type=Path, help="also save the full server logs here, one file per part")
    args = ap.parse_args()
    dst = args.dst or find_dst()
    if not (dst / "mods" / MOD / "modmain.lua").exists():
        sys.exit("FAIL: the mod is not linked into DST, run Tools/deploy.py first")
    source = (Path(__file__).parent / "bot" / "bot.lua").read_text(encoding="ascii")

    start, parts = time.time(), [args.part] if args.part else list(PARTS)
    with ThreadPoolExecutor(len(parts)) as pool:
        logs = list(pool.map(lambda part: run_server(dst, source, part, list(PARTS).index(part)), parts))
    passed = failed = 0
    for part, lines in zip(parts, logs):
        if args.log:
            args.log.with_name(f"{args.log.stem}-{part}{args.log.suffix}").write_text("\n".join(lines), encoding="utf-8")
        ok, bad = report(part, lines)
        passed, failed = passed + ok, failed + bad
    print(f"BOT {'FAIL' if failed else 'PASS'}: {passed} steps passed, {failed} problems, {time.time() - start:.0f}s")
    sys.exit(bool(failed))


def run_server(dst, source, part, index):
    with tempfile.TemporaryDirectory(prefix="st_bot_", ignore_cleanup_errors=True) as tmp:
        write_cluster(Path(tmp), index)
        lines, runs = [], PARTS[part].split("|")
        for i, steps in enumerate(runs):
            if i:
                lines = [line.replace("BOT DONE", "BOT SAVED") for line in lines]
            lines += play(dst, source, steps, tmp, i + 1 < len(runs))
    return lines


def play(dst, source, steps, folder, save):
    """One server with the world in this folder, and a bot that goes through these steps."""
    proc = subprocess.Popen(
        [str(dst / "bin64" / SERVER), "-offline", "-persistent_storage_root", folder, "-conf_dir", "DST",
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
                send(proc, f'rawset(_G, "BOT_STEPS", "{steps}")')
                send(proc, 'assert(loadstring(rawget(_G, "BOT"), "@bot.lua"))()')
                sent_at = time.time()
            started = re.search(r"\]: BOT (PASS|FAIL|INFO)", text)
            if re.search(r"\]: BOT DONE|LUA ERROR|Server failed to start", text) or (sent_at and not started and time.time() - sent_at > 15):
                time.sleep(1)
                break
    finally:
        if proc.poll() is None:
            try:
                send(proc, f"c_shutdown({str(save).lower()})")
                proc.wait(20)
            except (OSError, subprocess.TimeoutExpired):
                proc.kill()
                proc.wait(10)
    return list(lines)


def report(part, lines):
    found = re.findall(r"\]: BOT ((?:PASS|FAIL|INFO) .*)", "\n".join(lines))
    print(f"--- {part}\n" + "\n".join(found))
    errors = [i for i, line in enumerate(lines) if "LUA ERROR" in line or "stack traceback" in line]
    if errors:
        print("\n".join(lines[max(0, errors[0] - 5):errors[0] + 15]))
    done = any("]: BOT DONE" in line for line in lines)
    if not done:
        print("FAIL this part did not finish")
    return sum(f.startswith("PASS") for f in found), sum(f.startswith("FAIL") for f in found) + len(errors) + (not done)


def read_lines(proc, lines):
    for raw in proc.stdout:
        lines.append(raw.decode(errors="replace").rstrip())


def send(proc, line):
    proc.stdin.write((line + "\n").encode())
    proc.stdin.flush()


main()
