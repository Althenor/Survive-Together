# Characters

<!-- GENERATED from manifests/characters.json. Only the "Change to" column is yours to edit. -->

Passives, the transformation and starting weapons. The other characters keep DST's abilities until these four are balanced (TODO-11).

To change a number, write the new one under "Change to" and run `python Tools/build_defs.py --apply`.

## Passives

### Beard of Preparation

`passives.wilson`

<img src="https://dontstarve.wiki.gg/images/thumb/Wilson_Head.png/64px-Wilson_Head.png?e312e4" alt="head_wilson" height="48"> <img src="https://dontstarve.wiki.gg/images/Beard_Hair.png?c137ff" alt="beardhair" height="64">

Every night you survive grows your beard: +10 health and 2% less damage taken, up to 10 times. Dying resets it. Your guns jam 0.5% less per team level.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Levels `levels` | 10 |  |  |  | One for each night. DST draws three beard sizes, so he looks different about every third night. He loses them all when he dies |
| Armour `armor_per_level` | 2.5 | 5.0 | 7.5 |  | Damage taken is multiplied by 100 / (100 + armour) |
| Maximum health `max_health_per_level` | 10 | 20 | 30 |  |  |
| Guns jam less `jam_less_per_team_level` | 0.5% |  |  |  | Taken off the chance to jam, for each team level |

### Firestarter

`passives.willow`

<img src="https://dontstarve.wiki.gg/images/thumb/Willow_Head.png/64px-Willow_Head.png?9d8150" alt="head_willow" height="48"> <img src="https://dontstarve.wiki.gg/images/Willow%27s_Lighter.png?eca738" alt="lighter" height="64">

Enemies you kill with fire explode for 35% of the hit's damage. Fire hurts you 90% less.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Blast radius `blast_radius` | 2.6 units |  | Around the enemy |
| Blast damage `blast_share` | 35% |  | Share of the killing hit's damage |

### Berserk

`passives.wolfgang`

<img src="https://dontstarve.wiki.gg/images/thumb/Wolfgang_Head.png/64px-Wolfgang_Head.png?614698" alt="head_wolfgang" height="48"> <img src="https://dontstarve.wiki.gg/images/Dumbbell.png?2d6d41" alt="dumbbell" height="64">

Kills and a heavy backpack, twice the size, make you stronger but slower: up to +60% damage, 15% slower. Kills fade after 4 seconds. Badly hurt: werewolf form. You take 20% less from blunt.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Fades after `calm_after` | 4s |  | Without a kill |
| Slowdown at full strength `slow_at_full` | 15% |  | Movement speed lost; grows the same way. Replaces the slowdown other characters get from a heavy backpack |
| Damage at full strength `damage_at_full` | 60% |  | Kills and the weight in the backpack add up to it; multiplies all other bonuses |
| Fades by `fade_per_second` | 5 |  | Strength per second |
| Strength per kill `gain_per_kill` | 4 |  |  |
| Resting strength `rest` | 50 |  | Out of 100. DST draws him bigger from 75 and smaller below 25 |
| Backpack size `backpack_times` | x2 |  | Of everyone else's: more items, and more weight until it is at its heaviest |

### Paladin's Oath

`passives.wurt`

<img src="https://dontstarve.wiki.gg/images/thumb/Wurt_Head.png/64px-Wurt_Head.png?27e9f4" alt="head_wurt" height="48"> <img src="../art/knight_plate_front.png" alt="st_knight_plate" height="110">

Every 10 kills heal you and teammates nearby for 10. Your chest plate and helm stop 25% of the damage you take. You take 20% less from arcane, 20% more from fire.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Kills for a heal `kills_per_heal` | 10 |  |  |
| Health restored `oath_heal` | 10 |  | To the paladin and to teammates nearby |
| Heals teammates within `oath_radius` | 10 units |  |  |

## Transformation

### Werewolf

`forms.werewolf` (Sword)

<img src="https://dontstarve.wiki.gg/images/Hound%27s_Tooth.png?287ed1" alt="houndstooth" height="64">

At night, each hit below 25% health: 25% chance to be a werewolf for 30s. 60% faster, 3 swipes all around, 1s rest. Every 10 kills heal you for 15. Drops your backpack, hurts teammates and the fort.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Starts below `below_health` | 25% |  | Of maximum health, when a hit leaves him there |
| Chance `form_chance` | 25% |  | For each hit that leaves him below that health |
| How long `form_seconds` | 30s |  |  |
| Rest afterwards `form_rest` | 60s |  | It cannot happen again before this |
| Running speed `speed_bonus` | 60% |  | Added while transformed |
| Damage `base_damage` | 38 |  | Per hit, before bonuses |
| Claw swipes in a row `swipes` | 3 |  |  |
| Time between swipes `swipe_gap` | 0.5s |  | Attack speed does not change it |
| Rest after the last swipe `swipe_rest` | 1s |  | Attack speed from skills and the Forge shortens it |
| Shortest rest `swipe_rest_min` | 0.25s |  | Attack speed cannot go below this |
| Kills for a heal `kills_per_drain` | 10 |  | Kills in this form |
| Health for those kills `drain_heal` | 15 |  |  |
| Range `range` | 4.5 units |  | One ground tile is 4 units |
| Swing width `arc_deg` | 360 |  | Degrees; 360 would hit all around |
| Knockback `knockback` | 5 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 100% |  | Multiplies the chance of on-hit powerups |
| Damage to teammates `player_damage` | 5 |  | Claws: per hit. Fire: per second. 0 switches it off |
| Damage to the fortress `fort_damage` | 10 |  | Claws: per hit. Fire: per second, to each wall, gate, tower or the Fortress. 0 switches it off |

## Starting weapons

### Starting weapons

`starters.starters`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Wilson `wilson` | <img src="../art/black_powder_gun.png" alt="st_black_powder_gun" height="48"> flintlock_repeater |  |  |
| Wendy `wendy` | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> iron_broadsword |  |  |
| Webber `webber` | <img src="../art/bow.png" alt="st_bow" height="48"> hunters_longbow |  |  |
| Willow `willow` | <img src="../art/fire_brigade_whistle.png" alt="st_fire_brigade_whistle" height="48"> fire_brigade_whistle |  |  |
| Waxwell `waxwell` | <img src="https://dontstarve.wiki.gg/images/Fire_Staff.png?bd547a" alt="firestaff" height="48"> ember_staff |  |  |
| Wickerbottom `wickerbottom` | <img src="https://dontstarve.wiki.gg/images/Fire_Staff.png?bd547a" alt="firestaff" height="48"> ember_staff |  |  |
| Wolfgang `wolfgang` | <img src="../art/sledgehammer.png" alt="st_sledgehammer" height="48"> sledgehammer |  |  |
| Wortox `wortox` | <img src="https://dontstarve.wiki.gg/images/Fire_Staff.png?bd547a" alt="firestaff" height="48"> ember_staff |  |  |
| Woodie `woodie` | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> iron_broadsword |  |  |
| Wonkey `wonkey` | <img src="../art/crossbow.png" alt="st_crossbow" height="48"> crossbow |  |  |
| Maxwell `maxwell` | <img src="https://dontstarve.wiki.gg/images/Fire_Staff.png?bd547a" alt="firestaff" height="48"> ember_staff |  |  |
| Wathgrithr `wathgrithr` | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> iron_broadsword |  |  |
| Winona `winona` | <img src="../art/crossbow.png" alt="st_crossbow" height="48"> crossbow |  |  |
| Wurt `wurt` | <img src="../art/halberd.png" alt="st_halberd" height="48"> halberd |  |  |
| Wigfrid `wigfrid` | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> iron_broadsword |  |  |
| Walter `walter` | <img src="../art/bow.png" alt="st_bow" height="48"> hunters_longbow |  |  |
| Wx78 `wx78` | <img src="../art/crossbow.png" alt="st_crossbow" height="48"> crossbow |  |  |
| Warly `warly` | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> iron_broadsword |  |  |
| Wanda `wanda` | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> iron_broadsword |  |  |
| Wormwood `wormwood` | <img src="../art/bow.png" alt="st_bow" height="48"> hunters_longbow |  |  |
| Wes `wes` | <img src="../art/knight_sword.png" alt="st_knight_sword" height="48"> iron_broadsword |  |  |
