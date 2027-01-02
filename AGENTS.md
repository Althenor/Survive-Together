# Survive Together: rulebook

A Don't Starve Together (DST) mod. This is a slim version of Software Bench, adapted to Lua and to a prototype.
Start each session with `PROJECT-MEMORY.md` and `Workspace/todo-tracker.md`. The map is in `index.md`.

## Rules

1. **Evidence before claims.** Nothing is "fixed" without a passing test or a server log. Name it in the tracker.
2. **Code lives in the sandbox.** Work in `Workspace/Testing/vX.Y.Z/P#/`. If an approach fails, keep it and start the next `P#`.
3. **Production is earned.** `Workspace/Production/` holds one build that passed G0 to G3 and that the owner approved. Never edit it directly.
4. **One home for numbers.** Balance values live in the sandbox's `manifests/*.json`. `python Tools/build_defs.py` turns them into `scripts/defs/*.lua` and the `review/*.md` pages; never edit the generated Lua. After changing a number, `python Tools/balance.py` updates the comparison of the characters. Only the fortress layout (`defs/pads.lua`) and art (`defs/pad_art.lua`) are written by hand. Design docs explain intent and link to them.
5. **Don't guess.** Mark an unknown engine behaviour or Klei policy `UNKNOWN` and log it. Check the installed game's scripts first.
6. **Conflicts go to the owner.** If two docs disagree, add a row to `Workspace/conflict-tracker.md`; don't pick silently. Its latest decision counts over every other doc.
7. **Backlog is frozen.** Build nothing from `Workspace/Backlog/` until the owner moves it to the todo tracker.
8. **Ask first** before promoting a build, changing the DST install, or publishing to the Workshop.

## Gates

| Gate | Passes when | How |
|---|---|---|
| G0 | Lua compiles, uses only names DST provides, the entry files load, and the manifests, generated Lua and review pages agree; a dedicated server boots without errors | `python Tools/check_lua.py`; `python Tools/playtest_bot.py` boots a private server and plays through the main mechanics |
| G1 | Headless tests pass | `python Tools/run_tests.py` |
| G2 | A simulated 20-minute run stays inside the pacing targets | Not built yet (`TODO-04`) |
| G3 | The 300-enemy server test meets its budget, and a playtest is scored | Partly: the bot's crowd step holds full speed with 300 enemies but no connected players (`TODO-02`); use `Templates/playtest-report.md` |

A `known_bug` test documents an open bug and must fail. When it starts passing, change it to `test`.

## Skills

Steps for work that keeps coming back are in `.claude/skills/`. Read the fitting `SKILL.md` first.

| Skill | For |
|---|---|
| `balance-change` | Measure on a copy, show damage tables, then build |
| `new-item` | Everything a new weapon, skill, Forge item or monster needs |
| `draw-art` | Our drawing style, the scripts, and a preview on a character |
| `check-and-publish` | All checks, documents, private-data scan, commit and push |

## Traps in DST modding

- `modmain.lua` and `modworldgenmain.lua` run in a restricted environment. Reach globals through `GLOBAL.`; `_G` and `tonumber` are not there. Files under `scripts/` do see normal globals.
- `Health:DoDelta` does not fire `attacked`; only the `combat` component does.
- `AddLevelPreInitAny` runs after the task set is chosen, so it cannot change `task_set`.
- Without a connected client, entities on a server fall asleep: nothing moves and animations stop. Tests must call `entity:SetCanSleep(false)`.
- The simulation runs on the server. Clients only see netvars and RPCs.
- DST loses messages that a client sends while its player is still appearing. Repeat them until the server answers (`scripts/say_ready.lua`). The bot has no real client, so it cannot notice this.
- DST ignores `Physics:SetVel` on our monsters. Push them with the motor velocity.
- DST's own character rules still run next to ours: mining, for example, gives Wolfgang strength for a few seconds.
