# Tools

Setup: `pip install -r Tools/requirements.txt` (installs `lupa`, a Lua runtime for Python).

| Script | Purpose |
|---|---|
| `build_defs.py` | Turn `manifests/*.json` into the game's numbers and the `review/*.md` pages. `--apply` takes the values written under "Change to" in those pages; `--check` only compares |
| `balance.py` | Search for the strongest build of each character in a simulated fight (`balance_sim.lua`, which runs the mod's own Lua) and write `review/character-balance.md`. About a minute. Run it after changing numbers; `build_defs.py` says when the page is out of date |
| `draw_fort.py` | Draw the fortress walls and towers from 3D shapes, once for every camera direction, into the sandbox's `art/` folder. Run `make_art.py` afterwards. Needs Pillow and numpy |
| `find_pictures.py` | Link a picture from the Don't Starve Wiki for every item that uses DST's own art (`art/pictures.json`), for the review pages. Run it after adding such an item. Needs the game and an internet connection |
| `art/draw.py` | Draw our weapons, armour, icons and effects as PNGs into the sandbox's `art/` folder; `--check` compares them with what is there. `art/pen.py` holds the pen and the colours. Run `make_art.py` afterwards. `art/epics.py` draws the concepts for the epic cards, which are not in the game, into `Workspace/Design/concepts/` |
| `art/try_on.py` | Show packed weapons and armour on a character from the installed game, to check size and grip. The picture contains Klei's art: never commit it |
| `make_art.py` | Turn the PNG drawings in the sandbox's `art/` folder into DST art and icons. Needs Pillow 12 or newer |
| `check_lua.py` | G0: compile, check global names, load the entry files, and run `build_defs.py --check` |
| `run_tests.py` | G1: headless tests |
| `playtest_bot.py` | Start a private server where a simulated player gathers, eats, crafts, builds, fights and dies, and tries five characters. Nine servers run side by side (about 1.5 minutes); `--part <name>` runs one, see `PARTS` in the script. It has no screen, so looks and fun still need a person |
| `find_game.py` | Used by other scripts to find the installed game |
| `deploy.py --dst <game>` | Link the sandbox into DST's `mods` folder (symbolic link); dry run unless `--apply` |
| `refresh_dst_names.py --dst <game>` | Re-read the names DST provides; run after a game update |

`build_defs.py`, `check_lua.py` and `run_tests.py` use the newest sandbox unless you pass `--target <sandbox>`.

To run all checks at once: `python .claude/skills/check-and-publish/scripts/checks.py --bot`.

`ds_mod_tools/` is Klei's asset compiler, git-ignored (187 MB). To restore it, clone
`https://github.com/kleientertainment/ds_mod_tools.git` and check out `3fe0cad89848c9d0fca8a4139a0491d188497636`.
