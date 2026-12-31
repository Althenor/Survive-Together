# Enemies

<!-- GENERATED from manifests/enemies.json. Only the "Change to" column is yours to edit. -->

Every wave is stronger than the one before, and new monsters join at night along the way. By day only spiders come. At night every second spider is a besieger, who heads for the Citadel.

To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.

## Night by night

Worked out from the settings further down. After the last row the strength stays the same, but the groups keep growing.

| Wave | Strength | Monsters every 1.8s | Who comes, and how strong |
|---|---|---|---|
| 1 | 100% | 5 | Spider 45 health, 8 damage |
| 2 | 110% | 6 | Spider 50 health, 9 damage |
| 3 | 120% | 7 | Spider 54 health, 10 damage |
| 4 | 130% | 8 | Spider 58 health, 10 damage |
| 5 | 140% | 9 | Spider 63 health, 11 damage |
| 6 | 150% | 10 | Spider 68 health, 12 damage; Spider Warrior 135 health, 18 damage |
| 7 | 160% | 11 | Spider 72 health, 13 damage; Spider Warrior 144 health, 19 damage |
| 8 | 170% | 12 | Spider 77 health, 14 damage; Spider Warrior 153 health, 20 damage; Hound 102 health, 17 damage |
| 9 | 180% | 13 | Spider 81 health, 14 damage; Spider Warrior 162 health, 22 damage; Hound 108 health, 18 damage |
| 10 | 190% | 14 | Spider 86 health, 15 damage; Spider Warrior 171 health, 23 damage; Hound 114 health, 19 damage; Clockwork Knight 665 health, 48 damage |
| 11 | 200% | 15 | Spider 90 health, 16 damage; Spider Warrior 180 health, 24 damage; Hound 120 health, 20 damage; Clockwork Knight 700 health, 50 damage |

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
| Appears from strength `appears_at` | 150% |  | At night, from the first wave that is this strong |
| Share of the horde `spawn_share` | 25% |  | Once it appears; spiders are the rest |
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
| Appears from strength `appears_at` | 170% |  | At night, from the first wave that is this strong |
| Share of the horde `spawn_share` | 20% |  | Once it appears; spiders are the rest |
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
| Appears from strength `appears_at` | 190% |  | At night, from the first wave that is this strong |
| Share of the horde `spawn_share` | 8% |  | Once it appears; spiders are the rest |
| Health `health` | 350 |  |  |
| Speed at night `move_speed` | 3.2 units |  | Per second. Players run at 6 |
| Speed by day `day_speed` | x0.68 |  | Of the night speed |
| Bite damage `attack_damage` | 25 |  | Before the player's armour |
| Time between bites `attack_cd` | 1.8s |  | The bite animation takes 0.8s |
| Bite range `attack_range` | 2.6 units |  |  |
| Besieger damage to buildings `siege_damage` | x3 |  |  |
| XP per kill `xp` | 20 |  |  |
| Chance to drop 1 gold `gold_chance` | 100% |  |  |

### Wave strength

`rules.waves`

Strength multiplies the health and the bite damage of every monster. It counts in points of the first wave: 100%, 110%, 120% and so on.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Growth per wave `growth_per_wave` | 10% |  | Of the first wave's strength |
| Strongest `max_strength` | 200% |  | Waves stop growing here |

### Spawning

`rules.spawning`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Time between groups `interval` | 1.8s |  |  |
| Most enemies by day `day_cap` | 14 |  |  |
| Most enemies at dusk `dusk_cap` | 28 |  | At night the mod option decides, 250 by default |
| Night group size `night_group` | 4 |  | Plus the next line for each wave |
| Group growth per wave `night_group_per_wave` | 1 |  |  |
| Nearest spawn `min_distance` | 22 units |  | From the Citadel; the walls are at 10 |
| Furthest spawn `max_distance` | 34 units |  | From the Citadel |
