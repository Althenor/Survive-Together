# Todo tracker

Open items only, in working order. Closed items move to the [version tracker](version-tracker.md).

| ID | Item | Done when | Finding |
|---|---|---|---|
| TODO-10 | Second playtest: cards, Forge, HUD, fortress, attack animations | The owner has seen each of them work on screen, and the client log shows no Lua error | R1, R7 |
| TODO-02 | Stress test 100, 200 and 300 enemies | Server tick time is recorded for each, and the enemy cap is set from it | R9 |
| TODO-03 | Static arena with solid gates and walls. The fortress exists, but enemies still walk through it | Enemies cannot pass an intact wall; no vanilla set pieces appear; the log shows the arena task set in use | R6, R12 |
| TODO-04 | Custom day clock and `wave_director` | A headless 20-minute simulation meets the level target | R5 |
| TODO-05 | Resolve doc conflicts C1 to C5 | Every row in the conflict tracker is decided | R4 |
| TODO-06 | Run states: prep, siege, won, lost, reset; plus saving | The Citadel falling ends the run; reload and rejoin keep the build, the gear and the repaired fortress (materials spent on them are lost today) | R8 |
| TODO-07 | Choose which tower goes in a corner; review the 5s card timer | Any tower type can be built in any corner; the owner has decided the timer | R7 |
| TODO-08 | Small combat bugs: Mandrake, Wet Goop expiry, night hunters | Each has a passing test | R11 |
| TODO-09 | Take `prestige.lua` out of the build until after v1.0 | No skin changes any stat | R10 |
