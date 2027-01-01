# Characters

<!-- GENERATED from manifests/characters.json. Only the "Change to" column is yours to edit. -->

Passives, the transformation and starting weapons. The other characters keep DST's abilities until these four are balanced (TODO-11).

To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.

## Passives

### Beard of Preparation

`passives.wilson`

Every night you survive grows your beard: +15 maximum health and 5% less damage taken, up to 3 times.

| Setting | Value | At level 2 | At level 3 | Change to | What it does |
|---|---|---|---|---|---|
| Levels `levels` | 3 |  |  |  | DST draws three beard sizes |
| Armour `armor_per_level` | 5 | 10 | 15 |  | Damage taken is multiplied by 100 / (100 + armour) |
| Maximum health `max_health_per_level` | 15 | 30 | 45 |  |  |

### Firestarter

`passives.willow`

Enemies you kill with fire explode for 35% of the hit's damage. Your guns jam 0.1% less often for every team level.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Blast radius `blast_radius` | 2.6 units |  | Around the enemy |
| Blast damage `blast_share` | 35% |  | Share of the killing hit's damage |
| Guns jam less `jam_less_per_team_level` | 0.1% |  | Taken off the chance to jam, for each team level |

### Berserk

`passives.wolfgang`

Kills make you stronger but heavier: up to +60% damage, 12% slower. It fades 4 seconds after your last kill. Badly hurt: werewolf form.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Fades after `calm_after` | 4s |  | Without a kill |
| Slowdown at full strength `slow_at_full` | 12% |  | Movement speed lost; grows the same way |
| Damage at full strength `damage_at_full` | 60% |  | Grows evenly from the resting strength; multiplies all other bonuses |
| Fades by `fade_per_second` | 5 |  | Strength per second |
| Strength per kill `gain_per_kill` | 4 |  |  |
| Resting strength `rest` | 50 |  | Out of 100. DST draws him bigger from 75 and smaller below 25 |

### Paladin's Oath

`passives.wurt`

Every 10 kills heal you and teammates nearby for 10. Your chest plate and helm stop 25% of the damage you take.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Kills for a heal `kills_per_heal` | 10 |  |  |
| Health restored `oath_heal` | 10 |  | To the paladin and to teammates nearby |
| Heals teammates within `oath_radius` | 10 units |  |  |

## Transformation

### Werewolf

`forms.werewolf` (Sword)

Each hit below 25% health: 25% chance to be a werewolf for 30s. 60% faster, 3 swipes all around, 2s rest. Also hurts teammates and the fort.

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
| Rest after the last swipe `swipe_rest` | 2s |  | Attack speed from skills and the Forge shortens it |
| Shortest rest `swipe_rest_min` | 0.5s |  | Attack speed cannot go below this |
| Range `range` | 4.5 units |  | One ground tile is 4 units |
| Swing width `arc_deg` | 360 |  | Degrees; 360 would hit all around |
| Knockback `knockback` | 5 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 100% |  | Multiplies the chance of on-hit powerups |
| Damage to teammates `player_damage` | 5 |  | Claws: per hit. Fire: per second. 0 switches it off |
| Damage to the fortress `fort_damage` | 10 |  | Claws: per hit. Fire: per second, to each wall, gate, tower or the Citadel. 0 switches it off |

## Starting weapons

### Starting weapons

`starters.starters`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Wilson `wilson` | flintlock_repeater |  |  |
| Wendy `wendy` | iron_broadsword |  |  |
| Webber `webber` | hunters_longbow |  |  |
| Willow `willow` | fire_brigade_whistle |  |  |
| Waxwell `waxwell` | ember_staff |  |  |
| Wickerbottom `wickerbottom` | ember_staff |  |  |
| Wolfgang `wolfgang` | sledgehammer |  |  |
| Wortox `wortox` | ember_staff |  |  |
| Woodie `woodie` | iron_broadsword |  |  |
| Wonkey `wonkey` | crossbow |  |  |
| Maxwell `maxwell` | ember_staff |  |  |
| Wathgrithr `wathgrithr` | iron_broadsword |  |  |
| Winona `winona` | crossbow |  |  |
| Wurt `wurt` | halberd |  |  |
| Wigfrid `wigfrid` | iron_broadsword |  |  |
| Walter `walter` | hunters_longbow |  |  |
| Wx78 `wx78` | crossbow |  |  |
| Warly `warly` | iron_broadsword |  |  |
| Wanda `wanda` | iron_broadsword |  |  |
| Wormwood `wormwood` | hunters_longbow |  |  |
| Wes `wes` | iron_broadsword |  |  |
