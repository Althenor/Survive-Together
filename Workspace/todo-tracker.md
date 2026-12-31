# Todo tracker

Open items only, in working order. Closed items move to the [version tracker](version-tracker.md).

| ID | Item | Done when | Finding |
|---|---|---|---|
| TODO-10 | Third playtest: equipped weapons, storage, eating, card time, sword direction, respawn, three character passives, and night waves against an intact fortress | The owner has seen each of them work on screen, and the client log shows no Lua error | R1, R7 |
| TODO-11 | Balance Wilson, Willow and Wolfgang. The other characters keep DST's abilities until then; their designs wait in [Backlog doc 03](Backlog/03-character-loadouts-and-weapons.md) | The owner is happy with all three; then the rest are planned | Owner, second playtest |
| TODO-12 | Build planner in place of DST's skill tree screen: mark wanted skills before a run, and star them on level-up cards | Proposed by the owner as an idea; the design is not agreed yet | Owner, second playtest |
| TODO-02 | Stress test 100, 200 and 300 enemies | Server tick time is recorded for each, and the enemy cap is set from it | R9 |
| TODO-03 | Static arena. Intact walls already stop enemies (test, bot run) | No vanilla set pieces appear; the log shows the arena task set in use | R6, R12 |
| TODO-04 | Custom day clock and `wave_director` | A headless 20-minute simulation meets the level target | R5 |
| TODO-05 | Resolve doc conflicts C1 to C5 | Every row in the conflict tracker is decided | R4 |
| TODO-06 | Run states: prep, siege, won, lost, reset; plus saving | Winning and losing a run are defined (a fallen Citadel only weakens players until dawn, see C12); reload and rejoin keep the build, the gear and the repaired fortress (materials spent on them are lost today) | R8 |
| TODO-07 | Choose which tower goes in a corner | Any tower type can be built in any corner | R7 |
| TODO-08 | Small combat bugs: Mandrake, Wet Goop expiry | Each has a passing test | R11 |
| TODO-09 | Take `prestige.lua` out of the build until after v1.0 | No skin changes any stat | R10 |
