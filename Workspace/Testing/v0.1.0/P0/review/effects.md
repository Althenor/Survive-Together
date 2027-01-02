# Status effects

<!-- GENERATED from manifests/effects.json. Only the "Change to" column is yours to edit. -->

One set of rules for what an attack leaves behind, starting with burning and knockback. Others can join later without new rules.

To change a number, write the new one under "Change to" and run `python Tools/build_defs.py --apply`.

## The effects

| Effect | What it does | State |
|---|---|---|
| Burning | Fire damage every second for a short time | In the game, for monsters and players |
| Knockback | Pushed away from the attack | In the game. Heavy monsters move less |
| Slowed | Walks slower | In the game with its own numbers, to be moved here later: Angry Bee Jar, Wet Goop, Frozen Cannon Grease. The stronger of two slows wins: a weaker one neither slows more nor makes it last longer |
| Stunned | Cannot move or attack | In the game with its own numbers, to be moved here later: Screaming Mandrake |
| Weakened | Takes more damage | In the game with its own numbers, to be moved here later: Weaponized Wet Goop |
| Webbed | Moves and attacks slower | In the game for players: the Spider Queen's webs. Fire takes it off |
| Poisoned | Poison damage every second, longer than burning | In the game for players: the Spider Queen's puddles. It never kills, and fire does not take it off |
| Held | Cannot move until what holds it is destroyed | In the game for monsters and players: the tendrils of The Other Side |

## How far each weapon pushes

In units; a wall piece is 1 unit wide. The Butcher Mole only moves while it is out of its hole.

| Weapon | Look | Strength | Spider | Hound | Clockwork Knight | Butcher Mole |
|---|---|---|---|---|---|---|
| Ham Bat | <img src="https://dontstarve.wiki.gg/images/Ham_Bat.png?5d0157" alt="hambat" height="48"> | 20 | 2.8 | 3.5 | 1.1 | 1.4 |
| Sledgehammer | <img src="../art/sledgehammer.png" alt="st_sledgehammer" height="48"> | 16 | 2.2 | 2.8 | 0.9 | 1.1 |
| Hook Gun | <img src="../art/hook_gun.png" alt="st_hook_gun" height="48"> | 16 | 2.2 | 2.8 | 0.9 | 1.1 |
| Halberd | <img src="../art/halberd.png" alt="st_halberd" height="48"> | 14 | 2.0 | 2.5 | 0.8 | 1.0 |
| Iron Broadsword | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> | 9 | 1.3 | 1.6 | 0.5 | 0.6 |
| Crossbow | <img src="../art/crossbow.png" alt="st_crossbow" height="48"> | 9 | 1.3 | 1.6 | 0.5 | 0.6 |
| Factory Arbalest | <img src="../art/factory_arbalest.png" alt="st_factory_arbalest" height="48"> | 9 | 1.3 | 1.6 | 0.5 | 0.6 |
| Morning Star | <img src="../art/morning_star.png" alt="st_morning_star" height="48"> | 7 | 1.0 | 1.2 | 0.4 | 0.5 |
| Flintlock Repeater | <img src="../art/black_powder_gun.png" alt="st_black_powder_gun" height="48"> | 5.5 | 0.8 | 1.0 | 0.3 | 0.4 |
| Werewolf claws | <img src="https://dontstarve.wiki.gg/images/Hound%27s_Tooth.png?287ed1" alt="houndstooth" height="48"> | 5 | 0.7 | 0.9 | 0.3 | 0.4 |
| Hunter's Longbow | <img src="../art/bow.png" alt="st_bow" height="48"> | 4.5 | 0.6 | 0.8 | 0.3 | 0.3 |
| Battle Spear | <img src="https://dontstarve.wiki.gg/images/Battle_Spear.png?ea18b7" alt="spear_wathgrithr" height="48"> | 4 | 0.6 | 0.7 | 0.2 | 0.3 |
| Black Powder Revolver | <img src="../art/black_powder_revolver.png" alt="st_black_powder_revolver" height="48"> | 4 | 0.6 | 0.7 | 0.2 | 0.3 |
| Fire Brigade Whistle | <img src="../art/fire_brigade_whistle.png" alt="st_fire_brigade_whistle" height="48"> | 4 | 0.6 | 0.7 | 0.2 | 0.3 |
| Ember Fire Staff | <img src="https://dontstarve.wiki.gg/images/Fire_Staff.png?bd547a" alt="firestaff" height="48"> | 3.5 | 0.5 | 0.6 | 0.2 | 0.2 |

## Burning and the Ember Fire Staff

The staff fails on 10% of attacks, and the user catches fire: 2 per second for 3 seconds, 6 in all. Teammates who touch a wall of fire, and everyone who walks over a [Campfire](forge.md), catch fire the same way.

### Burning

`rules.burning`

The same for every source. Burning is fire damage, so fire resistance lowers it. It never crits, never triggers on-hit skills and never kills a player. A target burns once at a time: another hit starts the time again, and the stronger fire counts.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Burns for `burning_seconds` | 3s |  |  |
| Damage per second to monsters `burning_enemy_share` | 10% |  | Of the hit that lit the fire, so it grows with the weapon |
| Damage per second to players `burning_player_damage` | 2 |  | Before armour and fire resistance |

### Knockback

`rules.knockback`

How hard each weapon pushes stays on the weapons page. The stronger of two pushes wins.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Strongest push `most_push` | 22 |  | However many bonuses. However hard the hit |

## What sets monsters on fire

| Item | Look | Chance per hit | Change to | Extra damage on average | Note |
|---|---|---|---|---|---|
| Ember Fire Staff `burning_sources.ember_staff.burn_on_hit` | <img src="https://dontstarve.wiki.gg/images/Fire_Staff.png?bd547a" alt="firestaff" height="48"> | 20% |  | up to +6% |  |
| Fire Brigade Whistle `burning_sources.fire_brigade_whistle.burn_on_hit` | <img src="../art/fire_brigade_whistle.png" alt="st_fire_brigade_whistle" height="48"> | 20% |  | up to +6% |  |
| Hook Gun `burning_sources.hook_gun.burn_on_hit` | <img src="../art/hook_gun.png" alt="st_hook_gun" height="48"> | 20% |  | up to +6% |  |
| Spontaneous Combustion Muffin `burning_sources.spontaneous_muffin.burn_on_hit` | <img src="https://dontstarve.wiki.gg/images/Powdercake.png?51199b" alt="powcake" height="48"> | 20% |  | up to +6% |  |
| Firestarter (Willow's explosions) `burning_sources.willow.burn_on_hit` | <img src="https://dontstarve.wiki.gg/images/Willow%27s_Lighter.png?eca738" alt="lighter" height="48"> | 20% |  | up to +6% | For teammates. Willow's own fire sets monsters on fire more often, see Firestarter |
| Bombard Cannon `burning_sources.bombard.burn_on_hit` | <img src="../art/preview/tower_bombard.png" alt="tower_bombard" height="48"> | 30% |  | up to +9% |  |
| Unlicensed Firewall `burning_sources.unlicensed_firewall.burn_on_hit` | <img src="../art/flame_wall.png" alt="st_flame_wall" height="48"> | 100% |  | up to +30% |  |

## What monsters withstand

Burning lasts shorter and pushes are weaker by this much; 100% is immune, below 0 is worse. Players are not pushed by anything today.

| Item | Look | Withstands | Change to | Note |
|---|---|---|---|---|
| Spider `effect_resists.swarmer.withstands` | <img src="https://dontstarve.wiki.gg/images/Spider.png?71804f" alt="spider" height="48"> | None |  |  |
| Spider Warrior `effect_resists.spider_warrior.withstands` | <img src="https://dontstarve.wiki.gg/images/Spider_Warrior.png?ef1b34" alt="spider_warrior" height="48"> | 20% knockback |  |  |
| Hound `effect_resists.hound.withstands` | <img src="https://dontstarve.wiki.gg/images/thumb/Hound.png/61px-Hound.png?40f531" alt="hound" height="48"> | -25% knockback |  | Light |
| Clockwork Knight `effect_resists.clockwork_knight.withstands` | <img src="https://dontstarve.wiki.gg/images/thumb/Clockwork_Knight.png/29px-Clockwork_Knight.png?221a81" alt="knight" height="48"> | 100% burning, 60% knockback |  | Metal does not burn, and it is heavy |
| Butcher Mole `effect_resists.butcher_mole.withstands` | <img src="https://dontstarve.wiki.gg/images/Moleworm.png?2334f1" alt="mole" height="48"> | 50% burning, 50% knockback |  | Diving into wet soil puts the fire out |
| Crawling Horror `effect_resists.crawling_horror.withstands` | <img src="https://dontstarve.wiki.gg/images/thumb/Crawling_Horror.png/70px-Crawling_Horror.png?27cbf7" alt="crawling_horror" height="48"> | 50% burning |  | A shadow does not burn well |
| Spitter `effect_resists.spider_spitter.withstands` | <img src="https://dontstarve.wiki.gg/images/Spitter.png?472894" alt="spider_spitter" height="48"> | None |  |  |
| Cave Spider `effect_resists.spider_hider.withstands` | <img src="https://dontstarve.wiki.gg/images/Cave_Spider.png?935018" alt="spider_hider" height="48"> | 30% knockback |  | Heavy shell |
| Red Hound `effect_resists.firehound.withstands` | <img src="https://dontstarve.wiki.gg/images/thumb/Red_Hound.png/61px-Red_Hound.png?ea39fe" alt="firehound" height="48"> | 100% burning, -25% knockback |  | Already on fire, and light |
| Clockwork Rook `effect_resists.rook.withstands` | <img src="https://dontstarve.wiki.gg/images/thumb/Clockwork_Rook.png/59px-Clockwork_Rook.png?f241e8" alt="rook" height="48"> | 100% burning, 80% knockback |  | Metal does not burn, and it is very heavy |
| Spider Queen `effect_resists.spiderqueen.withstands` | <img src="https://dontstarve.wiki.gg/images/thumb/Spider_Queen.png/103px-Spider_Queen.png?1bd4d9" alt="spiderqueen" height="48"> | 100% knockback |  | Nothing pushes a wave boss |
| Varg `effect_resists.warg.withstands` | <img src="https://dontstarve.wiki.gg/images/thumb/Varg.png/78px-Varg.png?111af1" alt="warg" height="48"> | 100% knockback |  | Nothing pushes a wave boss |
