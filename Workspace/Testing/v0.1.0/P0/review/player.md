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
| Backpack size `backpack_size` | 30 |  | For characters without their own number on the characters page. This many of the heaviest material also give the full slowdown. Food, weapons and tools are not counted |
| Drop-off range `drop_off_range` | 4 units |  | How close to the storage box the backpack empties |
| Gems come from `gem_range` | 2.25 units |  | How close an experience gem must be before it comes to a player |

### Food and death

`rules.survival`

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Healing from food `heal_per_hunger` | 0.5 |  | Health for each point of hunger the food restores |
| Cooked food heals `cooked_heal` | x2 |  | Times as much for every point of hunger. Players cook on the Forge's Campfire |
| Smoked food keeps `smoked_keeps` | x10 |  | As long as the same food when cooked |
| Time until you return `respawn_seconds` | 60s |  |  |
| Hunger on return `respawn_hunger` | 50% |  | At least this much |

### While the Fortress is destroyed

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

### Emergency Pierogi

`rules.heal_card`

A card that heals at once, sometimes offered at a level-up or from a gift box.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Chance `heal_card_chance` | 5% |  | Per level-up or gift box. It takes the place of a random one of the three cards |
| Heals `heal_card_share` | 100% |  | Of maximum health, right away |
| Fills the stomach `heal_card_hunger` | 100% |  | Of maximum hunger, right away |

### Gem Vacuum

`rules.gem_card`

A card that pulls every experience gem on the ground to you, sometimes offered at a level-up or from a gift box.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Chance `gem_card_chance` | 5% |  | Per level-up or gift box. It takes the place of a random one of the three cards |
| Fewest gems `gem_card_least` | 10 |  | Only offered while this many lie on the ground |

### Supply drop

`rules.supply_card`

A card with a stack of logs, rocks, flint, twigs or grass, sometimes offered at a level-up or from a gift box. It goes straight into storage.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Chance `supply_chance` | 10% |  | Per level-up or gift box. It takes the place of a random one of the three cards |
| Smallest stack `supply_least` | 10 |  |  |
| Largest stack `supply_most` | 50 |  |  |
| Steps `supply_step` | 5 |  | Stacks are a multiple of this |
| Lean towards small stacks `supply_lean` | 3 |  | At wave 1. 1 makes every size equally likely; higher favours small ones |
| Less lean per wave `supply_lean_less` | 0.2 |  | Until every size is equally likely |
