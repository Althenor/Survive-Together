# Enemies

<!-- GENERATED from manifests/enemies.json. Only the "Change to" column is yours to edit. -->

Monsters come in growing numbers and get only a little stronger, all day long and not in steps. New monsters join at night along the way, and a boss comes at nightfall of waves 10 and 20. By day only spiders come. At night every second spider is a besieger, who heads for the Fortress.

To change a number, write the new one under "Change to" and run `python Tools/build_defs.py --apply`.

## Side by side

Pictures marked (ours) were drawn for this mod. The others are DST's own art, shown from the [Don't Starve Wiki](https://dontstarve.wiki.gg/); art by Klei Entertainment.

| <img src="https://dontstarve.wiki.gg/images/Spider.png?71804f" alt="spider" height="64"> | <img src="https://dontstarve.wiki.gg/images/Spider_Warrior.png?ef1b34" alt="spider_warrior" height="64"> | <img src="https://dontstarve.wiki.gg/images/thumb/Hound.png/61px-Hound.png?40f531" alt="hound" height="64"> | <img src="https://dontstarve.wiki.gg/images/thumb/Clockwork_Knight.png/29px-Clockwork_Knight.png?221a81" alt="knight" height="64"> | <img src="https://dontstarve.wiki.gg/images/thumb/Crawling_Horror.png/70px-Crawling_Horror.png?27cbf7" alt="crawling_horror" height="64"> | <img src="https://dontstarve.wiki.gg/images/Spitter.png?472894" alt="spider_spitter" height="64"> |
|:-:|:-:|:-:|:-:|:-:|:-:|
| Spider | Spider Warrior | Hound | Clockwork Knight | Crawling Horror | Spitter |
| <img src="https://dontstarve.wiki.gg/images/Cave_Spider.png?935018" alt="spider_hider" height="64"> | <img src="https://dontstarve.wiki.gg/images/thumb/Red_Hound.png/61px-Red_Hound.png?ea39fe" alt="firehound" height="64"> | <img src="https://dontstarve.wiki.gg/images/thumb/Clockwork_Rook.png/59px-Clockwork_Rook.png?f241e8" alt="rook" height="64"> | <img src="https://dontstarve.wiki.gg/images/Moleworm.png?2334f1" alt="mole" height="64"> | <img src="https://dontstarve.wiki.gg/images/thumb/Spider_Queen.png/103px-Spider_Queen.png?1bd4d9" alt="spiderqueen" height="64"> | <img src="https://dontstarve.wiki.gg/images/thumb/Varg.png/78px-Varg.png?111af1" alt="warg" height="64"> |
| Cave Spider | Red Hound | Clockwork Rook | Butcher Mole | Spider Queen | Varg |

## Night by night

At nightfall, worked out from the settings further down. Numbers and strength are multiples of the first morning and are also shown at the top of the screen. After the last row the share of new monsters stays the same, the numbers keep growing, and the strength grows to its maximum.

| Wave | Monsters every 1.8s | Numbers | Strength of each | New monsters | Go for Torch Stands, Campfires | Who comes, and how strong |
|---|---|---|---|---|---|---|
| 1 | 5 | x1.53 | x1.01 | None | None | Spider 45 health, 8 damage |
| 2 | 7 | x2.14 | x1.02 | None | 2%, 1% | Spider 46 health, 8 damage |
| 3 | 9 | x2.74 | x1.03 | 5% | 4%, 2% | Spider 46 health, 8 damage; Spider Warrior 93 health, 12 damage |
| 4 | 11 | x3.35 | x1.04 | 6% | 6%, 3% | Spider 47 health, 8 damage; Spider Warrior 93 health, 12 damage; Crawling Horror 145 health, 15 damage |
| 5 | 13 | x3.95 | x1.05 | 8% | 8%, 4% | Spider 47 health, 8 damage; Spider Warrior 94 health, 13 damage; Hound 63 health, 10 damage; Crawling Horror 147 health, 15 damage |
| 6 | 15 | x4.56 | x1.06 | 9% | 10%, 5% | Spider 48 health, 8 damage; Spider Warrior 95 health, 13 damage; Hound 64 health, 11 damage; Crawling Horror 148 health, 15 damage |
| 7 | 17 | x5.17 | x1.07 | 10% | 12%, 6% | Spider 48 health, 9 damage; Spider Warrior 96 health, 13 damage; Hound 64 health, 11 damage; Clockwork Knight 374 health, 27 damage; Crawling Horror 150 health, 15 damage |
| 8 | 19 | x5.77 | x1.08 | 11% | 14%, 7% | Spider 49 health, 9 damage; Spider Warrior 97 health, 13 damage; Hound 65 health, 11 damage; Clockwork Knight 378 health, 27 damage; Crawling Horror 151 health, 15 damage |
| 9 | 21 | x6.38 | x1.09 | 12% | 16%, 8% | Spider 49 health, 9 damage; Spider Warrior 98 health, 13 damage; Hound 65 health, 11 damage; Clockwork Knight 381 health, 27 damage; Crawling Horror 152 health, 15 damage |
| 10 | 23 | x6.98 | x1.10 | 14% | 18%, 9% | Spider 49 health, 9 damage; Spider Warrior 99 health, 13 damage; Hound 66 health, 11 damage; Clockwork Knight 385 health, 27 damage; Crawling Horror 154 health, 15 damage; **boss: Spider Queen**, 8,000 health |
| 11 | 25 | x7.59 | x1.11 | 15% | 20%, 10% | Spider 50 health, 9 damage; Spider Warrior 100 health, 13 damage; Hound 67 health, 11 damage; Clockwork Knight 388 health, 28 damage; Crawling Horror 155 health, 16 damage; Spitter 122 health, 11 damage |
| 12 | 27 | x8.20 | x1.12 | 15% | 20%, 10% | Spider 50 health, 9 damage; Spider Warrior 101 health, 13 damage; Hound 67 health, 11 damage; Clockwork Knight 392 health, 28 damage; Crawling Horror 157 health, 16 damage; Spitter 123 health, 11 damage |
| 13 | 29 | x8.80 | x1.13 | 15% | 20%, 10% | Spider 51 health, 9 damage; Spider Warrior 102 health, 14 damage; Hound 68 health, 11 damage; Clockwork Knight 395 health, 28 damage; Crawling Horror 158 health, 16 damage; Spitter 124 health, 11 damage |
| 14 | 31 | x9.41 | x1.14 | 15% | 20%, 10% | Spider 51 health, 9 damage; Spider Warrior 102 health, 14 damage; Hound 68 health, 11 damage; Clockwork Knight 399 health, 28 damage; Crawling Horror 159 health, 16 damage; Spitter 125 health, 11 damage; Cave Spider 182 health, 14 damage |
| 15 | 33 | x10.02 | x1.15 | 15% | 20%, 10% | Spider 52 health, 9 damage; Spider Warrior 103 health, 14 damage; Hound 69 health, 11 damage; Clockwork Knight 402 health, 29 damage; Crawling Horror 161 health, 16 damage; Spitter 126 health, 11 damage; Cave Spider 184 health, 14 damage |
| 16 | 35 | x10.62 | x1.16 | 15% | 20%, 10% | Spider 52 health, 9 damage; Spider Warrior 104 health, 14 damage; Hound 70 health, 12 damage; Clockwork Knight 406 health, 29 damage; Crawling Horror 162 health, 16 damage; Spitter 127 health, 12 damage; Cave Spider 185 health, 14 damage; Red Hound 139 health, 19 damage; Clockwork Rook 695 health, 41 damage |
| 17 | 37 | x11.23 | x1.17 | 15% | 20%, 10% | Spider 53 health, 9 damage; Spider Warrior 105 health, 14 damage; Hound 70 health, 12 damage; Clockwork Knight 409 health, 29 damage; Crawling Horror 164 health, 16 damage; Spitter 129 health, 12 damage; Cave Spider 187 health, 14 damage; Red Hound 140 health, 19 damage; Clockwork Rook 701 health, 41 damage |
| 18 | 39 | x11.83 | x1.18 | 15% | 20%, 10% | Spider 53 health, 9 damage; Spider Warrior 106 health, 14 damage; Hound 71 health, 12 damage; Clockwork Knight 413 health, 29 damage; Crawling Horror 165 health, 17 damage; Spitter 130 health, 12 damage; Cave Spider 189 health, 14 damage; Red Hound 141 health, 19 damage; Clockwork Rook 707 health, 41 damage |
| 19 | 41 | x12.44 | x1.19 | 15% | 20%, 10% | Spider 53 health, 10 damage; Spider Warrior 107 health, 14 damage; Hound 71 health, 12 damage; Clockwork Knight 416 health, 30 damage; Crawling Horror 166 health, 17 damage; Spitter 131 health, 12 damage; Cave Spider 190 health, 14 damage; Red Hound 143 health, 19 damage; Clockwork Rook 713 health, 42 damage |
| 20 | 43 | x13.05 | x1.20 | 15% | 20%, 10% | Spider 54 health, 10 damage; Spider Warrior 108 health, 14 damage; Hound 72 health, 12 damage; Clockwork Knight 420 health, 30 damage; Crawling Horror 168 health, 17 damage; Spitter 132 health, 12 damage; Cave Spider 192 health, 14 damage; Red Hound 144 health, 19 damage; Clockwork Rook 719 health, 42 damage; **boss: Varg**, 8,000 health |
| 21 | 45 | x13.65 | x1.21 | 15% | 20%, 10% | Spider 54 health, 10 damage; Spider Warrior 109 health, 15 damage; Hound 73 health, 12 damage; Clockwork Knight 423 health, 30 damage; Crawling Horror 169 health, 17 damage; Spitter 133 health, 12 damage; Cave Spider 193 health, 15 damage; Red Hound 145 health, 19 damage; Clockwork Rook 725 health, 42 damage |

### Spider

`enemies.swarmer`

<img src="https://dontstarve.wiki.gg/images/Spider.png?71804f" alt="spider" height="110">

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health `health` | 45 |  |  |
| Speed at night `move_speed` | 4.2 units |  | Per second. Players run at 6 |
| Speed by day `day_speed` | x0.68 |  | Of the night speed |
| Bite damage `attack_damage` | 8 |  | Before the player's armour |
| Time between bites `attack_cd` | 1s |  | The bite animation takes 0.8s |
| Bite range `attack_range` | 1.9 units |  |  |
| Besieger damage to buildings `siege_damage` | x2 |  | Per bite, from a monster that attacks a building |
| XP per kill `xp` | 3 |  |  |
| Chance to drop 1 gold `gold_chance` | 10% |  |  |

### Spider Warrior

`enemies.spider_warrior`

<img src="https://dontstarve.wiki.gg/images/Spider_Warrior.png?ef1b34" alt="spider_warrior" height="110">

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
| Besieger damage to buildings `siege_damage` | x2 |  | Per bite, from a monster that attacks a building |
| XP per kill `xp` | 6 |  |  |
| Chance to drop 1 gold `gold_chance` | 20% |  |  |
| Chance of its own material `own_drop_chance` | 2% |  | Besides the usual drops. Which one is in the list above |

### Hound

`enemies.hound`

<img src="https://dontstarve.wiki.gg/images/thumb/Hound.png/61px-Hound.png?40f531" alt="hound" height="110">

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
| Besieger damage to buildings `siege_damage` | x1 |  | Per bite, from a monster that attacks a building |
| XP per kill `xp` | 5 |  |  |
| Chance to drop 1 gold `gold_chance` | 15% |  |  |
| Chance of its own material `own_drop_chance` | 2% |  | Besides the usual drops. Which one is in the list above |

### Clockwork Knight

`enemies.clockwork_knight`

<img src="https://dontstarve.wiki.gg/images/thumb/Clockwork_Knight.png/29px-Clockwork_Knight.png?221a81" alt="knight" height="110">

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
| Besieger damage to buildings `siege_damage` | x3 |  | Per bite, from a monster that attacks a building |
| XP per kill `xp` | 20 |  |  |
| Chance to drop 1 gold `gold_chance` | 100% |  |  |
| Chance of its own material `own_drop_chance` | 5% |  | Besides the usual drops. Which one is in the list above |

### Crawling Horror

`enemies.crawling_horror`

<img src="https://dontstarve.wiki.gg/images/thumb/Crawling_Horror.png/70px-Crawling_Horror.png?27cbf7" alt="crawling_horror" height="110">

Walks slowly and bites rarely, but players close to it walk slower until it is dead. Several do not add up. Its bite sets hay and wood on fire, and then it disappears: see Burning walls.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| First wave `appears_wave` | 4 |  | Comes at night from this wave on |
| Weight among the new monsters `mix` | 4 |  | Twice the number comes twice as often |
| Health `health` | 140 |  |  |
| Speed at night `move_speed` | 3 units |  | Per second. Players run at 6 |
| Speed by day `day_speed` | x0.68 |  | Of the night speed |
| Bite damage `attack_damage` | 14 |  | Before the player's armour |
| Time between bites `attack_cd` | 1.6s |  | The bite animation takes 0.8s |
| Bite range `attack_range` | 2.2 units |  |  |
| Besieger damage to buildings `siege_damage` | x1 |  | Per bite, from a monster that attacks a building |
| Players close to it walk slower `dread_slow` | 5% |  | Until it is dead or far away |
| How close `dread_radius` | 7 units |  |  |
| XP per kill `xp` | 9 |  |  |
| Chance to drop 1 gold `gold_chance` | 25% |  |  |

### Spitter

`enemies.spider_spitter`

<img src="https://dontstarve.wiki.gg/images/Spitter.png?472894" alt="spider_spitter" height="110">

Spits from a distance, over the walls. The first monster that walls alone do not stop. Its spit flies slowly enough to step aside.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| First wave `appears_wave` | 11 |  | Comes at night from this wave on |
| Weight among the new monsters `mix` | 6 |  | Twice the number comes twice as often |
| Health `health` | 110 |  |  |
| Speed at night `move_speed` | 3.8 units |  | Per second. Players run at 6 |
| Speed by day `day_speed` | x0.68 |  | Of the night speed |
| Bite damage `attack_damage` | 10 |  | Before the player's armour |
| Time between bites `attack_cd` | 2.5s |  | The bite animation takes 0.8s |
| Bite range `attack_range` | 11 units |  |  |
| Besieger damage to buildings `siege_damage` | x1 |  | Per bite, from a monster that attacks a building |
| Speed of its spit `spit_speed` | 14 units |  | Per second. Players run at 6. It spits instead of biting, over walls too |
| XP per kill `xp` | 10 |  |  |
| Chance to drop 1 gold `gold_chance` | 25% |  |  |
| Chance of its own material `own_drop_chance` | 2% |  | Besides the usual drops. Which one is in the list above |

### Cave Spider

`enemies.spider_hider`

<img src="https://dontstarve.wiki.gg/images/Cave_Spider.png?935018" alt="spider_hider" height="110">

Hides in its shell when it is hit and then takes far less damage for a moment. Slow, heavy weapons beat it, because the first hit counts in full.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| First wave `appears_wave` | 14 |  | Comes at night from this wave on |
| Weight among the new monsters `mix` | 6 |  | Twice the number comes twice as often |
| Health `health` | 160 |  |  |
| Speed at night `move_speed` | 3.4 units |  | Per second. Players run at 6 |
| Speed by day `day_speed` | x0.68 |  | Of the night speed |
| Bite damage `attack_damage` | 12 |  | Before the player's armour |
| Time between bites `attack_cd` | 1.4s |  | The bite animation takes 0.8s |
| Bite range `attack_range` | 2 units |  |  |
| Besieger damage to buildings `siege_damage` | x2 |  | Per bite, from a monster that attacks a building |
| Hides for `shell_seconds` | 2s |  | After a hit. It neither walks nor bites meanwhile |
| Comes out for at least `shell_wait` | 4s |  | Before it can hide again |
| Less damage in its shell `shell_less` | 75% |  | From everything, towers too |
| XP per kill `xp` | 12 |  |  |
| Chance to drop 1 gold `gold_chance` | 25% |  |  |
| Chance of its own material `own_drop_chance` | 2% |  | Besides the usual drops. Which one is in the list above |

### Red Hound

`enemies.firehound`

<img src="https://dontstarve.wiki.gg/images/thumb/Red_Hound.png/61px-Red_Hound.png?ea39fe" alt="firehound" height="110">

Leaves fire behind when it dies. Players who touch it catch fire, and a wall, gate or tower of hay or wood next to it can too.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| First wave `appears_wave` | 16 |  | Comes at night from this wave on |
| Weight among the new monsters `mix` | 5 |  | Twice the number comes twice as often |
| Health `health` | 120 |  |  |
| Speed at night `move_speed` | 5.8 units |  | Per second. Players run at 6 |
| Speed by day `day_speed` | x0.68 |  | Of the night speed |
| Bite damage `attack_damage` | 16 |  | Before the player's armour |
| Time between bites `attack_cd` | 1s |  | The bite animation takes 0.8s |
| Bite range `attack_range` | 2 units |  |  |
| Besieger damage to buildings `siege_damage` | x1 |  | Per bite, from a monster that attacks a building |
| Its fire burns for `embers_seconds` | 4s |  |  |
| Size of the fire `embers_radius` | 1.8 units |  | Players this close catch fire. How much that hurts is under Burning on the effects page |
| Chance to light a wall `embers_wall_chance` | 15% |  | Once, for the nearest piece of hay or wood next to it. Halved by rain |
| XP per kill `xp` | 12 |  |  |
| Chance to drop 1 gold `gold_chance` | 30% |  |  |
| Chance of its own material `own_drop_chance` | 2% |  | Besides the usual drops. Which one is in the list above |

### Clockwork Rook

`enemies.rook`

<img src="https://dontstarve.wiki.gg/images/thumb/Clockwork_Rook.png/59px-Clockwork_Rook.png?f241e8" alt="rook" height="110">

Paws the ground, then charges in a straight line. **The wall or gate in its way breaks at once**, whether hay, wood or stone, and the Rook is dazed for a moment: the time to hit it. Towers are too heavy for that and only get damaged. Players in its way are run over once. A stun, a tendril or Suspicious Marble stops the charge. Up close it gores like any other monster.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| First wave `appears_wave` | 16 |  | Comes at night from this wave on |
| Weight among the new monsters `mix` | 1 |  | Twice the number comes twice as often |
| Health `health` | 600 |  |  |
| Speed at night `move_speed` | 3.4 units |  | Per second. Players run at 6 |
| Speed by day `day_speed` | x0.68 |  | Of the night speed |
| Bite damage `attack_damage` | 35 |  | Before the player's armour |
| Time between bites `attack_cd` | 2s |  | The bite animation takes 0.8s |
| Bite range `attack_range` | 2.8 units |  |  |
| Besieger damage to buildings `siege_damage` | x3 |  | Per bite, from a monster that attacks a building |
| Charge: length `charge_range` | 14 units |  |  |
| Charge: speed `charge_speed` | 11 |  | Players walk at about 6 |
| Charge: rest `charge_every` | 12s |  | Between two charges. The first comes after a third of it |
| Charge: warning `charge_windup` | 1s |  | It paws the ground before it runs |
| Charge: damage `charge_damage` | 50 |  | To each player in the way, once. A tower takes it times its damage to buildings |
| Charge: dazed `charge_daze` | 4s |  | After it has run into a wall, gate or tower |
| XP per kill `xp` | 40 |  |  |
| Chance to drop 1 gold `gold_chance` | 100% |  |  |
| Chance of its own material `own_drop_chance` | 30% |  | Besides the usual drops. Which one is in the list above |

### Butcher Mole

`enemies.butcher_mole` (boss)

<img src="https://dontstarve.wiki.gg/images/Moleworm.png?2334f1" alt="mole" height="110">

Hunts one player at a random time, day or night, and is not part of the waves. Very dangerous: standing still next to it kills most characters in seconds. Killing it is rewarded, see Loot. How it hunts is under Ambush.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health `health` | 800 |  |  |
| Bite damage `attack_damage` | 30 |  | Before the player's armour |
| Time between bites `attack_cd` | 0.8s |  | The bite animation takes 0.8s |
| Bite range `attack_range` | 3.4 units |  |  |
| XP per kill `xp` | 80 |  |  |
| Chance to drop 1 gold `gold_chance` | 100% |  |  |

**Every one you kill makes the next one stronger**

After each Butcher Mole the team kills, the next one has x1.025 the health, damage and XP. One that leaves alive comes back just as strong. The time between its bites is divided by 1.025 with each kill, but never gets shorter than 0.4 seconds. There is no limit to the rest. Health and damage are also multiplied by the strength of the current wave, which is not in this table.

| Killed so far | Stronger | Health | Bite damage | Burst damage | XP | Time between bites | Enraged |
|---|---|---|---|---|---|---|---|
| 0 | x1.000 | 800 | 30 | 40 | 80 | 0.80s | 0.62s |
| 1 | x1.025 | 820 | 31 | 41 | 82 | 0.78s | 0.60s |
| 2 | x1.051 | 840 | 32 | 42 | 84 | 0.76s | 0.59s |
| 5 | x1.131 | 905 | 34 | 45 | 91 | 0.71s | 0.54s |
| 10 | x1.280 | 1,024 | 38 | 51 | 102 | 0.62s | 0.48s |
| 20 | x1.639 | 1,311 | 49 | 66 | 131 | 0.49s | 0.40s |
| 30 | x2.098 | 1,678 | 63 | 84 | 168 | 0.40s | 0.40s |
| 50 | x3.437 | 2,750 | 103 | 137 | 275 | 0.40s | 0.40s |
| 100 | x11.814 | 9,451 | 354 | 473 | 945 | 0.40s | 0.40s |

### Spider Queen

`enemies.spiderqueen` (boss)

<img src="https://dontstarve.wiki.gg/images/thumb/Spider_Queen.png/103px-Spider_Queen.png?1bd4d9" alt="spiderqueen" height="110">

Heads for the Keep, shoots at players and at the walls, and lays spiders as long as she lives.

**Web volley**: spits 5 webs in a fan, like a split Flintlock shot. Who is hit moves and attacks 50% slower for 5 seconds. Webs fly over walls and reach the top of the Keep. **Poison:** every second volley also brings 3 globs of poison. Each leaves a puddle for 10 seconds; who steps in it loses 4 health a second, and for 6 more seconds after leaving it. Poison never kills by itself. **Spikes:** she shoots 3 large spikes at the nearest pieces of the fortress. Hay and wood splinter, stone hardly minds. A player in the way is hit instead.

**How to beat it:** Fire burns the web off at once: step to a Torch Stand or Campfire, or let Willow's fire strike next to you. Or sidestep: she rears up before she spits, and spits at where you stood then. Fire does not help against poison: get out of the puddle. Build the walls she comes to in stone before wave 10.

| Setting | Value | 2 copies | 3 copies | Change to | What it does |
|---|---|---|---|---|---|
| First wave `appears_wave` | 10 |  |  |  | Comes at night from this wave on |
| Health `health` | 8000 |  |  |  |  |
| Speed at night `move_speed` | 3.3 units |  |  |  | Per second. Players run at 6 |
| Speed by day `day_speed` | x1 |  |  |  | Of the night speed |
| Bite damage `attack_damage` | 60 |  |  |  | Before the player's armour |
| Time between bites `attack_cd` | 2.8s |  |  |  | The bite animation takes 0.8s |
| Bite range `attack_range` | 4.2 units |  |  |  |  |
| Besieger damage to buildings `siege_damage` | x2 |  |  |  | Per bite, from a monster that attacks a building |
| Webs at once `web_shots` | 5 |  |  |  | Each one flies on its own |
| Spread `web_spread` | 12 |  |  |  | Degrees between two webs |
| Speed of a web `web_speed` | 12 units |  |  |  | Per second. Players run at 6 |
| Reach of the webs `web_range` | 18 units |  |  |  | One side of the fortress is 24 long |
| Time between volleys `web_every` | 6s |  |  |  | Half of it below half health |
| Warning `web_windup` | 0.8s |  |  |  | She rears up before she spits |
| Webbed players move slower `web_slow` | 50% |  |  |  | More webs start the time over but do not add up |
| Webbed players attack slower `web_attack_slow` | 50% |  |  |  | Werewolf claws too |
| A web lasts `web_seconds` | 5s |  |  |  | Unless fire removes it |
| Fire removes it within `web_fire_range` | 3 units |  |  |  | Of a Torch Stand, a Campfire or any of Willow's fire. Burning yourself works too |
| Poison with every `poison_volley` | 2 |  |  |  | Web volley: 2 means every second one |
| Globs of poison `poison_globs` | 3 |  |  |  | Side by side, around where her target stood |
| Size of a puddle `poison_radius` | 2.2 units |  |  |  | From its middle |
| A puddle stays `poison_puddle_seconds` | 10s |  |  |  |  |
| Poison damage `poison_damage` | 4 |  |  |  | Per second, before armour. It never kills |
| Poison lasts `poison_seconds` | 6s |  |  |  | After leaving the puddle. Stepping in again only starts the time over |
| Spikes at once `spike_count` | 3 |  |  |  | Each at another piece of the fortress, the nearest first |
| Time between spikes `spike_every` | 9s |  |  |  |  |
| Reach of the spikes `spike_range` | 16 units |  |  |  | One side of the fortress is 24 long |
| Speed of a spike `spike_speed` | 14 units |  |  |  | Per second. Players run at 6 |
| Warning before spikes `spike_windup` | 1s |  |  |  |  |
| Spike damage `spike_damage` | 120 | 240 | 360 |  | To every enemy close to a standing wall or gate, for each copy the team has |
| Spike: share against stone `spike_stone_share` | 25% |  |  |  | Of the damage above |
| Spike: damage to a player `spike_player_damage` | 40 |  |  |  | Who stands in its way, before armour. The spike stops there |
| Time between broods `brood_every` | 10s |  |  |  |  |
| Spiders in a brood `brood_size` | 3 |  |  |  | One more for each further player |
| Most of her spiders alive `brood_most` | 12 |  |  |  |  |
| XP per kill `xp` | 200 |  |  |  |  |
| Chance to drop 1 gold `gold_chance` | 100% |  |  |  |  |
| Gold for killing him `boss_gold` | 60 |  |  |  | For the treasury |

### Varg

`enemies.warg` (boss)

<img src="https://dontstarve.wiki.gg/images/thumb/Varg.png/78px-Varg.png?111af1" alt="warg" height="110">

Fast, and never alone.

**The hunt:** his howl calls hounds and marks one player. For 8 seconds every hound goes only for that player, and faster.

**How to beat it:** The marked player runs behind a wall or leads the pack past the towers, while the others hit the Varg: during a hunt he stands still.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| First wave `appears_wave` | 20 |  | Comes at night from this wave on |
| Health `health` | 8000 |  |  |
| Speed at night `move_speed` | 5 units |  | Per second. Players run at 6 |
| Speed by day `day_speed` | x1 |  | Of the night speed |
| Bite damage `attack_damage` | 50 |  | Before the player's armour |
| Time between bites `attack_cd` | 2s |  | The bite animation takes 0.8s |
| Bite range `attack_range` | 4 units |  |  |
| Besieger damage to buildings `siege_damage` | x2 |  | Per bite, from a monster that attacks a building |
| Time between howls `howl_every` | 15s |  |  |
| Hounds that come `howl_hounds` | 6 |  | Two more for each further player |
| A hunt lasts `hunt_seconds` | 8s |  |  |
| Hounds run faster `hunt_speed` | 30% |  | During the hunt |
| XP per kill `xp` | 400 |  |  |
| Chance to drop 1 gold `gold_chance` | 100% |  |  |
| Gold for killing him `boss_gold` | 120 |  | For the treasury |

### Going for torches and campfires

`rules.fires`

Every monster except the Butcher Mole rolls once, when it arrives. If it goes for fires, it heads for the nearest Torch Stand or Campfire and bites until nothing burns any more, and only then does what the others do. Torch Stands draw more of them than Campfires: the monsters that come on top of the chance below only look for torches. Walls stop it as usual. By day it only notices a fire close to it.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| First wave `fire_aggro_from_wave` | 2 |  |  |
| Chance in that wave `fire_aggro_per_wave` | 1% |  | And as much again for every wave after it |
| Highest chance `fire_aggro_max` | 10% |  |  |
| Torch Stands draw more `torch_aggro_mult` | 2 |  | The chance that a monster goes for Torch Stands, compared with Campfires |

### Burning walls

`rules.wall_fire`

The bite of a Crawling Horror sets walls, gates and towers of hay or wood on fire, and nobody can put that out. The Horror that lit it disappears and brings no experience, gold or drops. At stone, and at a piece that already burns, it stays and bites. The bitten piece burns down. While pieces burn, the fire jumps to their neighbours: along hay it runs over more than one whole side of the fortress, along wood it only reaches the next piece, and stone stops it. What caught fire this way is badly damaged, but the fire goes out before it falls, unless it was damaged already. Where hay meets wood, the fire ends at the first wooden piece. On a Keep of hay, hay and wood, or wood the fire is weaker and goes out. Stone does not burn.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Hay loses per second `hay_burn` | 20% |  | Of its full health |
| Wood loses per second `wood_burn` | 8% |  | Of its full health |
| Hay that the fire jumps to loses `hay_spread` | 80% |  | Of its full health, then the fire goes out |
| Wood that the fire jumps to loses `wood_spread` | 50% |  | Of its full health, then the fire goes out |
| Along hay, the fire gets `hay_reach` | 4 |  | Pieces further, in both directions. The fortress has 16 pieces, 5 on each side with the corner towers |
| Along wood, the fire gets `wood_reach` | 1 |  | Pieces further, in both directions |
| From hay, jumps after `hay_jump` | 1s |  | To the next pieces |
| From wood, jumps after `wood_jump` | 3s |  | To the next pieces |
| On the Keep `keep_burn` | 20% |  | Of what the same material loses elsewhere |
| On the Keep, goes out after `keep_seconds` | 5s |  | Since the last bite |

### Waves

`rules.waves`

Waves grow in numbers (see Spawning); each monster gets only a little tougher. Strength multiplies health and bite damage. Set the growth to 0 for monsters that never change.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Growth per wave `growth_per_wave` | 1% |  | Added bit by bit over each day and night |
| Strongest `max_strength` | 130% |  | Strength stops growing here. The numbers go on growing |
| Nights to win `waves_to_win` | 20 |  | The team wins at the dawn after this night |
| End goal `goal_waves` | 100 |  | Nights to win once the game is finished. Only the wave plan uses it; the game ends at the number above |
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
| Night group size `night_group` | 3.3 |  | Monsters at once, before the growth below |
| Group growth per wave `night_group_per_wave` | 2 |  | Added bit by bit over each day and night |
| Nearest spawn `min_distance` | 24 units |  | From the Fortress; the walls are at 12, the corners at 17 |
| Furthest spawn `max_distance` | 36 units |  | From the Fortress |

### Ambush

`rules.ambush`

A Butcher Mole tunnels after one player, rumbles under their feet, bursts out, slashes, dives and comes again. Nothing can hit it below ground. It digs into the fortress too, and every wall, gate or tower it digs under falls down. It does not dig under the Keep and its claws do not reach the roof. But it throws stones: at whoever runs away from it, aimed at where they will be, and at players on top of the Keep. Those stones hurt everyone up there and damage the Keep badly, so climb down. At most three come in one wave, and usually only one. Its strength grows with the waves, and every time the team kills one, the next one is stronger. One that leaves alive comes back just as strong: see the table at the [Butcher Mole](#butcher-mole). When badly hurt it becomes enraged: it turns redder, digs and strikes faster, and warns for a shorter time.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| First wave `ambush_from_wave` | 2 |  | Never comes before this wave |
| Stronger after each kill `growth_per_kill` | 2.5% |  | Health, damage and XP of the next one, on top of the kills before. The time between bites gets shorter by the same factor |
| Shortest time between bites `min_attack_cd` | 0.4s |  | However many were killed, and enraged too |
| Time between rolls `check_every` | 30s |  | How often the chance below is rolled |
| Chance per roll `ambush_chance` | 15% |  | That one comes |
| Quiet time `quiet_time` | 120s |  | At least this long between two of them |
| Two in one wave `two_moles` | 12% |  | Chance that a second one may come. Otherwise one is the most |
| Three in one wave `three_moles` | 3% |  | Chance that even a third one may come. More than three never do |
| Tunnelling speed `dig_speed` | 9 units |  | Per second. Players run at 6 |
| Warning `warning_time` | 0.6s |  | The ground rumbles before it bursts out. Step aside to dodge |
| Burst damage `burst_damage` | 40 |  | To every player too close when it bursts out, before armour |
| Burst radius `burst_radius` | 3 units |  | Around the hole |
| Time above ground `surface_time` | 5s |  | It dives sooner when nobody is in reach |
| Attacks `ambush_rounds` | 6 |  | Bursts out this many times, then leaves |
| Enraged below `rage_below` | 50% |  | Of its health. 0 switches it off |
| Enraged speed `rage_speed` | x1.3 |  | Digs, strikes and bursts out this much faster |
| Gives up after `wait_alone` | 15s |  | When there is nobody it can reach: everyone is dead |
| Reach of its stones `stone_range` | 20 units |  | Over walls too. It throws when its claws do not reach |
| Speed of a stone `stone_speed` | 16 units |  | Per second. Players run at 6 |
| Time between stones `stone_every` | 1.5s |  | Shorter when enraged |
| A stone hits within `stone_radius` | 1.6 units |  | Of where it lands |
| Stone: damage to players `stone_damage` | 25 |  | Before armour. Grows like its bite |
| Stone: damage to the Keep `stone_keep_damage` | 50 |  | When it aims at players on the roof. Grows like its bite |

### Rotten food

`rules.bait`

Rotten food on the ground holds monsters up: those on their way past stop and eat. Each piece of a stack is one meal, and a monster eats only once. They do not smell it through a standing wall or close to Suspicious Marble. Bosses eat faster and come back for more; a wave boss stops after fewer meals. The Butcher Mole comes out of the ground for it and can be hit while it eats. Rotten eggs and fish work too.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| A meal takes `bait_seconds` | 5s |  | With one or two monsters at it |
| Most eaters `bait_eaters` | 3 |  | Monsters that share one meal |
| With all places taken `bait_seconds_full` | 3s |  | More mouths, shorter meal |
| Smelled from `bait_range` | 5 units |  | One side of the fortress is 24 long |
| A meal takes a boss `boss_meal_seconds` | 3s |  | However many eat with it |
| Most meals of a boss `boss_meals` | 10 |  | One boss, one visit. After that it ignores rotten food |

### Loot

`rules.loot`

A killed Butcher Mole either gives every player a choice of cards, with better odds than a level-up, or drops a material. Either way it can also leave gold nuggets. What it and the other monsters drop, and how often, is under Rarity. Any monster, the mole included, can also drop a gift box. Walk up to it, and every player picks a card, as for a new level.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Mole: chance of cards `mole_cards` | 50% |  | Otherwise it drops a rare material |
| Mole: chance of gold nuggets `mole_nugget_chance` | 50% |  | Besides the cards or the material |
| Mole: most gold nuggets `mole_nuggets` | 6 |  | From 1 up to this many, each number equally likely |
| Chance of a gift box `gift_chance` | 0.1% |  | Per kill, besides everything else |

### Wave bosses

`rules.bosses`

One boss comes at nightfall of waves 10 and 20, besides the usual monsters. He heads for the Keep, and bites players who come close. He stays after dawn until he or the Keep has fallen, and is as wild by day as by night. If the Keep falls, he has what he came for and leaves, without a reward. His health does not grow with the waves, only with the number of players when he comes. He is not counted against the limit of monsters alive, nothing pushes him, and he is not afraid of Suspicious Marble. While somebody stands on top of the Keep, he goes for the treasure box like all the others. Killing him brings his experience and gold, and every player picks a card, with the odds of the Butcher Mole.

| Setting | Value | Change to | What it does |
|---|---|---|---|
| Health for each further player `boss_health_more` | 85% |  | Of his health, which is meant for one player. Counted when he comes |
| Other monsters while he lives `boss_others` | 50% |  | Of the usual number |
| Slows and stuns count `boss_control` | 50% |  | How much of a slow or a stun works on a boss. Nothing pushes him |
| Most rotten meals `wave_boss_meals` | 3 |  | Then he ignores rotten food. The Butcher Mole keeps its own number |
