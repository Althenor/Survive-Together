# 08 — Megabonk-Style Funny Powerups & DST Multiplayer Co-op Systems

> **Locked Target:** *Don't Starve Together* (`322330`). Every powerup below is designed for **stackable, unhinged Megabonk-style chaos** AND **2–6 player co-op synergy** inside the *Thronefall* Bastion arena.

---

## Part 1: DST Multiplayer Co-op Horde Mechanics

Rather than 4 players playing separate solo games on one map, *Survive Together* rewards active teamwork:

1. **Natural Co-op Roles:**
   - **Ring-2 Runner / Miner** (Walter, Wheeler, Wortox, Woodie): Ventures outside to mine Nitra/Gold, charge Shrines, and drag elites away from walls.
   - **Gate Anchor / Bruiser** (Wolfgang, Wigfrid, Wurt, Wilba): Holds threatened *Thronefall* Gate chokes with Swords, Knockback, and Barracks squads.
   - **Bastion Quartermaster** (Winona, Wilson, Warly): Optimizes *Thronefall* Economy Pads, upgrades Towers on previewed lanes, and drops Field Buffs/Turrets.
2. **Co-op Revive Beacons (Zero Griefing):**
   - Downed players drop a glowing **Revive Beacon** (`15s` timer before ghost penalty, or infinite timer at reduced movement crawl).
   - Standing inside an ally's beacon for `2.5s` revives them with a **3-second Invulnerability Shockwave** knocking back nearby hordes.
3. **Instanced / Fair Loot Drops:**
   - **XP Gems:** Pooled globally (`team_xp`).
   - **Gold & Nitra:** Shared **Bastion Treasury** for Towers/Economy/Supply Pods, while each player gets personal **Reforge Tokens** from Shrines/Bosses so nobody can "ninja" a teammate's Microwave duplicate.
   - **Supply Pods & Boss Chests:** Every player gets their own **3-card Artifact Draft roll** simultaneously!
4. **Tactical Ping Wheel (`Middle-Click` or `[V]`):**
   - 4 instant world-space pings visible through fog/hordes: **`DEFEND GATE`**, **`MINING / NITRA`**, **`CHARGE SHRINE`**, **`BOSS ON ME!`**.

---

## Part 2: Modular Powerup Rollout Batches (DST-Themed Humor Pool)

> **Rollout Strategy:** Rather than shipping 68 items on Day 1, powerups are organized into **4 modular content batches** inspired by *Megabonk*'s humor and tailored to *Don't Starve*'s gothic-slapstick tone:
> - **Batch 1 — Launch Core (12 Items, Implemented in `scripts/defs/powerups.lua`):** *Beefalo Boot of Yeeting*, *Comically Large Magnifying Glass*, *Loaded Maxwell Dice*, *Volt Goat Static Socks*, *Spontaneous Combustion Muffin*, *Angry Bee in a Mason Jar*, *Screaming Mandrake in a Pocket*, *Weaponized Wet Goop*, *Unionized Catapult Wrench*, *Illegal Gate Spikes*, *Coward's Running Shoes*, *Matching Best-Friend Bracelets*.
> - **Batch 2 — Physics Slapstick & Co-op Synergies (~18 Items):** Bowling-pin knockback chains, banana peels, Co-op Friendship Laser, Hot-Potato Aggro Hat, Confetti Revive Trombone, Carry-Me Harness.
> - **Batch 3 — Greed, Bastion & Cursed Boss Items (~20 Items):** Tax Evader Ledger, Overpriced Insurance Policy, Portable Mini-Catapult Hat, Everything Is Bees, Glass Cannon Monocle, Tiny Hitbox / Giant Ego.
> - **Batch 4 — Endgame Overcrit & Elemental Mayhem (~18 Items):** Crown of Infinite Overcrits, Portable Weather Pain, Jar of Miniature Charlie Slaps, Shared Meat Effigy Totem.

### Full Inspiration Catalog (68 Stackable Items)

> **Notation:** `[C]` Common · `[U]` Uncommon · `[R]` Rare · `[L]` Legendary · `[CURSED]` Boss/Altar Risk-Reward  
> All `% * proc` items scale with the hitting weapon's `proc_coeff` and obey `MAX_PROC_DEPTH = 2` (see [04-math-xp-and-combat-formulas.md](../Design/04-math-xp-and-combat-formulas.md)).

---

### Category 1: Physics, Ragdoll & Yeet Chaos (10 Items)

1. **`[C]` Beefalo Boot of Yeeting** — *"Steel-toed, manure-scented, physics-approved."*
   - `+25%` Knockback impulse per stack. Enemies launched into walls/gates take `40` bonus collision damage.
2. **`[C]` Overcooked Meatball** — *"Harder than Thulecite. Do not bite."*
   - Every 12th weapon hit launches a bouncy meatball that ricochets off 3 enemies (`60` dmg + heavy stun).
3. **`[U]` Bowling-Pin Hound Tooth** — *"Strike!"*
   - Enemies knocked back hard enough become projectiles themselves, dealing `50%` of their Max HP (capped at `250 * stacks`) to any mob they collide with!
4. **`[U]` Slippery Batilisk Banana** — *"Dropped straight from the caves for maximum slapstick."*
   - Periodically drops banana peels behind you (`3s` CD); enemies stepping on them trip, spin, and slide backward `8` units.
5. **`[R]` Spring-Loaded Pig Butt** — *"Boing."*
   - Getting hit triggers a massive `360°` bounce-blast launching all surrounding enemies away (`8s` CD, `-1.5s` per stack).
6. **`[R]` Giant Invisible Flyswatter** — *"No one saw it. Everyone felt it."*
   - `10% * proc` chance to slap an enemy straight sideways at `22` units/s with a loud cartoon *SMACK* sound.
7. **`[L]` Gravity-Broken Moon Rock** — *"Newton called. He's furious."*
   - Every `8s`, briefly pulls a cluster of 20 enemies together into a tiny ball, then violently flings them outward in all directions.
8. **`[U]` Heavy Anvil Hat** — *"Ruins your posture, ruins their skulls."*
   - `-5%` Move Speed, `+35%` Knockback Resistance, and standing still for `1s` drops an anvil on the nearest Elite (`220` dmg + stun).
9. **`[C]` Elastic Tentacle Whip** — *"Still twitching."*
   - Melee swings (`Sword`) gain `+15%` reach and pull distant stragglers slightly into your cleave sweetspot.
10. **`[R]` Ragdoll Pinball Bumper** — *"Your Gate is now a bouncy castle."*
    - Enemies hitting *Thronefall* Walls/Gates bounce backward `6` units and take `75` bonus impact damage (`2s` internal CD per mob).

---

### Category 2: Crit, Overcrit & Gambling Madness (10 Items)

11. **`[C]` Comically Large Magnifying Glass** — *"Look closely at their misery."*
    - `+10%` Crit Chance, `+15%` Crit Damage per stack.
12. **`[C]` Wilson's Questionable Hair Gel** — *"Flammable, shiny, and statistically improbable."*
    - `+8%` Crit Chance and `+10%` Projectile Speed (`+15%` fire damage taken if set on fire, which also makes your hair glow).
13. **`[U]` Loaded Maxwell Dice** — *"Definitely fair. Don't check the corners."*
    - `+15%` Crit Chance; every **Overcrit (Tier 2+)** has a `15%` chance to pop a Gold Coin straight out of the enemy.
14. **`[R]` Suspiciously Shiny Penny** — *"Heads you crit. Tails you also crit, just weirder."*
    - Every attack has a `50%` chance to deal `1.4x` damage and a `50%` chance to deal `0.85x` damage (scales Crit Damage by `+35%` per stack).
15. **`[R]` Casino Crock-Pot** — *"Insert scrap, receive dubious nutrition or violence."*
    - Every 100 kills spins a mini slot reel over your head: grants 15s of either `+50%` Crit, `+50%` Attack Speed, or drops 5 Gold Coins!
16. **`[L]` Crown of Infinite Overcrits** — *"Yellow numbers are for cowards. We only read purple."*
    - Converts `+50%` of your **Dodge%** and `+25%` of your **Move Speed%** directly into bonus **Crit Chance** (pushing builds past `200–300%` Overcrit!).
17. **`[U]` One-Eyed Deerclops Monocle** — *"Depth perception is overrated."*
    - `-10%` Weapon Accuracy (slight spread), `+45%` Crit Damage on all Bow & Gun projectiles.
18. **`[C]` Lucky Rabbit's Extra Foot** — *"Where did you even get four of these?"*
    - `+12%` Luck (higher Rare/Legendary Draft & Chest odds) and `+5%` Crit Chance per stack.
19. **`[R]` Dramatic Opera Spotlight** — *"Wigfrid insists on proper lighting."*
    - Every `12s`, a spotlight shines on a random spot near you; standing inside it guarantees **Tier +1 Overcrit** on all attacks!
20. **`[L]` The Overcrit Chain-Letter** — *"Forward this to 5 enemies or suffer bad luck."*
    - Scoring a Tier 2+ Overcrit automatically fires a homing **Golden Crit-Bolt** to another enemy (`100%` base crit chance).

---

### Category 3: Elemental, Proc-Chain & Status Mayhem (12 Items)

21. **`[C]` Angry Bee in a Mason Jar** — *"Shake before throwing."*
    - `12% * proc` chance on hit to unleash an angry Killer Bee that stings 4 enemies with Poison before popping.
22. **`[U]` Screaming Mandrake in a Pocket** — *"MEEP! MEEP! MEEP!"*
    - Taking damage—or every `20s`—causes your pocket Mandrake to shriek, briefly putting non-boss enemies in `8` units to sleep for `1.5s`!
23. **`[R]` Weaponized Wet Goop** — *"Warly cried when you put this in the cannon."*
    - Adds a `15% * proc` splash of Wet Goop (`-30%` enemy speed & `-20%` enemy armor for `4s`).
24. **`[C]` Volt Goat Static Socks** — *"Carpet-shuffling simulator 2027."*
    - Moving builds Static Charge; at 100%, your next hit triggers a **Chain Lightning** arc across `4` (`+2` per stack) enemies.
25. **`[U]` Spontaneous Combustion Muffin** — *"Fresh out of Willow's oven."*
    - Enemies that die while Burning violently detonate into `3` mini-fireballs (`45` dmg each).
26. **`[R]` Glommer's Questionable Goop** — *"Sticky, pink, smells like victory and bad decisions."*
    - Leaves slow-puddles under Elites (`-40%` speed); heals nearby allies `1 HP/s` while standing on goop (gross, yet effective!).
27. **`[C]` Pocket Snowball Launcher** — *"Winter's Feast came aggressively early."*
    - `14% * proc` chance to fire a chilling snowball (`35` dmg + `25%` chill slow).
28. **`[L]` Portable Weather Pain** — *"Moose/Goose approved."*
    - `5% * proc` chance on hit to spawn a roaming mini-tornado for `4s` that shreds mobs and pulls them off Gate walls.
29. **`[U]` Rotten Egg Grenade** — *"Even Clockwork Rooks gag at this."*
    - Every `6s`, lobs a stink-bomb at the densest pack: applies `Poison` + forces `HUNTER` mobs to flee outward for `1.5s`.
30. **`[R]` Overcharged Lightning Rod Hat** — *"Safety warning: literally says 'Do Not Wear'."*
    - Periodically calls random lightning down on *you* (`0` self-damage!) every `4s`, vaporizing everything within `6` units and recharging your Active Skill by `1s`.
31. **`[U]` Spicy Chili Flake Powder** — *"Your Swords now sneeze fire."*
    - All **Sword** and **Gun** hits gain `+20%` bonus Fire Damage and ignite enemies on Crits.
32. **`[L]` Jar of Miniature Charlie Slaps** — *"Who turned out the lights? Oh, she did."*
    - During Night Sieges (or in shadows), invisible shadow hands slap random Elites every `1.5s` for `350` Shadow Damage + stun.

---

### Category 4: Greed, Economy & Thronefall Bastion Shenanigans (10 Items)

33. **`[C]` Maxwell's Tax Evader Ledger** — *"The Constant IRS cannot catch what moves at +20% speed."*
    - `+15%` Gold gained from all Dawn Economy buildings & kills; `+1%` Move Speed per `10` unspent Gold (caps at `+30%`).
34. **`[U]` Golden Piggy Bank** — *"Smash in case of Bearger."*
    - Stores `20%` bonus interest on Dawn Gold payouts; if the Bastion Core drops below `35% HP`, shatters to instantly heal the Core `+25%` HP (1x per Cycle, auto-renews at Dawn).
35. **`[C]` Unionized Catapult Wrench** — *"Turrets demand lunch breaks, but shoot 20% faster."*
    - All *Thronefall* Guard Towers fire `+15%` faster per stack and gain `+10%` splash/pierce.
36. **`[R]` Illegal Gate Spikes** — *"Not up to Pig Village building code."*
    - *Thronefall* Walls and Gates deal `300%` increased Thorns damage and have a `15%` chance to reflect enemy `ARTILLERY` projectiles!
37. **`[U]` Emergency Duct Tape** — *"Winona fixed a Clockwork Rook with this once."*
    - Standing near a damaged Wall, Gate, or Tower automatically repairs it for `40 HP/s` (`+25` per stack) even during Night Siege!
38. **`[R]` Bribing the Pig King** — *"Throw Gold at problems until they explode."*
    - Spending Gold on *Thronefall* Build Pads triggers a massive golden shockwave around the pad (`300` dmg) and grants `+10%` Attack Speed for `15s`.
39. **`[L]` Portable Mini-Catapult Hat** — *"Yes, it shoots rocks off your head."*
    - Mounts a tiny Winona Catapult onto your survivor's head that auto-lobs mini-boulders every `2.5s` (scales with `Tome of Masonry`!).
40. **`[U]` Greedy Goblin Magnet** — *"If it shines, it's yours."*
    - `+40%` Pickup Magnet Radius; collecting Gold or Nitra gives a brief `+15%` Move Speed burst for `3s`.
41. **`[R]` Overpriced Insurance Policy** — *"At least the farm paid out."*
    - Whenever an Economy Building is destroyed during Night Siege, it **still pays 50% of its Dawn Gold** AND drops a free Weapon Upgrade Chest!
42. **`[C]` Bulk Nitra Discount Card** — *"Buy 4 Supply Pods, get mild hearing loss free."*
    - Reduces Supply Pod Nitra cost by `5` (`40 → 35`, floor `20`) and drops `+2` extra Gold inside every pod.

---

### Category 5: Movement, Kiting & "Please Don't Hit Me" Utility (8 Items)

43. **`[C]` Turbo Beefalo Chili** — *"Do not stand directly behind."*
    - `+12%` Move Speed; moving leaves tiny burning hoofprint puffs behind you that chip chasing hounds.
44. **`[C]` Coward's Running Shoes** — *"Strategic advancement in the opposite direction."*
    - Gain `+25%` Move Speed and `+15%` Dodge for `3s` whenever an enemy comes within `2.5` units (`6s` CD).
45. **`[U]` Portable Chester Vacuum** — *"Good boy! Eat the rocks too!"*
    - Chester hops behind you, sucking up distant XP Gems & Gold within `10` units and occasionally spitting out a heal berry.
46. **`[R]` Panic-Induced Backflip** — *"Totally intentional."*
    - Dodging an attack (via Dodge% or i-frames) automatically fires all your equipped **Gun/Bow** weapons in a `360°` panic nova!
47. **`[U]` Moon-Glass Roller Skates** — *"Zero friction. Maximum regret."*
    - `+22%` Move Speed, slight icy drift momentum, and colliding with tiny Spider fodder deals `50` trample damage.
48. **`[C]` Oversized Umbrella Shield** — *"Blocks rain, boulders, and awkward small talk."*
    - Blocks `1` ranged `ARTILLERY` projectile every `8s` (`-1.5s` per stack) and reflects it back!
49. **`[R]` Caffeine-Infused Coffee Bean** — *"Shipwrecked smuggling special."*
    - `+18%` Move Speed and `+15%` Attack Speed while at full HP.
50. **`[L]` Ghostly Phase Cloak** — *"Walls? Never heard of 'em."*
    - Allows walking straight through *Thronefall* Walls & rock clusters seamlessly, and grants `+20%` Dodge Chance.

---

### Category 6: Cursed & Risk-Reward Boss / Altar Items (8 Items)

51. **`[CURSED]` Everything Is Bees** — *"NOT THE BEES!"*
    - **Gain:** `+45%` Attack Speed & `+30%` Crit Chance.  
    - **Curse:** Every enemy killed spawns 1 confused neutral Bee that chases *anyone* (players OR enemies) for `2s` before vanishing.
52. **`[CURSED]` Glass Cannon Monocle** — *"Look, don't touch."*
    - **Gain:** `+85%` All Damage and `+25%` Overcrit Damage.  
    - **Curse:** `-40%` Max HP (cannot be mitigated above `60%` base cap).
53. **`[CURSED]` Tiny Hitbox, Giant Ego** — *"Literally hard to hit."*
    - **Gain:** Shrinks player model by `35%`, `+25%` Dodge, `+20%` Move Speed.  
    - **Curse:** Weapon melee/aura sizes `-20%` (Ranged/Guns unaffected!).
54. **`[CURSED]` Overcaffeinated Heartbeat** — *"My heart goes brrrrr."*
    - **Gain:** `+60%` Weapon Fire Rate & Cooldown Reduction.  
    - **Curse:** Lose `1 HP/sec` whenever you stand completely still for more than `1.5s`.
55. **`[CURSED]` Blood-Pact Piggy Bank** — *"Debt is literally fatal."*
    - **Gain:** Instant `+25 Gold` + `+40%` Damage.  
    - **Curse:** Taking HP damage spills `2 Gold` onto the ground (enemies steal it if not picked up!).
56. **`[CURSED]` Giant Heavy Clown Hammer** — *"Bonk."*
    - **Gain:** `+150%` Knockback & `+50%` Sword/Blunt Damage.  
    - **Curse:** `-20%` Attack Speed and loud squeaky-toy sound on every hit.
57. **`[CURSED]` Boss-Magnet Bell** — *"Please come ruin our evening."*
    - **Gain:** `+50%` XP Gain & `+50%` Gold Drops.  
    - **Curse:** Every Night spawns `+1` extra Elite Squad (`+35%` harder, drops extra Chests!).
58. **`[CURSED]` Shadow Tax Audit** — *"Pay up or fight."*
    - **Gain:** Doubles the effect of your strongest held Artifact.  
    - **Curse:** Random Shrine/Microwave costs increase by `+50%` Gold.

---

### Category 7: DST Multiplayer Co-op Synergy Items (10 Items)

59. **`[U]` Co-op Friendship Laser** — *"Power of teamwork (and dangerously high voltage)."*
    - Whenever two players carrying this stand within `14` units of each other, a scorching arcane beam arcs continuously between them, slicing hordes in half!
60. **`[C]` Hot-Potato Aggro Hat** — *"Tag, you're the tank!"*
    - Wearer gains `+30%` Armor & `+25%` Thorns and pulls `2x` enemy aggro; walking through an ally transfers the hat (and refreshes a `100 HP` shield)!
61. **`[R]` Confetti Revive Trombone** — *"DOOT DOOT! Get back up!"*
    - Reviving a downed teammate blasts a `15`-unit confetti explosion (`500` dmg + huge knockback) and gives both players `+50%` Attack Speed for `8s`.
62. **`[U]` Group Hug Healing Aura** — *"Awkward in combat, statistically optimal."*
    - Standing within `6` units of at least one teammate regenerates `+3 HP/s` and boosts *Thronefall* Tower damage nearby by `+20%`.
63. **`[R]` Synchronized Overcrit Pact** — *"Shared braincell activated."*
    - Whenever ANY teammate scores a Tier 2+ Overcrit, your next attack is guaranteed to **Overcrit +1 Tier** (`2s` internal CD).
64. **`[U]` The Loot Goblin's Tax** — *"I mined it, you benefit, we're even."*
    - Whenever an ally opens a Supply Pod or Chest anywhere on the map, you gain `+2 Gold` and `+15%` Move Speed for `6s`.
65. **`[R]` Carry-Me Piggyback Harness** — *"Wolfgang is legally classified as public transit."*
    - Allows standing near a moving faster/tankier ally to tether/draft in their slipstream (`+25%` Move Speed + shared Magnet radius).
66. **`[U]` Friendly-Fire Pep-Talk** — *"Stop missing!"*
    - Your Guns & Bows passing near a teammate speed up `+30%` and gain `+1` extra Pierce!
67. **`[L]` Shared Meat Effigy Totem** — *"Wait, whose soul is in this?"*
    - Once per Cycle, if the entire team would wipe—or the Bastion Core hits `1 HP`—triggers a team-wide resurrection + `5s` Fortress Shield (`1x` per team per run).
68. **`[C]` Matching Best-Friend Bracelets** — *"Wigfrid & Wes are unstoppable now."*
    - Grants `+10%` All Damage and `+5%` Crit Chance for every *other* player on the server who also holds a Best-Friend Bracelet.

---

## Part 3: How Powerup Drops & Synergies Flow in DST Co-op

- **Level-Up Drafts:** Weapons, Tomes, and Overclocks (`Lv 6/12/18`).
- **Supply Pods (`35–40 Nitra`), Charge Shrines & Boss Chests:** Roll **1 of 3 Random Powerups** from Categories 1–5 & 7 above.
- **Boss Altars (`Ring 2`):** Guaranteed **`[CURSED]`** or **`[L]`** Powerup choice!
- **Crock-Forge ("Microwave" Stations):** Spend Gold to **duplicate** an existing hilarious powerup (e.g., stacking `4x` *Beefalo Boot of Yeeting* + `2x` *Bowling-Pin Hound Tooth* turns every Hound wave into cross-map ragdoll bowling!).
