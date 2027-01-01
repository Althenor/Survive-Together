# Todo tracker

Open items only, in working order. Closed items move to the [version tracker](version-tracker.md).

| ID | Item | Done when | Finding |
|---|---|---|---|
| TODO-10 | Fourth playtest: weapons from the icons with a tool in the free hand, attack speed per level, the larger fortress with our own art and see-through walls, the new character screen, and the Butcher Mole. Also: kissing a frog, the weapon/skill/fortress cards, both factors at the top of the screen, Pop-Up Spikes, the 3D look of walls and towers from every camera direction, the stronger Butcher Mole with its rewards, materials dropped by monsters, and knockback, which never worked before (R13) | The owner has seen each of them work on screen, and the client log shows no Lua error | R7, R11 |
| TODO-11 | Balance Wilson, Willow, Wolfgang and Wurt (the paladin, added for testing). The other characters keep DST's abilities until then; their designs wait in [Backlog doc 03](Backlog/03-character-loadouts-and-weapons.md) | The owner is happy with all four; then the rest are planned | Owner, second playtest |
| TODO-02 | Stress test 100, 200 and 300 enemies. The bot's crowd step ran at full speed (30 updates per second) with all three, on a server without connected players; still open: the same with real players and their screens | Server tick time is recorded for each, and the enemy cap is set from it | R9 |
| TODO-03 | Static arena. Intact walls already stop enemies (test, bot run) | No vanilla set pieces appear; the log shows the arena task set in use | R6, R12 |
| TODO-04 | Custom day clock and `wave_director` | A headless 20-minute simulation meets the level target | R5 |
| TODO-05 | Resolve doc conflicts C1 to C5 | Every row in the conflict tracker is decided | R4 |
| TODO-06 | Run states: prep, siege, won, lost, reset; plus saving | Winning and losing a run are defined (a fallen Citadel only weakens players until dawn, see C12); reload and rejoin keep the build, the gear and the repaired fortress (materials spent on them are lost today) | R8 |
| TODO-07 | Choose which tower goes in a corner | Any tower type can be built in any corner | R7 |
| TODO-08 | Arcane Moon Pylon was designed to hit 3 enemies but hits 1 | It hits 3 (test), or its design is changed | Balance review |
| TODO-09 | Take `prestige.lua` out of the build until after v1.0 | No skin changes any stat | R10 |
| TODO-14 | Repairs at dawn cost materials: half of what building the piece from scratch costs (the prices of all its levels so far, added up). Free for now, see `dawn_repair` in `manifests/fortress.json` | Dawn takes the materials from storage, and it is decided what happens when there are too few and whether destroyed pieces cost the same (test) | Owner, 2026-12-31 |
| TODO-15 | Our own weapon art, realistic but in Don't Starve's style ([drawings](Testing/v0.1.0/P0/art/README.md)). In so far: a knight's sword for the Iron Broadsword, the Halberd after the one in Hamlet, and Wurt's plate armour and open bascinet, all approved by the owner on 2027-01-01, and walls, gates, towers and paving, which are not yet approved. The closed houndskull is finished but nobody gets it yet. Using another mod's art needs its author's permission | The owner approves the look in the game | Owner, 2026-12-31 |
| TODO-16 | Adopt DST's armour and weapons with our own numbers ([list](Testing/v0.1.0/P0/review/equipment.md)). In so far: Football Helmet, Log Suit and Marble Suit in the Forge; Battle Spear, Ham Bat and Morning Star as cards | The owner has played with these six and picked the next ones, and the bot gets one of each | Owner, 2026-12-31 |
| TODO-17 | Towers: start with the Ballista only, and let players choose which tower to build. The other types cost rare materials from the Butcher Mole: gears, moon rocks, steel wool | A new world has Ballistas only; each other type can be built once its rare material is in storage | Owner, 2027-01-01 ("we will do it later") |
