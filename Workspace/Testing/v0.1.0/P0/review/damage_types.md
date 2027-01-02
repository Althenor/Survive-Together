# Damage types and resistances

<!-- GENERATED from manifests/damage_types.json. Only the "Change to" column is yours to edit. -->

One system for everything that hurts: each attack has one damage type, and characters, armour, monsters and walls each resist some types and are weak to others.

To change a number, write the new one under "Change to" and run `python Tools/build_defs.py --apply`.

## The six types

| Type | What it is | Weapons | Skills and traits | Fortress | Monsters | Special attacks |
|---|---|---|---|---|---|---|
| Blade | Swords, axes and claws | Iron Broadsword, Halberd, Werewolf claws | None yet | Blade-Whirl Bastion | Butcher Mole, Varg | None yet |
| Blunt | Hammers, clubs, kicks and falling stone | Sledgehammer, Ham Bat, Morning Star | None yet | Explosive Rubble, Gunpowder-Filled Torches | Clockwork Knight, Clockwork Rook | Butcher Mole's stones |
| Piercing | Arrows, bolts, bullets, spikes, stings and bites | Hook Gun, Battle Spear, Hunter's Longbow, Crossbow, Factory Arbalest, Flintlock Repeater, Black Powder Revolver | Angry Bee in a Mason Jar | Ballista Spire, Gate spikes, Pop-Up Spikes, Fortress Keep | Spider, Spider Warrior, Hound, Spitter, Cave Spider, Red Hound, Spider Queen | Spider Queen's spikes |
| Fire | Fire staffs, explosions and walls of fire | Hook Gun, Ember Fire Staff, Fire Brigade Whistle | Spontaneous Combustion Muffin, Unlicensed Firewall, Firestarter (Willow's explosions) | Bombard Cannon, Gunpowder-Filled Torches | None yet | None yet |
| Arcane | Lightning, moonlight and holy light | None yet | Volt Goat Static Socks, Holy Smackdown | Arcane Moon Pylon | Crawling Horror | None yet |
| Poison | The Spider Queen's puddles | None yet | None yet | None yet | None yet | Spider Queen's poison |

Skills that add shots, jumps or swings to a weapon have the type of that weapon. This is separate from the weapon's school (Sword, Bow, Gun, Magic), which still decides which skills work with it.

## Who resists what

Plus means less damage taken, minus means more. Empty means normal damage.

|  | Blade | Blunt | Piercing | Fire | Arcane | Poison |
|---|---|---|---|---|---|---|
| **Characters** |  |  |  |  |  |  |
| Wilson |  |  |  |  |  |  |
| Willow |  |  |  | +90% |  |  |
| Wolfgang |  | +20% |  |  |  |  |
| Wurt |  |  |  | -20% | +20% |  |
| Winona |  |  |  |  |  |  |
| **Armour** |  |  |  |  |  |  |
| Knight's Plate | +15% |  |  |  |  |  |
| Bascinet | +10% |  |  |  |  |  |
| Houndskull Helmet | +15% |  | +15% |  |  |  |
| Football Helmet |  | +15% |  |  |  |  |
| Log Suit |  |  | +15% | -25% |  |  |
| Marble Suit | +20% | -15% | +20% |  |  |  |
| **Monsters** |  |  |  |  |  |  |
| Spider |  |  |  | -20% |  |  |
| Spider Warrior |  | +20% |  | -20% |  |  |
| Hound |  |  |  |  |  |  |
| Clockwork Knight | +30% | -30% | +30% | +30% | -30% |  |
| Butcher Mole |  | +25% |  | -20% |  |  |
| Crawling Horror | +20% |  |  |  | -25% |  |
| Spitter |  |  |  | -20% |  |  |
| Cave Spider | +20% | -25% | +20% |  |  |  |
| Red Hound |  |  |  | +75% |  |  |
| Clockwork Rook | +30% | -30% | +30% | +30% | -30% |  |
| Spider Queen |  | +10% |  | -20% |  |  |
| Varg |  | +15% |  |  |  |  |
| **Walls, gates and towers** |  |  |  |  |  |  |
| Hay |  |  |  | -50% |  |  |
| Wood |  |  |  | -25% |  |  |
| Stone | +50% | -25% |  | +50% |  |  |

## How it is worked out

1. Armour works as today and lowers every type of damage: damage x 100 / (100 + armour).
2. All resistances of the target to this type are added up, and kept between 90% and -50%.
3. The damage is multiplied by (1 - that sum).
4. An attack with two types deals half of its damage with each.
5. While it rains, all fire damage is multiplied by 0.5. Walls burn slower at the same rate, and lose less when a neighbour burns down.

Example: Willow in a Log Suit resists 65% of fire, because the wood burns.

## What that means for a whole wave

**Nothing extra is added per wave.** This table only adds up the monsters' own resistances from above, weighted by how many of each come. They stay the same in every wave; the totals change because other monsters join.

Example: every spider always takes 20% more from fire. Wave 1 is only spiders, so the whole wave takes 20% more. Later the Clockwork Knight joins, which takes 30% less from fire, so the total gets smaller.

It compares with monsters without resistances, if only one type of damage is used. Each monster counts by its health, and wasted damage is ignored.

|  | Blade | Blunt | Piercing | Fire | Arcane | Poison |
|---|---|---|---|---|---|---|
| Wave 1 | +0% | +0% | +0% | +20% | +0% | +0% |
| Wave 3 | +0% | -2% | +0% | +20% | +0% | +0% |
| Wave 7 | -4% | +0% | -3% | +12% | +3% | +0% |
| Wave 11 | -5% | +0% | -4% | +11% | +3% | +0% |
| Wave 15 | -6% | +2% | -5% | +11% | +3% | +0% |
| Wave 18 | -6% | +2% | -5% | -2% | +3% | +0% |
| Clockwork Knight | -30% | +30% | -30% | -30% | +30% | +0% |
| Butcher Mole | +0% | -25% | +0% | +20% | +0% | +0% |

### Limits and rain

`rules.rules`

All resistances of a target to one type are added up first, for example from the character and every worn piece. Then these limits apply. Rain weakens fire from every side: weapons, skills, towers, burning, campfires and burning walls.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Most resistance `most_resistance` | 90% |  | Nobody is ever immune to a type |
| Most weakness `most_weakness` | 50% |  | Extra damage taken, at most |
| Fire damage in the rain `rain_fire` | 0.5 |  | Multiplies all fire damage while it rains |

## Weapons: the type of their attacks

| Item | Look | Type | Change to | Note |
|---|---|---|---|---|
| Iron Broadsword `weapon_types.iron_broadsword.type` | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> | Blade |  |  |
| Halberd `weapon_types.halberd.type` | <img src="../art/halberd.png" alt="st_halberd" height="48"> | Blade |  |  |
| Werewolf claws `weapon_types.werewolf.type` | <img src="https://dontstarve.wiki.gg/images/Hound%27s_Tooth.png?287ed1" alt="houndstooth" height="48"> | Blade |  |  |
| Sledgehammer `weapon_types.sledgehammer.type` | <img src="../art/sledgehammer.png" alt="st_sledgehammer" height="48"> | Blunt |  |  |
| Ham Bat `weapon_types.ham_bat.type` | <img src="https://dontstarve.wiki.gg/images/Ham_Bat.png?5d0157" alt="hambat" height="48"> | Blunt |  |  |
| Morning Star `weapon_types.morning_star.type` | <img src="../art/morning_star.png" alt="st_morning_star" height="48"> | Blunt |  |  |
| Hook Gun `weapon_types.hook_gun.type` | <img src="../art/hook_gun.png" alt="st_hook_gun" height="48"> | Piercing and fire |  |  |
| Battle Spear `weapon_types.battle_spear.type` | <img src="https://dontstarve.wiki.gg/images/Battle_Spear.png?ea18b7" alt="spear_wathgrithr" height="48"> | Piercing |  |  |
| Hunter's Longbow `weapon_types.hunters_longbow.type` | <img src="../art/bow.png" alt="st_bow" height="48"> | Piercing |  |  |
| Crossbow `weapon_types.crossbow.type` | <img src="../art/crossbow.png" alt="st_crossbow" height="48"> | Piercing |  |  |
| Factory Arbalest `weapon_types.factory_arbalest.type` | <img src="../art/factory_arbalest.png" alt="st_factory_arbalest" height="48"> | Piercing |  |  |
| Flintlock Repeater `weapon_types.flintlock_repeater.type` | <img src="../art/black_powder_gun.png" alt="st_black_powder_gun" height="48"> | Piercing |  |  |
| Black Powder Revolver `weapon_types.black_powder_revolver.type` | <img src="../art/black_powder_revolver.png" alt="st_black_powder_revolver" height="48"> | Piercing |  |  |
| Ember Fire Staff `weapon_types.ember_staff.type` | <img src="https://dontstarve.wiki.gg/images/Fire_Staff.png?bd547a" alt="firestaff" height="48"> | Fire |  |  |
| Fire Brigade Whistle `weapon_types.fire_brigade_whistle.type` | <img src="../art/fire_brigade_whistle.png" alt="st_fire_brigade_whistle" height="48"> | Fire |  |  |

## Skills and traits: the type of their attacks

| Item | Look | Type | Change to | Note |
|---|---|---|---|---|
| Spontaneous Combustion Muffin `skill_types.spontaneous_muffin.type` | <img src="https://dontstarve.wiki.gg/images/Powdercake.png?51199b" alt="powcake" height="48"> | Fire |  |  |
| Unlicensed Firewall `skill_types.unlicensed_firewall.type` | <img src="../art/flame_wall.png" alt="st_flame_wall" height="48"> | Fire |  |  |
| Firestarter (Willow's explosions) `skill_types.willow.type` | <img src="https://dontstarve.wiki.gg/images/Willow%27s_Lighter.png?eca738" alt="lighter" height="48"> | Fire |  |  |
| Angry Bee in a Mason Jar `skill_types.angry_bee_jar.type` | <img src="../art/bee_jar.png" alt="st_bee_jar" height="48"> | Piercing |  |  |
| Volt Goat Static Socks `skill_types.volt_goat_socks.type` | <img src="https://dontstarve.wiki.gg/images/Stockings.png?b9ade0" alt="hermithouse_laundry_socks" height="48"> | Arcane |  |  |
| Holy Smackdown `skill_types.holy_smackdown.type` | <img src="https://dontstarve.wiki.gg/images/Yellow_Gem.png?933935" alt="yellowgem" height="48"> | Arcane |  |  |

## Fortress: the type of their attacks

| Item | Look | Type | Change to | Note |
|---|---|---|---|---|
| Ballista Spire `fortress_types.ballista.type` | <img src="../art/preview/tower_ballista.png" alt="tower_ballista" height="48"> | Piercing |  |  |
| Bombard Cannon `fortress_types.bombard.type` | <img src="../art/preview/tower_bombard.png" alt="tower_bombard" height="48"> | Fire |  |  |
| Arcane Moon Pylon `fortress_types.pylon.type` | <img src="../art/preview/tower_pylon.png" alt="tower_pylon" height="48"> | Arcane |  |  |
| Blade-Whirl Bastion `fortress_types.sawkeep.type` | <img src="../art/preview/tower_sawkeep.png" alt="tower_sawkeep" height="48"> | Blade |  |  |
| Gate spikes `fortress_types.GATE.type` | <img src="../art/preview/wall_stone_gate.png" alt="wall_stone_gate" height="48"> | Piercing |  |  |
| Pop-Up Spikes `fortress_types.pop_up_spikes.type` | <img src="https://dontstarve.wiki.gg/images/Bramble_Trap.png?8c32fc" alt="trap_bramble" height="48"> | Piercing |  |  |
| Explosive Rubble `fortress_types.explosive_rubble.type` | <img src="https://dontstarve.wiki.gg/images/Gunpowder.png?4b1084" alt="gunpowder" height="48"> | Blunt |  |  |
| Gunpowder-Filled Torches `fortress_types.gunpowder_torches.type` | <img src="../art/torch_bomb.png" alt="st_torch_bomb" height="48"> | Blunt and fire |  |  |
| Fortress Keep `fortress_types.keep.type` | <img src="../art/preview/keep_stone.png" alt="keep_stone" height="48"> | Piercing |  |  |

## Monsters: the type of their attacks

| Item | Look | Type | Change to | Note |
|---|---|---|---|---|
| Spider `monster_types.swarmer.type` | <img src="https://dontstarve.wiki.gg/images/Spider.png?71804f" alt="spider" height="48"> | Piercing |  |  |
| Spider Warrior `monster_types.spider_warrior.type` | <img src="https://dontstarve.wiki.gg/images/Spider_Warrior.png?ef1b34" alt="spider_warrior" height="48"> | Piercing |  |  |
| Hound `monster_types.hound.type` | <img src="https://dontstarve.wiki.gg/images/thumb/Hound.png/61px-Hound.png?40f531" alt="hound" height="48"> | Piercing |  |  |
| Clockwork Knight `monster_types.clockwork_knight.type` | <img src="https://dontstarve.wiki.gg/images/thumb/Clockwork_Knight.png/29px-Clockwork_Knight.png?221a81" alt="knight" height="48"> | Blunt |  |  |
| Butcher Mole `monster_types.butcher_mole.type` | <img src="https://dontstarve.wiki.gg/images/Moleworm.png?2334f1" alt="mole" height="48"> | Blade |  |  |
| Crawling Horror `monster_types.crawling_horror.type` | <img src="https://dontstarve.wiki.gg/images/thumb/Crawling_Horror.png/70px-Crawling_Horror.png?27cbf7" alt="crawling_horror" height="48"> | Arcane |  |  |
| Spitter `monster_types.spider_spitter.type` | <img src="https://dontstarve.wiki.gg/images/Spitter.png?472894" alt="spider_spitter" height="48"> | Piercing |  |  |
| Cave Spider `monster_types.spider_hider.type` | <img src="https://dontstarve.wiki.gg/images/Cave_Spider.png?935018" alt="spider_hider" height="48"> | Piercing |  |  |
| Red Hound `monster_types.firehound.type` | <img src="https://dontstarve.wiki.gg/images/thumb/Red_Hound.png/61px-Red_Hound.png?ea39fe" alt="firehound" height="48"> | Piercing |  |  |
| Clockwork Rook `monster_types.rook.type` | <img src="https://dontstarve.wiki.gg/images/thumb/Clockwork_Rook.png/59px-Clockwork_Rook.png?f241e8" alt="rook" height="48"> | Blunt |  |  |
| Spider Queen `monster_types.spiderqueen.type` | <img src="https://dontstarve.wiki.gg/images/thumb/Spider_Queen.png/103px-Spider_Queen.png?1bd4d9" alt="spiderqueen" height="48"> | Piercing |  |  |
| Varg `monster_types.warg.type` | <img src="https://dontstarve.wiki.gg/images/thumb/Varg.png/78px-Varg.png?111af1" alt="warg" height="48"> | Blade |  |  |

## Special attacks: the type of their attacks

| Item | Look | Type | Change to | Note |
|---|---|---|---|---|
| Butcher Mole's stones `special_types.mole_stone.type` |  | Blunt |  |  |
| Spider Queen's poison `special_types.queen_poison.type` |  | Poison |  |  |
| Spider Queen's spikes `special_types.queen_spike.type` | <img src="../art/queen_spike.png" alt="queen_spike" height="48"> | Piercing |  |  |

## Characters: what they resist

| Item | Look | Resists | Change to | Note |
|---|---|---|---|---|
| Wilson `character_resists.wilson.resists` | <img src="https://dontstarve.wiki.gg/images/Beard_Hair.png?c137ff" alt="beardhair" height="48"> | None |  | The yardstick. His beard already protects him from everything |
| Willow `character_resists.willow.resists` | <img src="https://dontstarve.wiki.gg/images/Willow%27s_Lighter.png?eca738" alt="lighter" height="48"> | 90% fire |  | Used to it. DST's ordinary fire does not hurt her at all |
| Wolfgang `character_resists.wolfgang.resists` | <img src="https://dontstarve.wiki.gg/images/Dumbbell.png?2d6d41" alt="dumbbell" height="48"> | 20% blunt |  | Built like a wall |
| Wurt `character_resists.wurt.resists` | <img src="../art/knight_plate_front.png" alt="st_knight_plate" height="48"> | 20% arcane, -20% fire |  | Used to magic from the swamp, but dries out quickly |
| Winona `character_resists.winona.resists` | <img src="https://dontstarve.wiki.gg/images/Trusty_Tape.png?19768f" alt="sewing_tape" height="48"> | None |  | Tough, but no more than the others |

## Armour: what they resist

| Item | Look | Resists | Change to | Note |
|---|---|---|---|---|
| Knight's Plate `armour_resists.st_knight_plate.resists` | <img src="../art/knight_plate_front.png" alt="st_knight_plate" height="48"> | 15% blade |  |  |
| Bascinet `armour_resists.st_bascinet.resists` | <img src="../art/bascinet_front.png" alt="st_bascinet" height="48"> | 10% blade |  |  |
| Houndskull Helmet `armour_resists.st_houndskull.resists` | <img src="../art/houndskull_side.png" alt="st_houndskull" height="48"> | 15% blade, 15% piercing |  |  |
| Football Helmet `armour_resists.footballhat.resists` | <img src="https://dontstarve.wiki.gg/images/Football_Helmet.png?34b12f" alt="footballhat" height="48"> | 15% blunt |  |  |
| Log Suit `armour_resists.armorwood.resists` | <img src="https://dontstarve.wiki.gg/images/Log_Suit.png?52bcd2" alt="armorwood" height="48"> | 15% piercing, -25% fire |  | Wood burns |
| Marble Suit `armour_resists.armormarble.resists` | <img src="https://dontstarve.wiki.gg/images/Marble_Suit.png?6019ed" alt="armormarble" height="48"> | 20% blade, 20% piercing, -15% blunt |  | Hard, but it cracks |

## Monsters: what they resist

| Item | Look | Resists | Change to | Note |
|---|---|---|---|---|
| Spider `monster_resists.swarmer.resists` | <img src="https://dontstarve.wiki.gg/images/Spider.png?71804f" alt="spider" height="48"> | -20% fire |  | Burns easily |
| Spider Warrior `monster_resists.spider_warrior.resists` | <img src="https://dontstarve.wiki.gg/images/Spider_Warrior.png?ef1b34" alt="spider_warrior" height="48"> | 20% blunt, -20% fire |  | A harder shell, but it burns too |
| Hound `monster_resists.hound.resists` | <img src="https://dontstarve.wiki.gg/images/thumb/Hound.png/61px-Hound.png?40f531" alt="hound" height="48"> | None |  | Fast instead of tough |
| Clockwork Knight `monster_resists.clockwork_knight.resists` | <img src="https://dontstarve.wiki.gg/images/thumb/Clockwork_Knight.png/29px-Clockwork_Knight.png?221a81" alt="knight" height="48"> | 30% blade, 30% piercing, 30% fire, -30% blunt, -30% arcane |  | Metal: smash it or shock it |
| Butcher Mole `monster_resists.butcher_mole.resists` | <img src="https://dontstarve.wiki.gg/images/Moleworm.png?2334f1" alt="mole" height="48"> | 25% blunt, -20% fire |  | Thick fat under dry fur |
| Crawling Horror `monster_resists.crawling_horror.resists` | <img src="https://dontstarve.wiki.gg/images/thumb/Crawling_Horror.png/70px-Crawling_Horror.png?27cbf7" alt="crawling_horror" height="48"> | 20% blade, -25% arcane |  | Hardly solid, and afraid of magic |
| Spitter `monster_resists.spider_spitter.resists` | <img src="https://dontstarve.wiki.gg/images/Spitter.png?472894" alt="spider_spitter" height="48"> | -20% fire |  | Burns easily, like every spider |
| Cave Spider `monster_resists.spider_hider.resists` | <img src="https://dontstarve.wiki.gg/images/Cave_Spider.png?935018" alt="spider_hider" height="48"> | 20% blade, 20% piercing, -25% blunt |  | A shell of stone. Hammers crack it |
| Red Hound `monster_resists.firehound.resists` | <img src="https://dontstarve.wiki.gg/images/thumb/Red_Hound.png/61px-Red_Hound.png?ea39fe" alt="firehound" height="48"> | 75% fire |  | Made of fire |
| Clockwork Rook `monster_resists.rook.resists` | <img src="https://dontstarve.wiki.gg/images/thumb/Clockwork_Rook.png/59px-Clockwork_Rook.png?f241e8" alt="rook" height="48"> | 30% blade, 30% piercing, 30% fire, -30% blunt, -30% arcane |  | Metal, like the Knight |
| Spider Queen `monster_resists.spiderqueen.resists` | <img src="https://dontstarve.wiki.gg/images/thumb/Spider_Queen.png/103px-Spider_Queen.png?1bd4d9" alt="spiderqueen" height="48"> | 10% blunt, -20% fire |  | The biggest spider still burns |
| Varg `monster_resists.warg.resists` | <img src="https://dontstarve.wiki.gg/images/thumb/Varg.png/78px-Varg.png?111af1" alt="warg" height="48"> | 15% blunt |  | Thick fur |

## Walls, gates and towers: what they resist

| Item | Look | Resists | Change to | Note |
|---|---|---|---|---|
| Hay `wall_resists.hay.resists` |  | -50% fire |  | Walls, gates and towers of this level |
| Wood `wall_resists.wood.resists` |  | -25% fire |  |  |
| Stone `wall_resists.stone.resists` |  | 50% fire, 50% blade, -25% blunt |  |  |
