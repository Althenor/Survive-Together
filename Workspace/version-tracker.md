# Version tracker

| Version | Status | Gates |
|---|---|---|
| v0.1.0 | Testing, P0 | G0 and G1 pass. G2 is not built; G3 is partly covered (see [AGENTS.md](../AGENTS.md)) |

## What v0.1.0 contains, round by round

Each round passed G0 and G1 when it was pushed. Numbers as they were then; the current ones are in the [balance review](Testing/v0.1.0/P0/review/README.md).

| Commit | Contents |
|---|---|
| `b04d509` to `2ae4325` | The original prototype, renamed from Bastion Survivors, with the load crashes fixed (R1) and a [server boot](Validation/2026-12-31-v0.1.0-server-boot.md) (closed TODO-01) |
| `07909ff`, `94964de` | After the [first playtest](Validation/2026-12-31-v0.1.0-first-playtest.md): level-up cards, Forge, simpler HUD, ruined fortress repaired with materials, skills unlocked by gathering, visible attacks, spider animations, the playtest bot |
| `ff967ba` | After the [second playtest](Validation/2026-12-31-v0.1.0-second-playtest.md): weapons to equip, material storage, healing food, 60s respawn, 15s cards, passives for Wilson, Willow and Wolfgang, an intact fortress whose walls hold, a penalty while the Citadel is down |
| `5dfc084` | Balance manifests with review pages, axe and pickaxe attacks, working Mandrake and Wet Goop, 30-item backpack and storage box, minimap, skill plan |
| `743089c`, `145fa2a` | DST's own skill bonuses off; materials with weight; hay, wooden and stone walls |
| `e49cf4c`, `9724b13`, `7bc67a7` | Wurt the paladin with a halberd that chops; walls block players, gates open for them, repairs at dawn; tools never wear out; worn armour counts; three armour pieces in the Forge; Battle Spear, Ham Bat and Morning Star |
| `ee5651a`, `0839505`, `7f08dcf`, `0e3e137` | Minimap in the corner, grey icons, growing waves with three new monsters, our own halberd, knight's sword and armour, waves that grow in numbers |
| `184d6bf`, `2256b9b` | Weapons no longer get lost when the inventory is full; click an icon to swap |
| `d2aa9ad` | After the [third playtest](Validation/2027-01-01-v0.1.0-third-playtest.md): weapons outside the inventory, a free hand for tools, attack speed from levels, two speed skills, a 52% larger fortress with our own art, a simpler character screen, the Butcher Mole |
| `eb2d64f` | Weapon, skill and fortress cards, 9 more fortress upgrades, frog kiss, slower monster strength, knockback that works (R13) |
| `da4f074` | Walls and towers in 3D for every camera direction, a stronger mole with rewards, material drops |
| `9387c50`, `24378fa` | Rarity, stacking, unique Houndskull, gift boxes; our own bow and black powder gun |
| `df3f661` | A weapon for each of the four characters, crossbow, hand cannon, revolver, split shots, wall of fire, werewolf |
| `5a7ab4a` | Eight skills from Design 10, a chance-based werewolf with cards of his own, starting equipment on the skill plan, character balance |
| `e955536`, `857af97`, `a9fe94a` | Halberd skills, jamming guns, cleaning oil; claws in rows, Studded Collar, visible auras; Wilson's steadier guns |
| `e2de637`, `d63034f` | Copies of three skills raise only their chance; Wilson's bullets go through three enemies; pictures on the review pages |
| `4724c93`, `d77fe9f`, `ecfc7d2` | The stronger push wins (closed TODO-22); a staff that burns its user and loses the shot; Willow resists fire; Wolfgang's 60-item backpack makes him stronger |
| `0a2d5c5` | Sledgehammer +35% and Halberd +25% attack speed per level. 90 tests, 238 bot steps |
| `ac47a92` | Proposal for damage types, burning and knockback; documents brought up to date |
| `30dec3e` | Our own Morning Star; Willow resists 90% of fire; the drawing scripts and four project skills in the repo; `tools` renamed to `Tools`. 90 tests, 238 bot steps |
| `2a6a578` | The Hand Cannon becomes the Hook Gun: 180 damage every 4 seconds, wider blast, a hook on the drawing. 90 tests, 238 bot steps |
| `e541639` | Damage types, resistances, burning and weight against knockback in the game; Torch Stand and Campfire in the Forge; cooked food; a page with the game rules; six own skill pictures. 101 tests, 248 bot steps |
| `7c43498` | Wilson's beard grows for ten nights instead of three, in smaller steps, and is lost when he dies. 101 tests, 249 bot steps |
| `9a5e2d7` | Fourth playtest: the Keep shoots, a treasure box, gold for restoring the Keep, a sales stall, a hearth that smokes food, cards that heal, bring materials or collect gems, the Crawling Horror, no melee through walls, the mole stays outside, fewer drops. 114 tests, 274 bot steps |
| `fc0c7f1` | Fifth playtest: the Keep in five levels from hay to gold, solid and with room for four on top; Ballistas in hay, wood and stone, other towers from cards; both boxes can be built up and broken; burning walls, rain, Suspicious Marble, wild creatures fought, the mole inside the walls, a bigger sales stall, cards turned down with a right-click, Torch Stands that explode. 127 tests, 329 bot steps |
| `002df4e` | The game can be lost: a fallen Keep is patched up without gold only once, then "Game Over" on a black screen. 128 tests, 335 bot steps |
| `30dc572` | Sixth playtest: surviving wave 100 wins; destroyed walls, gates and towers can be rebuilt at once; Ballistas need no card up to stone; treasure chests removed; U instead of E; pierogi fill the stomach; rotten food holds monsters up; the mole grows; the Crawling Horror disappears after lighting a fire; more room on the character screen; a wave plan to review. 132 tests, 343 bot steps |
| `c35d6f4` | Sales stall: levels 2 to 6 for gold, berries from level 1, key B, a table of what each level sells. 133 tests, 344 bot steps |
| `681c1b7` | Sales stall: watermelon from level 2, carrots from level 4. Extra bullets deal 20% instead of 35% and make guns jam more. 134 tests, 344 bot steps |
| `5931136` | Wilson's guns jam 0.5% less per team level; Morning Clean-Up Crew brings in gems at dawn. 135 tests, 348 bot steps |
| `60c22a8` | Review page for characters: everything that belongs to each one, with pictures. No change to the game. 135 tests; the bot was not run |
| `12d6b19` | Guns are weaker at close range: half damage next to the shooter, all of it at full range. Extra bullets weaken guns against bosses. Willow's burning enemies may explode. One explosion effect for Willow, torches and rubble. Epic tier for the traits, and health, hunger and backpack on the characters page. 139 tests, 353 bot steps |
| `0873e7c` | The Butcher Mole's growth also counts for XP and the time between bites, and it can leave gold nuggets. Backpack size and health for each character: Wilson 20 items, Willow 15, Wolfgang 250 health, Wurt 200. Hunger halves Wolfgang's extra damage, and the werewolf's kills feed him. Fire runs along hay walls, and bosses stop for rotten food. Pictures on the character comparison. 140 tests, 359 bot steps |
| `e6b278b` | The Ballista Spire shoots within 270 degrees and no longer back into the fortress. 141 tests, 361 bot steps |
| `1231f46` | Walls and gates do 10 damage to an enemy that bites them, not 15. The sales stall and the Cosy Hearth cost gold to build: their cards bring the plans. 142 tests, 363 bot steps |
| `NEXT` | Extra fireballs of Echoing Fire Alarm trigger on-hit skills half as often, and no fireball flies through an enemy (C181, C182). 188 tests, 455 bot steps |
| `8004a2c` | The Flintlock Repeater and Buy One Bullet weaker, jams cost 2 seconds, Torch Stands draw twice as many monsters, no wetness meter (C176 to C180). 187 tests; 454 bot steps, passed over several runs: two parts ran out of time in the full run, and the roof step once met a jam, so its jams are off now |
| `c1b4544` | After the [seventh playtest](Validation/2027-01-02-v0.1.0-seventh-playtest.md): the Butcher Mole throws stones, also at the Keep, and comes at most 3 times a wave; the Spider Queen with 8,000 health, poison and spikes; dying bites; space picks up gems and gifts; right-click buys; four unique drops (C167 to C175). 186 tests, 454 bot steps |
| `e53f6c2` | New card Brine-Pickled Cucumbers: more health and a full heal (C166). 178 tests, 438 bot steps |
| `8fe6ecd` | The stronger of two slows wins (C165). 177 tests, 436 bot steps |
| `ac28b35` | Level-up cards open again in the real game (R21), the mod has its own picture and description, the character selection shows our own texts and starting weapons, and the Butcher Mole only gets stronger when it is killed. The werewolf has a faint glow. A deep check fixed the fortress's health when its maximum changes (R22) and the place of revival (R23), and took the unused skin bonuses out (R10). 176 tests, 435 bot steps |
| `e5bf919` | Dawn waits until a boss is dead, with a Horror Night warning; The Other Side with tendrils drawn and animated for this mod, and three gardening cards; Winona's weak spots; the Factory Arbalest deals 25% more to bosses; new monsters come earlier (waves 11, 14, 16); all monsters are saved; the [first epic cards](Design/14-first-epic-cards.md) as a proposal with concept drawings; the Clockwork Rook from wave 16 breaks any wall at once; iron, and materials that only some monsters leave; walls of fire are 6 to 12 units long, make critical hits and hurt everyone equally, with the new card Retroactive Permit; a fifth of every hit goes to the tendril that holds its target; the whistle has no flame any more and The Other Side a new picture. the werewolf has long claws on both hands. 173 tests, 432 bot steps |
| `65754f7` | A run can be left and continued, and who comes back keeps their build. Spitter, Cave Spider, Red Hound, and the bosses Spider Queen and Varg. The Crossbow against big enemies. Winona with the Factory Arbalest. Two cards end at 3 copies, two dead options are gone. A [proposal](Design/13-team-and-long-run.md) for bigger teams and the long run. 161 tests, 410 bot steps |
| `a015a90` | Winning after wave 20 for testing, extra bullets that can miss, corrected texts on cards and pages, an orange Echoing Fire Alarm, closed TODO-08 (the Moon Pylon already jumps to 3 enemies, with a test), unique abilities for all bosses in the wave plan, the [critical review](Validation/2027-01-02-critical-review.md), and the [marksman proposal](Design/12-marksmen.md) |
| `3de0bf2` | After night 10, dawn rebuilds destroyed pieces for gold only; by hand, materials or gold do it. Beefalo-Wool Insulation covers the whole fortress, 15% a copy, at most 10. 144 tests, 367 bot steps |
