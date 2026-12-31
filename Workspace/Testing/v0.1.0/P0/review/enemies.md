# Enemies

<!-- GENERATED from manifests/enemies.json. Only the "Change to" column is yours to edit. -->

One enemy type so far. At night half of them are besiegers, who head for the Citadel.

To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.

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
