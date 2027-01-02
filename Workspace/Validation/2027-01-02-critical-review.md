# Critical review up to wave 20

2027-01-02, at `3de0bf2`. Sources: the code, the tests, the bot, and the damage simulation with random builds. "Measured" and "read" say how a finding was made. Nothing here had been fixed when this was written.

## What works

The loop is complete: gather, build, fight, pick cards, lose or win. Each character plays differently, and the fortress gives a reason to go home. All tests and bot steps pass. The problems below are about playing longer, and with more people.

## Short run: what spoils the first 20 waves

| # | Finding | Evidence | Recommendation |
|---|---|---|---|
| 1 | **The number of players changes nothing.** Every player adds cards and damage, and fortress cards add up, but the wave is the same for one player and for four | Read: neither the wave nor the spawning code looks at it | More monsters for each further player, about 60%, and health per player for bosses |
| 2 | **Nothing is saved except materials.** After a restart the world is at wave 1. Who leaves and comes back, or joins late, starts with a level 1 weapon and no cards | Read, not tried with a second player | Save the run; give late players cards for the levels they missed. 20 waves are 2.7 hours without a break |
| 3 | **The night is 12% of the day.** 60 seconds of 8 minutes. The first night alone gives up to 6 to 9 level-ups with 15 seconds of choosing each, and a respawn also takes 60 seconds, so who dies misses the night | Measured (simulation), read | Nights of 120 seconds, days of 5 minutes: more fighting in less time |
| 4 | **The Butcher Mole grows twice:** in damage and in bite speed. About 27 visits by day 20, then 68 damage every 0.42 seconds. A character with 150 health dies in about a second | Worked out from the rules | Keep the growth in health and XP, and stop damage at double |
| 5 | **Weapon cards run dry.** The own weapon is at its top after 4 upgrades, usually by level-up 5, if its card is always taken. After that one of three cards offers weapons that are worse | Measured: 4 of 26 weapon cards help the own weapon | Give other weapons a job. The Crossbow against bosses is the first: [proposal](../Design/12-marksmen.md) |
| 6 | **Three skills are in every best build:** Magnifying Glass, Wet Goop and Spontaneous Combustion Muffin. Damage to one enemy grows up to 5 times between 10 and 20 cards | Measured (character balance) | A limit of 5 copies for the Magnifying Glass, and a look at the other two afterwards |
| 7 | **Loaded Maxwell Dice print money.** From a critical chance above 100% on: 240 to 370 gold a minute with 6 Magnifying Glasses and 3 Dice. A whole wave brings about 120 | Measured | At most 30 gold a night from the Dice |
| 8 | **Cards that do nothing.** Trampoline Battlements and Frozen Cannon Grease reach their limit after 2 or 3 copies but are still offered | Read | A limit on copies, as Beefalo-Wool has |
| 9 | **The roof of the Keep is too safe.** Nobody up there can be hurt, and monsters go for the treasure box, which comes back for free | Read | Bosses reach the roof, and the Spider Queen's web does it first |
| 10 | **Wilson starts too weak:** 42 damage per second against a crowd, the others 205 to 281 | Measured | A stronger level 1 Flintlock, same top level |

Smaller: the mod options "hazard level" and "floating damage numbers" do nothing (read). Night-Shift Masons and tower range have no limit. Two of the towers that need plans, the Moon Pylon (51) and the Bombard (54), deal less damage per second to one enemy than the free stone Ballista (88).

## Long run: after wave 20

- **Numbers stop counting.** At most 250 monsters live at a time. At wave 20 that many arrive within 10 seconds, so later waves have to differ in kind, not in number.
- **Strength hardly grows:** x1.2 at wave 20, x1.3 at most, while players grow without limit.
- **Players run out of goals.** Weapons end at level 5 to 7 and the Keep at level 5. Epic cards and bosses' unique materials fit here.
- **Joined players are untested:** full speed with 250 monsters, and climbing the Keep (TODO-02, TODO-25).

## Bosses

New on the [wave plan](../Testing/v0.1.0/P0/review/wave_plan.md): one unique ability and one way to beat it for each of the ten, with numbers for the first two.

- **Health per player.** With today's fixed 4,000 a team of four needs 3 to 6 seconds of hits for the Spider Queen.
- **They must survive dawn.** Today every monster becomes calm at dawn, after 60 seconds.
- **Spider Queen first.** Her webs need enemy projectiles and a slow on players, which the game does not have yet. Spitters and later bosses use the same.

## Recommended order

1. Small repairs: 4, 7, 8 and the two dead options.
2. Monsters and boss health per player (1), and rejoining without losing the build (part of 2).
3. Spider Queen, and the Crossbow as the weapon against her.
4. Play to wave 20, with at least two players, before anything else is balanced.
5. Saving, then Varg and the new monsters, then Winona.
