# Enemies

<!-- GENERATED from manifests/enemies.json. Only the "Change to" column is yours to edit. -->

Every wave is stronger than the one before, and new monsters join at night along the way. By day only spiders come. At night every second spider is a besieger, who heads for the Citadel.

To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.

## Night by night

Worked out from the settings further down. After the last row the strength and the share of new monsters stay the same, but the groups keep growing.

| Wave | Monsters every 1.8s | Strength of each | Whole wave against wave 1 | New monsters | Who comes, and how strong |
|---|---|---|---|---|---|
| 1 | 5 | 100% | 1.0x | None | Spider 45 health, 8 damage |
| 2 | 7 | 103% | 1.4x | None | Spider 46 health, 8 damage |
| 3 | 9 | 106% | 1.9x | 5% | Spider 48 health, 8 damage; Spider Warrior 95 health, 13 damage |
| 4 | 11 | 109% | 2.4x | 6% | Spider 49 health, 9 damage; Spider Warrior 98 health, 13 damage |
| 5 | 13 | 112% | 2.9x | 8% | Spider 50 health, 9 damage; Spider Warrior 101 health, 13 damage; Hound 67 health, 11 damage |
| 6 | 15 | 115% | 3.5x | 9% | Spider 52 health, 9 damage; Spider Warrior 103 health, 14 damage; Hound 69 health, 12 damage |
| 7 | 17 | 118% | 4.0x | 10% | Spider 53 health, 9 damage; Spider Warrior 106 health, 14 damage; Hound 71 health, 12 damage; Clockwork Knight 413 health, 30 damage |
| 8 | 19 | 121% | 4.6x | 11% | Spider 54 health, 10 damage; Spider Warrior 109 health, 15 damage; Hound 73 health, 12 damage; Clockwork Knight 424 health, 30 damage |
| 9 | 21 | 124% | 5.2x | 12% | Spider 56 health, 10 damage; Spider Warrior 112 health, 15 damage; Hound 74 health, 12 damage; Clockwork Knight 434 health, 31 damage |
| 10 | 23 | 127% | 5.8x | 14% | Spider 57 health, 10 damage; Spider Warrior 114 health, 15 damage; Hound 76 health, 13 damage; Clockwork Knight 444 health, 32 damage |
| 11 | 25 | 130% | 6.5x | 15% | Spider 58 health, 10 damage; Spider Warrior 117 health, 16 damage; Hound 78 health, 13 damage; Clockwork Knight 455 health, 32 damage |

### Spider

`enemies.swarmer`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health `health` | 45 |  |  |
| Speed at night `move_speed` | 4.2 units |  | Per second. Players run at 6 |
| Speed by day `day_speed` | x0.68 |  | Of the night speed |
| Bite damage `attack_damage` | 8 |  | Before the player's armour |
| Time between bites `attack_cd` | 1s |  | The bite animation takes 0.8s |
| Bite range `attack_range` | 1.9 units |  |  |
| Besieger damage to buildings `siege_damage` | x2 |  |  |
| XP per kill `xp` | 3 |  |  |
| Chance to drop 1 gold `gold_chance` | 10% |  |  |

### Spider Warrior

`enemies.spider_warrior`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| First wave `appears_wave` | 3 |  | Comes at night from this wave on |
| Weight among the new monsters `mix` | 10 |  | Twice the number comes twice as often |
| Health `health` | 90 |  |  |
| Speed at night `move_speed` | 4.6 units |  | Per second. Players run at 6 |
| Speed by day `day_speed` | x0.68 |  | Of the night speed |
| Bite damage `attack_damage` | 12 |  | Before the player's armour |
| Time between bites `attack_cd` | 1.2s |  | The bite animation takes 0.8s |
| Bite range `attack_range` | 2 units |  |  |
| Besieger damage to buildings `siege_damage` | x2 |  |  |
| XP per kill `xp` | 6 |  |  |
| Chance to drop 1 gold `gold_chance` | 20% |  |  |

### Hound

`enemies.hound`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| First wave `appears_wave` | 5 |  | Comes at night from this wave on |
| Weight among the new monsters `mix` | 8 |  | Twice the number comes twice as often |
| Health `health` | 60 |  |  |
| Speed at night `move_speed` | 5.6 units |  | Per second. Players run at 6 |
| Speed by day `day_speed` | x0.68 |  | Of the night speed |
| Bite damage `attack_damage` | 10 |  | Before the player's armour |
| Time between bites `attack_cd` | 1s |  | The bite animation takes 0.8s |
| Bite range `attack_range` | 2 units |  |  |
| Besieger damage to buildings `siege_damage` | x1 |  |  |
| XP per kill `xp` | 5 |  |  |
| Chance to drop 1 gold `gold_chance` | 15% |  |  |

### Clockwork Knight

`enemies.clockwork_knight`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| First wave `appears_wave` | 7 |  | Comes at night from this wave on |
| Weight among the new monsters `mix` | 3 |  | Twice the number comes twice as often |
| Health `health` | 350 |  |  |
| Speed at night `move_speed` | 3.2 units |  | Per second. Players run at 6 |
| Speed by day `day_speed` | x0.68 |  | Of the night speed |
| Bite damage `attack_damage` | 25 |  | Before the player's armour |
| Time between bites `attack_cd` | 1.8s |  | The bite animation takes 0.8s |
| Bite range `attack_range` | 2.6 units |  |  |
| Besieger damage to buildings `siege_damage` | x3 |  |  |
| XP per kill `xp` | 20 |  |  |
| Chance to drop 1 gold `gold_chance` | 100% |  |  |

### Butcher Mole

`enemies.butcher_mole`

Hunts one player at a random time, day or night, and is not part of the waves. How it hunts is under Ambush.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health `health` | 300 |  |  |
| Bite damage `attack_damage` | 14 |  | Before the player's armour |
| Time between bites `attack_cd` | 1s |  | The bite animation takes 0.8s |
| Bite range `attack_range` | 3 units |  |  |
| XP per kill `xp` | 40 |  |  |
| Chance to drop 1 gold `gold_chance` | 100% |  |  |

### Waves

`rules.waves`

Waves grow mostly in numbers (see Spawning); each monster gets only a little tougher. Strength multiplies health and bite damage. Set the growth to 0 for monsters that never change.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Growth per wave `growth_per_wave` | 3% |  | Of the first wave's strength |
| Strongest `max_strength` | 130% |  | Waves stop growing here |
| New monsters at first `new_share` | 5% |  | Of all monsters at night, in the first wave that has any; spiders are the rest |
| New monsters, added per wave `new_share_per_wave` | 1.25% |  |  |
| New monsters at most `new_share_max` | 15% |  | Of all monsters at night |

### Spawning

`rules.spawning`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Time between groups `interval` | 1.8s |  |  |
| Most enemies by day `day_cap` | 14 |  |  |
| Most enemies at dusk `dusk_cap` | 28 |  | At night the mod option decides, 250 by default |
| Night group size `night_group` | 3 |  | Plus the next line for each wave |
| Group growth per wave `night_group_per_wave` | 2 |  |  |
| Nearest spawn `min_distance` | 24 units |  | From the Citadel; the walls are at 12, the corners at 17 |
| Furthest spawn `max_distance` | 36 units |  | From the Citadel |

### Ambush

`rules.ambush`

A Butcher Mole tunnels after one player, rumbles under their feet, bursts out, slashes, dives and comes again. Nothing can hit it below ground, and walls do not stop it there. Its strength grows with the waves.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| First wave `ambush_from_wave` | 2 |  | Never comes before this wave |
| Time between rolls `check_every` | 30s |  | How often the chance below is rolled |
| Chance per roll `ambush_chance` | 15% |  | That one comes |
| Quiet time `quiet_time` | 120s |  | At least this long between two of them |
| Tunnelling speed `dig_speed` | 8 units |  | Per second. Players run at 6 |
| Warning `warning_time` | 0.7s |  | The ground rumbles before it bursts out. Step aside to dodge |
| Burst damage `burst_damage` | 15 |  | To every player too close when it bursts out, before armour |
| Burst radius `burst_radius` | 2.5 units |  | Around the hole |
| Time above ground `surface_time` | 4.5s |  | It dives sooner when nobody is in reach |
| Attacks `ambush_rounds` | 4 |  | Bursts out this many times, then leaves |
