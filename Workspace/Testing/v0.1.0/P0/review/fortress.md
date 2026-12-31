# Fortress

<!-- GENERATED from manifests/fortress.json. Only the "Change to" column is yours to edit. -->

Walls, gates, towers, treasure chests and the Citadel. The layout is in scripts/defs/pads.lua.

To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.

### All structures

`rules.rules`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Tower damage per level `tower_damage_per_level` | 35% |  | Added for each level after the first |
| Tower attack speed per level `tower_speed_per_level` | 25% |  | Added for each level after the first |
| Damage to attackers `thorns` | 15 |  | Per bite on a gate or wall, without any powerup |
| From level `thorns_from_level` | 2 |  | Gates and walls below this level do not hurt attackers |

## Structures

### Wall

`structures.WALL`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health at level 1 `hp` | 450 |  |  |
| Health per further level `hp_per_level` | 450 |  |  |
| Price, level 1 `costs.1` | 2 log |  |  |
| Price, level 2 `costs.2` | 4 rocks |  |  |
| Price, level 3 `costs.3` | 8 rocks, 2 gold |  |  |

### Gate

`structures.GATE`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health at level 1 `hp` | 450 |  |  |
| Health per further level `hp_per_level` | 450 |  |  |
| Price, level 1 `costs.1` | 3 log |  |  |
| Price, level 2 `costs.2` | 6 rocks |  |  |
| Price, level 3 `costs.3` | 10 rocks, 3 gold |  |  |

### Tower

`structures.TOWER`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health at level 1 `hp` | 300 |  |  |
| Health per further level `hp_per_level` | 300 |  |  |
| Price, level 1 `costs.1` | 4 log, 4 rocks |  |  |
| Price, level 2 `costs.2` | 6 log, 8 rocks, 3 gold |  |  |
| Price, level 3 `costs.3` | 14 rocks, 6 gold |  |  |

### Treasure chest

`structures.ECONOMY`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health at level 1 `hp` | 300 |  |  |
| Health per further level `hp_per_level` | 300 |  |  |
| Gold each dawn, level 1 `gold_per_dawn.1` | 2 |  | Only if it survived the night |
| Gold each dawn, level 2 `gold_per_dawn.2` | 4 |  | Only if it survived the night |
| Gold each dawn, level 3 `gold_per_dawn.3` | 7 |  | Only if it survived the night |
| Price, level 1 `costs.1` | 3 gold |  |  |
| Price, level 2 `costs.2` | 5 gold |  |  |
| Price, level 3 `costs.3` | 8 gold |  |  |

### Citadel

`structures.CITADEL`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health at level 1 `hp` | 1500 |  |  |
| Health per further level `hp_per_level` | 750 |  |  |
| Price, level 1 `costs.1` | free |  |  |
| Price, level 2 `costs.2` | 10 gold |  |  |
| Price, level 3 `costs.3` | 18 gold |  |  |

## Towers

### Ballista Spire

`towers.ballista`

Hits the nearest enemy.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 55 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.6s |  | Before attack speed bonuses |
| Range `range` | 18 units |  | One ground tile is 4 units |

### Bombard Cannon

`towers.bombard`

Hits everything near its target.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 42 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 2s |  | Before attack speed bonuses |
| Range `range` | 13 units |  | One ground tile is 4 units |
| Blast radius `aoe` | 3.2 units |  | Around the target |

### Arcane Moon Pylon

`towers.pylon`

Hits the nearest enemy.

**Not working as designed:** It was designed to jump to 3 enemies, but hits only one. Until that is built it is the weakest tower.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 28 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.4s |  | Before attack speed bonuses |
| Range `range` | 12 units |  | One ground tile is 4 units |

### Blade-Whirl Bastion

`towers.sawkeep`

Hits everything near its target, at short range.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 30 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 0.9s |  | Before attack speed bonuses |
| Range `range` | 6 units |  | One ground tile is 4 units |
| Blast radius `aoe` | 5.5 units |  | Around the target |
