# Powerups

<!-- GENERATED from manifests/powerups.json. Only the "Change to" column is yours to edit. -->

Picked from level-up cards. The second card is always a skill and the third a fortress upgrade, which works for the whole team. Copies stack without a limit.

To change a number, write the new one under "Change to" and run `python tools/build_defs.py --apply`.

### Beefalo Boot of Yeeting

`powerups.beefalo_boot` (Common)

Hits knock enemies back 25% further.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Knockback `knockback_per_stack` | 25% | 50% | 75% |  | More knockback on every hit |

### Comically Large Magnifying Glass

`powerups.magnifying_glass` (Common)

+10% crit chance and +15% crit damage.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Critical damage `crit_damage_per_stack` | 15% | 30% | 45% |  | Added for every critical level of a hit |
| Critical chance `crit_chance_per_stack` | 10% | 20% | 30% |  | Above 100% a hit can crit twice or more |

### Loaded Maxwell Dice

`powerups.loaded_maxwell_dice` (Uncommon)

+15% crit chance. Double crits have a 15% chance to drop 1 gold.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Critical chance `crit_chance_per_stack` | 15% | 30% | 45% |  | Above 100% a hit can crit twice or more |
| Gold chance `overcrit_gold_chance` | 15% | 30% | 45% |  | For 1 gold, on a double critical or better |

### Volt Goat Static Socks

`powerups.volt_goat_socks` (Common)

Hits have up to a 14% chance to zap 3 nearby enemies for 18.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Chance per hit `base_proc_chance` | 14% | 28% | 42% |  | Times the weapon's trigger share |
| Zap damage `chain_damage` | 18 | 36 | 54 |  | Per enemy, before bonuses |
| Enemies zapped `chain_count` | 3 |  |  |  | Besides the one you hit |
| Zap range `chain_range` | 6.5 units |  |  |  | From the enemy you hit |

### Spontaneous Combustion Muffin

`powerups.spontaneous_muffin` (Uncommon)

Hits have up to a 16% chance to explode for 28 damage.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Blast radius `blast_radius` | 3 units |  |  |  | Around the enemy |
| Blast damage `blast_damage` | 28 | 56 | 84 |  | Before bonuses |
| Chance per hit `base_proc_chance` | 16% | 32% | 48% |  | Times the weapon's trigger share |
| Blast knockback `blast_knockback` | 4 |  |  |  | Push strength |
| Gather to unlock `unlock` | 3 twigs, 4 berries |  |  |  | The card appears only after gathering these |

### Angry Bee in a Mason Jar

`powerups.angry_bee_jar` (Common)

Hits have up to a 12% chance to sting for 24 and slow the enemy.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Enemy speed `slow_mult` | x0.75 |  |  |  | Movement speed while slowed |
| Sting damage `sting_damage` | 24 | 48 | 72 |  | Before bonuses |
| Chance per hit `base_proc_chance` | 12% | 24% | 36% |  | Times the weapon's trigger share |
| Slow lasts `slow_duration` | 2.5s |  |  |  | Restarts with every trigger |

### Screaming Mandrake in a Pocket

`powerups.screaming_mandrake` (Uncommon)

When you are hurt, stuns nearby enemies for 1.5s. Recharges in 16s.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Stun lasts `stun_duration` | 1.5s |  | Enemies stand still |
| Stun radius `shriek_radius` | 7.5 units |  | Around you |
| Recharge time `cooldown` | 16s |  | With one copy |
| Recharge faster `cooldown_less_per_stack` | 2s |  | Less for each further copy |
| Fastest recharge `min_cooldown` | 5s |  | More copies cannot go below this |
| Gather to unlock `unlock` | 2 carrot, 4 petals |  | The card appears only after gathering these |

### Weaponized Wet Goop

`powerups.weaponized_wet_goop` (Rare)

Hits have up to a 15% chance to slow an enemy and make it take 25% more damage, for 4s.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Enemy speed `slow_mult` | x0.7 |  |  |  | Movement speed while slowed |
| Chance per hit `base_proc_chance` | 15% | 30% | 45% |  | Times the weapon's trigger share |
| Effect lasts `duration` | 4s |  |  |  | Slow and extra damage; restarts with every trigger |
| Extra damage taken `vuln_bonus` | 25% |  |  |  | By the enemy; each trigger adds this again |
| Most extra damage taken `vuln_max` | 100% |  |  |  | However often it triggers |
| Gather to unlock `unlock` | 2 rocks, 5 cutgrass, 4 berries |  |  |  | The card appears only after gathering these |

### Coward's Running Shoes

`powerups.cowards_shoes` (Common)

You move 12% faster.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Movement speed `move_speed_per_stack` | 12% | 24% | 36% |  |  |

### Matching Best-Friend Bracelets

`powerups.best_friend_bracelets` (Uncommon)

+10% damage and +5% crit chance for each teammate who also has these.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Critical chance per ally `coop_crit_per_ally` | 5% |  | For each teammate who also has it. More copies add nothing |
| Damage per ally `coop_might_per_ally` | 10% |  | For each teammate who also has it. More copies add nothing |

### Overcaffeinated Jellybeans

`powerups.overcaffeinated_jellybeans` (Common)

All your weapons attack 10% faster.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Attack speed, all weapons `attack_speed_per_stack` | 10% | 20% | 30% |  |  |

### Impatient War Horn

`powerups.impatient_war_horn` (Uncommon)

Each kill makes you attack 5% faster for 4s, up to 5 kills in a row.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Attack speed per kill `frenzy_speed_per_stack` | 5% | 10% | 15% |  | All weapons |
| Kills that count `frenzy_kills` | 5 |  |  |  | More kills in a row add nothing |
| Lasts `frenzy_duration` | 4s |  |  |  | Restarts with every kill |

### Unionized Catapult Wrench

`powerups.unionized_wrench` (Common, fortress)

All towers fire 15% faster.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Tower attack speed `turret_rof_per_stack` | 15% | 30% | 45% |  | Counts the copies of the whole team |

### Illegal Gate Spikes

`powerups.illegal_gate_spikes` (Rare, fortress)

Gates and walls deal 30 damage to enemies that hit them.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Damage to attackers `gate_thorns_per_stack` | 30 | 60 | 90 |  | Per bite on a gate or wall; counts the copies of the whole team |
| Gather to unlock `unlock` | 3 flint, 6 twigs |  |  |  | The card appears only after gathering these |

### Trampoline Battlements

`powerups.trampoline_battlements` (Common, fortress)

Gates and walls kick back every enemy that hits them. More copies kick harder.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Kick `wall_kick_per_stack` | 9 | 18 | 27 |  | Push strength; 22 is the most the game applies |

### Beefalo-Wool Insulation

`powerups.beefalo_wool_insulation` (Common, fortress)

Walls, gates and towers have 25% more health.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Health `fort_health_per_stack` | 25% | 50% | 75% |  | Walls, gates and towers |

### Night-Shift Masons

`powerups.night_shift_masons` (Uncommon, fortress)

Walls, gates and towers that still stand repair 0.5% of their health every second.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Repair per second `fort_repair_per_stack` | 0.5% | 1% | 1.5% |  | Of the full health, while it stands |

### Pointier Ammunition

`powerups.pointier_ammunition` (Common, fortress)

All towers deal 20% more damage.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Tower damage `turret_damage_per_stack` | 20% | 40% | 60% |  | All towers |

### Nosy Lookout

`powerups.nosy_lookout` (Common, fortress)

All towers reach 15% further.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Tower range `turret_range_per_stack` | 15% | 30% | 45% |  | All towers |

### Frozen Cannon Grease

`powerups.frozen_cannon_grease` (Uncommon, fortress)

Enemies hit by a tower are 20% slower for 2s.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Slows by `chill_per_stack` | 20% | 40% | 60% |  | Enemies keep at least 40% of their speed |
| Slow lasts `slow_duration` | 2s |  |  |  | Restarts with every trigger |

### Explosive Rubble

`powerups.explosive_rubble` (Uncommon, fortress)

A wall, gate or tower that breaks explodes and deals 90 damage to enemies nearby.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Blast damage `rubble_damage` | 90 | 180 | 270 |  | To every enemy close by |
| Blast radius `rubble_radius` | 5 units |  |  |  | Around the middle of the piece |

### Cosy Hearth

`powerups.cosy_hearth` (Rare, fortress)

Players inside the walls heal 0.5 health every second.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Healing per second `hearth_heal_per_stack` | 0.5 | 1.0 | 1.5 |  | Health, for players inside the walls |

### Pop-Up Spikes

`powerups.pop_up_spikes` (Uncommon, fortress)

Every 3 seconds, spikes shoot out of gates and walls and deal 18 damage to enemies close by.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| Spike damage `spike_damage` | 18 | 36 | 54 |  | To every enemy close to a standing wall or gate |
| Time between spikes `spike_seconds` | 3s |  |  |  | Whole seconds |
