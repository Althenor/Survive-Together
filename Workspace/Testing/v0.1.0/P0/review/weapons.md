# Weapons and tools

<!-- GENERATED from manifests/weapons.json. Only the "Change to" column is yours to edit. -->

Only the item in the player's hand attacks. Weapons come from level-up cards and gain levels; tools come from the Forge and never do.

To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.

### All weapons

`rules.rules`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Weapon slots `MAX_SLOTS` | 4 |  | Different weapons a player can own |
| Damage per weapon level `LEVEL_DAMAGE_BONUS` | 18% |  | Added for each level after the first |
| Consolation bonus `SLOTS_FULL_MIGHT` | 10% |  | Damage given instead of a new weapon when every slot is used |

## Weapons

### Iron Broadsword

`weapons.iron_broadsword` (Sword)

Slashes every enemy in front of you. 28 damage every 1.15s.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 28 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.15s |  | Before attack speed bonuses |
| Fastest possible `min_cd` | 0.25s |  | Attack speed cannot go below this |
| Range `range` | 4.5 units |  | One ground tile is 4 units |
| Swing width `arc_deg` | 140 |  | Degrees; 360 would hit all around |
| Knockback `knockback` | 9 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 70% |  | Multiplies the chance of on-hit powerups |

### Halberd

`weapons.halberd` (Sword, only Wurt)

Slashes every enemy in front of you. 40 damage every 1.60s. It also chops trees.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 40 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.6s |  | Before attack speed bonuses |
| Fastest possible `min_cd` | 0.35s |  | Attack speed cannot go below this |
| Range `range` | 5.2 units |  | One ground tile is 4 units |
| Swing width `arc_deg` | 140 |  | Degrees; 360 would hit all around |
| Chopping power `chop_power` | 1 |  | It also chops trees. 1 is as fast as an axe |
| Knockback `knockback` | 14 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 80% |  | Multiplies the chance of on-hit powerups |

### Battle Spear

`weapons.battle_spear` (Sword)

Stabs through up to 4 enemies in a line. 30 damage every 1.00s.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 30 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1s |  | Before attack speed bonuses |
| Fastest possible `min_cd` | 0.22s |  | Attack speed cannot go below this |
| Range `range` | 6.5 units |  | One ground tile is 4 units |
| Enemies hit per shot `pierce` | 4 |  | The shot stops after this many |
| Knockback `knockback` | 4 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 80% |  | Multiplies the chance of on-hit powerups |

### Ham Bat

`weapons.ham_bat` (Sword)

Slashes every enemy in front of you. 44 damage every 1.80s.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 44 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.8s |  | Before attack speed bonuses |
| Fastest possible `min_cd` | 0.4s |  | Attack speed cannot go below this |
| Range `range` | 4.2 units |  | One ground tile is 4 units |
| Swing width `arc_deg` | 120 |  | Degrees; 360 would hit all around |
| Knockback `knockback` | 20 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 90% |  | Multiplies the chance of on-hit powerups |

### Morning Star

`weapons.morning_star` (Sword)

Swings all the way around you. 24 damage every 1.05s.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 24 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.05s |  | Before attack speed bonuses |
| Fastest possible `min_cd` | 0.25s |  | Attack speed cannot go below this |
| Range `range` | 4 units |  | One ground tile is 4 units |
| Swing width `arc_deg` | 360 |  | Degrees; 360 would hit all around |
| Knockback `knockback` | 7 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 60% |  | Multiplies the chance of on-hit powerups |

### Hunter's Longbow

`weapons.hunters_longbow` (Bow)

An arrow that goes through up to 3 enemies. 32 damage every 1.05s. +15% crit chance.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 32 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.05s |  | Before attack speed bonuses |
| Fastest possible `min_cd` | 0.2s |  | Attack speed cannot go below this |
| Range `range` | 15 units |  | One ground tile is 4 units |
| Enemies hit per shot `pierce` | 3 |  | The shot stops after this many |
| Knockback `knockback` | 4.5 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 85% |  | Multiplies the chance of on-hit powerups |
| Extra critical chance `bonus_crit_chance` | 15% |  | Only for this weapon |

### Flintlock Repeater

`weapons.flintlock_repeater` (Gun)

Fast shots at the nearest enemy. 26 damage every 0.75s.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 26 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 0.75s |  | Before attack speed bonuses |
| Fastest possible `min_cd` | 0.12s |  | Attack speed cannot go below this |
| Range `range` | 13.5 units |  | One ground tile is 4 units |
| Enemies hit per shot `pierce` | 1 |  | The shot stops after this many |
| Knockback `knockback` | 5.5 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 100% |  | Multiplies the chance of on-hit powerups |

### Ember Fire Staff

`weapons.ember_staff` (Magic)

A fireball that hits everything near its target. 24 damage every 1.10s.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 24 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.1s |  | Before attack speed bonuses |
| Fastest possible `min_cd` | 0.22s |  | Attack speed cannot go below this |
| Range `range` | 12 units |  | One ground tile is 4 units |
| Blast radius `aoe_radius` | 2.6 units |  | Around the target |
| Knockback `knockback` | 3.5 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 60% |  | Multiplies the chance of on-hit powerups |

## Tools

### Axe

`tools.axe` (Tool)

A short chop at everything right in front of you. Weaker than any weapon; made to survive a surprise while gathering.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 14 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.3s |  | Before attack speed bonuses |
| Fastest possible `min_cd` | 0.5s |  | Attack speed cannot go below this |
| Range `range` | 3.2 units |  | One ground tile is 4 units |
| Swing width `arc_deg` | 100 |  | Degrees; 360 would hit all around |
| Knockback `knockback` | 5 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 35% |  | Multiplies the chance of on-hit powerups |

### Pickaxe

`tools.pickaxe` (Tool)

Slower and weaker than the axe, but it knocks enemies back further.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 12 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.45s |  | Before attack speed bonuses |
| Fastest possible `min_cd` | 0.5s |  | Attack speed cannot go below this |
| Range `range` | 3.2 units |  | One ground tile is 4 units |
| Swing width `arc_deg` | 80 |  | Degrees; 360 would hit all around |
| Knockback `knockback` | 8 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 35% |  | Multiplies the chance of on-hit powerups |
