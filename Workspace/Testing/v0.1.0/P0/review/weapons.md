# Weapons and tools

<!-- GENERATED from manifests/weapons.json. Only the "Change to" column is yours to edit. -->

The held weapon attacks by itself; clicking an icon on the left switches to another. Weapons come from level-up cards and gain levels. Tools come from the Forge, go in the free hand and only gather.

To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.

## Side by side

Pictures marked (ours) were drawn for this mod. The others are DST's own art, shown from the [Don't Starve Wiki](https://dontstarve.wiki.gg/); art by Klei Entertainment.

| <img src="../art/knight_sword.png" alt="st_knight_sword" height="64"> | <img src="../art/halberd.png" alt="st_halberd" height="64"> | <img src="../art/sledgehammer.png" alt="st_sledgehammer" height="64"> | <img src="https://dontstarve.wiki.gg/images/Battle_Spear.png?ea18b7" alt="spear_wathgrithr" height="64"> | <img src="https://dontstarve.wiki.gg/images/Ham_Bat.png?5d0157" alt="hambat" height="64"> | <img src="https://dontstarve.wiki.gg/images/Morning_Star.png?8ab89b" alt="nightstick" height="64"> |
|:-:|:-:|:-:|:-:|:-:|:-:|
| Iron Broadsword (ours) | Halberd (ours) | Sledgehammer (ours) | Battle Spear | Ham Bat | Morning Star |
| <img src="../art/bow.png" alt="st_bow" height="64"> | <img src="../art/crossbow.png" alt="st_crossbow" height="64"> | <img src="../art/black_powder_gun.png" alt="st_black_powder_gun" height="64"> | <img src="../art/black_powder_revolver.png" alt="st_black_powder_revolver" height="64"> | <img src="../art/handcannon.png" alt="st_handcannon" height="64"> | <img src="https://dontstarve.wiki.gg/images/Fire_Staff.png?bd547a" alt="firestaff" height="64"> |
| Hunter's Longbow (ours) | Crossbow (ours) | Flintlock Repeater (ours) | Black Powder Revolver (ours) | Hand Cannon (ours) | Ember Fire Staff |
| <img src="../art/fire_brigade_whistle.png" alt="st_fire_brigade_whistle" height="64"> | <img src="https://dontstarve.wiki.gg/images/Axe.png?e4d46a" alt="axe" height="64"> | <img src="https://dontstarve.wiki.gg/images/Pickaxe.png?322f3c" alt="pickaxe" height="64"> |  |  |  |
| Fire Brigade Whistle (ours) | Axe | Pickaxe |  |  |  |

### All weapons

`rules.rules`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Weapon slots `MAX_SLOTS` | 4 |  | Different weapons a player can own |
| Damage per weapon level `LEVEL_DAMAGE_BONUS` | 18% |  | Added for each level after the first |
| Consolation bonus `SLOTS_FULL_MIGHT` | 10% |  | Damage instead of a weapon, once every slot is fully upgraded |
| Chance of a new weapon `NEW_WEAPON_CHANCE` | 25% |  | On the first card, while a slot is free. Otherwise the card upgrades a weapon the player has |
| Chance that a gun jams `JAM_CHANCE` | 10% |  | For every shot with a gun. A jammed shot does nothing |
| A jam takes `JAM_SECONDS` | 1s |  | On top of the normal time between shots. Attack speed does not shorten it |

## Weapons

### Iron Broadsword

`weapons.iron_broadsword` (Common, Sword)

<img src="../art/knight_sword.png" alt="st_knight_sword" height="110">

Slashes every enemy in front of you. 28 damage every 1.15s.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 28 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.15s |  | Before attack speed bonuses |
| Attack speed per level `speed_per_level` | 15% |  | Added for each level after the first, together with all other attack speed |
| Fastest possible `min_cd` | 0.25s |  | Attack speed cannot go below this |
| Range `range` | 4.5 units |  | One ground tile is 4 units |
| Swing width `arc_deg` | 140 |  | Degrees; 360 would hit all around |
| Knockback `knockback` | 9 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 70% |  | Multiplies the chance of on-hit powerups |

### Halberd

`weapons.halberd` (Unique, Sword, only Wurt)

<img src="../art/halberd.png" alt="st_halberd" height="110">

Slashes every enemy in front of you. 40 damage every 1.60s. It also chops trees, 100% faster with an axe.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 40 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.6s |  | Before attack speed bonuses |
| Attack speed per level `speed_per_level` | 15% |  | Added for each level after the first, together with all other attack speed |
| Fastest possible `min_cd` | 0.35s |  | Attack speed cannot go below this |
| Range `range` | 5.2 units |  | One ground tile is 4 units |
| Swing width `arc_deg` | 140 |  | Degrees; 360 would hit all around |
| Chopping power `chop_power` | 1 |  | It also chops trees. 1 is as fast as an axe |
| Faster with an axe `axe_bonus` | 100% |  | Chopping speed added when an axe is in the free hand; 100% is twice as fast as an axe alone |
| Knockback `knockback` | 14 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 80% |  | Multiplies the chance of on-hit powerups |

### Sledgehammer

`weapons.sledgehammer` (Unique, Sword, only Wolfgang)

<img src="../art/sledgehammer.png" alt="st_sledgehammer" height="110">

Smashes the ground and hits everything near the target. 54 damage every 2.00s. It also mines rocks, 100% faster with a pickaxe.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 54 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 2s |  | Before attack speed bonuses |
| Attack speed per level `speed_per_level` | 15% |  | Added for each level after the first, together with all other attack speed |
| Fastest possible `min_cd` | 0.4s |  | Attack speed cannot go below this |
| Range `range` | 5 units |  | One ground tile is 4 units |
| Blast radius `aoe_radius` | 3 units |  | Around the target |
| Mining power `mine_power` | 1 |  | It also mines rocks. 1 is as fast as a pickaxe |
| Faster with a pickaxe `pickaxe_bonus` | 100% |  | Mining speed added when a pickaxe is in the free hand; 100% is twice as fast as a pickaxe alone |
| Knockback `knockback` | 16 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 80% |  | Multiplies the chance of on-hit powerups |

### Battle Spear

`weapons.battle_spear` (Rare, Sword)

<img src="https://dontstarve.wiki.gg/images/Battle_Spear.png?ea18b7" alt="spear_wathgrithr" height="64">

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

`weapons.ham_bat` (Rare, Sword)

<img src="https://dontstarve.wiki.gg/images/Ham_Bat.png?5d0157" alt="hambat" height="64">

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

`weapons.morning_star` (Rare, Sword)

<img src="https://dontstarve.wiki.gg/images/Morning_Star.png?8ab89b" alt="nightstick" height="64">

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

`weapons.hunters_longbow` (Common, Bow)

<img src="../art/bow.png" alt="st_bow" height="110">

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

### Crossbow

`weapons.crossbow` (Rare, Bow)

<img src="../art/crossbow.png" alt="st_crossbow" height="110">

An arrow that goes through up to 5 enemies. 62 damage every 1.90s. +10% crit chance.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 62 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.9s |  | Before attack speed bonuses |
| Fastest possible `min_cd` | 0.4s |  | Attack speed cannot go below this |
| Range `range` | 16 units |  | One ground tile is 4 units |
| Enemies hit per shot `pierce` | 5 |  | The shot stops after this many |
| Knockback `knockback` | 9 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 90% |  | Multiplies the chance of on-hit powerups |
| Extra critical chance `bonus_crit_chance` | 10% |  | Only for this weapon |

### Flintlock Repeater

`weapons.flintlock_repeater` (Unique, Gun, only Wilson)

<img src="../art/black_powder_gun.png" alt="st_black_powder_gun" height="110">

Fast shots that go through up to 3 enemies in a line. 26 damage every 0.75s. 10% of shots jam it for 1s.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 26 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 0.75s |  | Before attack speed bonuses |
| Fastest possible `min_cd` | 0.12s |  | Attack speed cannot go below this |
| Range `range` | 13.5 units |  | One ground tile is 4 units |
| Enemies hit per shot `pierce` | 3 |  | The shot stops after this many |
| Knockback `knockback` | 5.5 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 100% |  | Multiplies the chance of on-hit powerups |
| Attack speed per level `speed_per_level` | 15% |  | Added for each level after the first, together with all other attack speed |

### Black Powder Revolver

`weapons.black_powder_revolver` (Rare, Gun)

<img src="../art/black_powder_revolver.png" alt="st_black_powder_revolver" height="110">

Fast shots at the nearest enemy. 20 damage every 0.55s. +10% crit chance. 20% of shots jam it for 1s.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 20 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 0.55s |  | Before attack speed bonuses |
| Attack speed per level `speed_per_level` | 15% |  | Added for each level after the first, together with all other attack speed |
| Fastest possible `min_cd` | 0.1s |  | Attack speed cannot go below this |
| Slower with split shots `slow_per_extra_shot` | 25% |  | Longer wait between shots, for each extra bullet of Buy One Bullet, Get Two Free |
| Jams more `extra_jam_chance` | 10% |  | Added to the chance that a gun jams, for this gun only |
| Range `range` | 11 units |  | One ground tile is 4 units |
| Enemies hit per shot `pierce` | 1 |  | The shot stops after this many |
| Knockback `knockback` | 4 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 70% |  | Multiplies the chance of on-hit powerups |
| Extra critical chance `bonus_crit_chance` | 10% |  | Only for this weapon |

### Hand Cannon

`weapons.handcannon` (Rare, Gun)

<img src="../art/handcannon.png" alt="st_handcannon" height="110">

A cannonball that blows up everything near its target. 58 damage every 2.10s. 10% of shots jam it for 1s.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 58 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 2.1s |  | Before attack speed bonuses |
| Fastest possible `min_cd` | 0.45s |  | Attack speed cannot go below this |
| Range `range` | 8 units |  | One ground tile is 4 units |
| Blast radius `aoe_radius` | 3.2 units |  | Around the target |
| Knockback `knockback` | 16 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 70% |  | Multiplies the chance of on-hit powerups |

### Ember Fire Staff

`weapons.ember_staff` (Common, Magic)

<img src="https://dontstarve.wiki.gg/images/Fire_Staff.png?bd547a" alt="firestaff" height="64">

A fireball that hits everything near its target. 24 damage every 1.10s. 10% of attacks fail: they burn you for 5 and take 1s longer.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 24 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.1s |  | Before attack speed bonuses |
| Fastest possible `min_cd` | 0.22s |  | Attack speed cannot go below this |
| Range `range` | 12 units |  | One ground tile is 4 units |
| Blast radius `aoe_radius` | 2.6 units |  | Around the target |
| Knockback `knockback` | 3.5 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 60% |  | Multiplies the chance of on-hit powerups |
| Burns its user `burn_chance` | 10% |  | Chance with every attack, which then does nothing else. Once per attack, however many fireballs would fly |
| Burn damage `burn_damage` | 5 |  | To the user, before armour. It never kills, and does not count as a hit |
| A burn takes `burn_seconds` | 1s |  | On top of the normal time between attacks. Attack speed does not shorten it |

### Fire Brigade Whistle

`weapons.fire_brigade_whistle` (Unique, Magic, only Willow)

<img src="../art/fire_brigade_whistle.png" alt="st_fire_brigade_whistle" height="110">

A fireball that hits everything near its target. 27 damage every 1.10s.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Damage `base_damage` | 27 |  | Per hit, before bonuses |
| Time between attacks `base_cd` | 1.1s |  | Before attack speed bonuses |
| Attack speed per level `speed_per_level` | 15% |  | Added for each level after the first, together with all other attack speed |
| Fastest possible `min_cd` | 0.25s |  | Attack speed cannot go below this |
| Range `range` | 12 units |  | One ground tile is 4 units |
| Blast radius `aoe_radius` | 2.8 units |  | Around the target |
| Knockback `knockback` | 4 |  | Push strength; 22 is the most the game applies |
| Powerup trigger share `proc_coeff` | 60% |  | Multiplies the chance of on-hit powerups |

## Tools

### Axe

`tools.axe` (Common)

<img src="https://dontstarve.wiki.gg/images/Axe.png?e4d46a" alt="axe" height="64">

It has no settings of its own.

### Pickaxe

`tools.pickaxe` (Common)

<img src="https://dontstarve.wiki.gg/images/Pickaxe.png?322f3c" alt="pickaxe" height="64">

It has no settings of its own.
