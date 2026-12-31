# Characters

<!-- GENERATED from manifests/characters.json. Only the "Change to" column is yours to edit. -->

Passives and starting weapons. The other characters keep DST's abilities until these four are balanced (TODO-11).

To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.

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

Enemies you kill with fire explode for 35% of the hit's damage.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Blast radius `blast_radius` | 2.6 units |  | Around the enemy |
| Blast damage `blast_share` | 35% |  | Share of the killing hit's damage |

### Berserk

`passives.wolfgang`

Every kill makes you stronger but heavier: up to +60% damage and 12% slower. It fades 4 seconds after your last kill.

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

Every 10 kills heal you and teammates nearby for 5. Your knight's helmet stops 13% of the damage you take.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Helmet armour `helmet_armor` | 15 |  | While it is worn. Damage taken is multiplied by 100 / (100 + armour) |
| Kills for a heal `kills_per_heal` | 10 |  |  |
| Health restored `oath_heal` | 5 |  | To the paladin and to teammates nearby |
| Heals teammates within `oath_radius` | 10 units |  |  |

## Starting weapons

### Starting weapons

`starters.starters`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Wilson `wilson` | flintlock_repeater |  |  |
| Wendy `wendy` | iron_broadsword |  |  |
| Webber `webber` | hunters_longbow |  |  |
| Willow `willow` | ember_staff |  |  |
| Waxwell `waxwell` | ember_staff |  |  |
| Wickerbottom `wickerbottom` | ember_staff |  |  |
| Wolfgang `wolfgang` | iron_broadsword |  |  |
| Wortox `wortox` | ember_staff |  |  |
| Woodie `woodie` | iron_broadsword |  |  |
| Wonkey `wonkey` | flintlock_repeater |  |  |
| Maxwell `maxwell` | ember_staff |  |  |
| Wathgrithr `wathgrithr` | iron_broadsword |  |  |
| Winona `winona` | flintlock_repeater |  |  |
| Wurt `wurt` | knights_greatsword |  |  |
| Wigfrid `wigfrid` | iron_broadsword |  |  |
| Walter `walter` | hunters_longbow |  |  |
| Wx78 `wx78` | flintlock_repeater |  |  |
| Warly `warly` | iron_broadsword |  |  |
| Wanda `wanda` | iron_broadsword |  |  |
| Wormwood `wormwood` | hunters_longbow |  |  |
| Wes `wes` | iron_broadsword |  |  |
