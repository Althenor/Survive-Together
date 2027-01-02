# Review tracker

Permanent: never delete a row, only update its status. Source: project review, 2026-12-31. "Harness" means run
in a stubbed Lua 5.1 runtime, "read" means found by reading the code or Klei's scripts.

| ID | Finding | Evidence | Status |
|---|---|---|---|
| R1 | Both entry files crash on load (`_G`); the tracer handler crashes on `tonumber` | Harness | Fixed in v0.1.0 P0, checked by G0 and a [server boot](Validation/2026-12-31-v0.1.0-server-boot.md); joined by a real client on 2026-12-31 without Lua errors |
| R2 | No version control, tests or log behind the "BUGFIX" comments | Read | Fixed: git, trackers, G0 and G1 exist; G2 and G3 are open as TODO-04 and TODO-02 |
| R3 | Scope far exceeds the code (24 weapons and 68 powerups specified; 4 and 12 built) | Read | Docs 03, 06 and 08 frozen in Backlog |
| R4 | Design docs contradict each other | Read | Open: TODO-05 |
| R5 | Vanilla clock gives a 60s night in an 8-minute day; about level 14 at 20 minutes against a target of 25 to 35 | Calculated upper bound | Open: TODO-04 |
| R6 | Gates and walls have no physics; the arena is procedural and keeps vanilla set pieces | Read | Intact walls stop enemies (test, bot run). The map is open: TODO-03 |
| R7 | `[E]` always sends `ballista`; drafts auto-pick after 5s; two mod settings do nothing; no HUD | Harness (towers), read | Mostly fixed in P0: card panel, HUD, and all four towers buildable (one type per corner). Open: TODO-07 |
| R8 | A fallen Citadel is rebuilt at dawn; no victory state; nothing is saved | Harness (Citadel), read | Rebuilding at dawn is now intended (C12). Winning and saving are built (C101, C139). Still to try with real players: TODO-06 |
| R9 | The 250+ enemy assumption is untested; no pooling; enemies collide with each other | Read | Open: TODO-02 |
| R10 | Skins grant stats and the free unlock is not coded; three descriptions misstate penalties | Read | Open: TODO-09 |
| R11 | Mandrake never triggers from mob hits; Wet Goop never expires; enemies only play `idle`; night hunters ignore adjacent gates | Harness, read (animation) | Spiders now walk, bite and die, and attack gates in their way (tests, server run). Mandrake and Wet Goop work since the balance review (tests). Closed |
| R12 | The custom arena is never used: `Level:ChooseTasks` reads `task_set` before it runs `AddLevelPreInitAny` hooks, so the mod sets it too late | [Server boot](Validation/2026-12-31-v0.1.0-server-boot.md), Klei's `map/level.lua` | Open: TODO-03 |
| R13 | Knockback never moved an enemy, for any weapon: DST ignores `Physics:SetVel` on them | Position measured tick by tick on a test server | Fixed with the motor velocity; the bot measures every weapon's push. Stunned monsters also slid on at their last speed, now fixed and measured. Closed |
| R14 | Near the coast, walls, gates and towers whose spot was in the water were silently left out, which opened the fortress | Bot, in a world whose fortress lay at the coast | Water under and around the fortress is filled in; the bot counts the pieces in every world it plays. Closed |
| R15 | One run of the bot's pickaxe step failed: no pickaxe in the inventory and no shot seen for 6 seconds. It passed in all earlier runs and in 7 more worlds after that | Bot, 2027-01-01 | Open, not explained. The step now prints what the character holds and does |
| R16 | The size of a wave does not depend on the number of players; players who rejoin or join late have no cards | Read ([review](Validation/2027-01-02-critical-review.md), 1 and 2) | Cards: fixed (C139), with tests and a bot run over two server starts. Waves: open, [proposal](Design/13-team-and-long-run.md), after the solo test (C141) |
| R17 | Loaded Maxwell Dice give 240 to 370 gold a minute once the critical chance is far above 100% | Measured in the damage simulation | The owner keeps it for now (C136) |
| R18 | Trampoline Battlements and Frozen Cannon Grease are offered after further copies do nothing; the mod options `hazard_level` and `floating_damage_numbers` are never read | Read | Fixed: both cards end at 3 copies, and the two options are gone |
| R19 | The Butcher Mole's damage and bite speed both grow, about 4 times together by day 20 | Worked out from the rules | The owner keeps it (C136) |
| R20 | Setting and card texts that were wrong, incomplete or unclear: 31 settings and 9 cards | All skills compared with the code, 2027-01-02. For example, the Wet Goop card never showed the chance of further copies, and no tower skill said that the Keep's arrows get it too | Fixed, with a test for the cards whose numbers add up |
