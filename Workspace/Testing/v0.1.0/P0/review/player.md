# Player rules

<!-- GENERATED from manifests/player.json. Only the "Change to" column is yours to edit. -->

These apply to every character.

To change a number, write the new one under "Change to" and run `python Tools/build_defs.py --apply`.

### Critical hits

`rules.combat`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Critical chance `crit_chance` | 10% |  | Before any powerup |
| Critical damage `crit_damage` | 100% |  | Extra damage of a critical hit |

### Gathering

`rules.gathering`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Backpack size `backpack_size` | 30 |  | Materials one player can carry, all kinds together. Food, weapons and tools are not counted |
| Drop-off range `drop_off_range` | 4 units |  | How close to the storage box the backpack empties |

### Food and death

`rules.survival`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Healing from food `heal_per_hunger` | 0.5 |  | Health for each point of hunger the food restores |
| Cooked food heals `cooked_heal` | x2 |  | Times as much for every point of hunger. Players cook on the Forge's Campfire |
| Time until you return `respawn_seconds` | 60s |  |  |
| Hunger on return `respawn_hunger` | 50% |  | At least this much |

### While the Citadel is destroyed

`rules.fallen`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Movement speed `speed` | x0.85 |  |  |
| Hunger drain `hunger` | x1.5 |  |  |
| Damage `damage` | x0.75 |  |  |

### Team levels

`rules.levelling`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| XP for a level, fixed part `xp_base` | 25 |  | Level n needs: fixed + (per level x n) + (curve x n to the power) |
| XP for a level, per level `xp_per_level` | 15 |  |  |
| XP for a level, curve `xp_curve` | 3.2 |  |  |
| XP for a level, power `xp_power` | 1.65 |  |  |

### Gold

`rules.economy`

One treasury for the whole team. Where gold comes from and what it pays for: [game rules](game-rules.md).

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Gold at the start `start_gold` | 12 |  |  |

### Kissing a frog

`rules.frog`

Once a day for each player, ready again at dawn.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Heals `frog_heal` | 50% |  | Of maximum health |
| Runs for `frog_run_seconds` | 4s |  | Away in a random direction |
| Running speed `frog_run_speed` | x1.5 |  | Of a frog's fastest hop |
