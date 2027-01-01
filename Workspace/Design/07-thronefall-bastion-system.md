# 07 — Thronefall-Inspired Bastion & Tower Defense Architecture

> **Written before the playtests.** Where this differs from the [conflict tracker](../conflict-tracker.md) or the numbers in the [balance review](../Testing/v0.1.0/P0/review/README.md), those count.

This document replaces generic free-placement defense with a cohesive, **Thronefall-inspired** tactical defense layer built around **predefined build pads**, **compounding economy buildings**, **wave-direction previews**, **auto-rebuilding structures**, and **hero-rallied squads**—seamlessly integrated with the *Vampire Survivors / DRG: Survivor / Megabonk* active combat loop.

---

## 1. Core Thronefall Pillars Adapted for Don't Starve

| Thronefall Mechanic | Adaptation in *Survive Together* | Why It Works in DST |
| :--- | :--- | :--- |
| **Predefined Build Pads** | Fixed stone sockets placed during worldgen in Ring 0 (Keep) and Ring 1 (Outposts) | Eliminates clunky pixel-placement & misclicks in DST's 2.5D camera; works smoothly with keyboard/mouse/controller. |
| **Stand-on-Pad / Hold-to-Build** | Walk onto a pad and hold `[E]` (or auto-channel 0.6s) to stream Gold Coins into it | Fast, tactile, zero menu clutter during Day/Dusk skirmishes. |
| **Economy vs. Defense Dilemma** | Economy pads (Pig Houses, Farms, Gold Mines) pay Gold at **Dawn** *only if they survive the Night* | Forces strategic trade-offs: greedily expand economy on safe flanks or reinforce threatened gates? |
| **Free Dawn Rebuild** | Destroyed walls, towers, and economy buildings **automatically rebuild at Dawn for free** (if Core survives) | Eliminates tedious post-wave repair chores; losing a Farm hurts that night's income, not the whole run. |
| **Wave Preview Paths** | Glowing **Spawn Banners & Ground Arrows** reveal next Night's attack lanes & unit types during Day/Dusk | Enables smart reactive building: fortify the North Gate, safely invest in South Economy, rally troops. |
| **Castle Center Perks** | Upgrading the central **Fortress Core** grants global passive perks (*Builder's Guild*, *Tower Discounts*, etc.) | Mirrors Thronefall's strategic Castle Hall milestones. |
| **Troop Rallying** | Barracks pads spawn allied **Pig Knights / Merm Lancers / Clockwork Scouts** you can call/station at gates | Bridges hero kiting outside with gate-holding inside. |
| **Call Wave Early (War Gong)** | Ringing the Fortress Gong skips remaining Day/Dusk prep timer for **Bonus Gold** | Rewards confident players and speeds up solo/co-op pacing. |

---

## 2. Map Socket Layout (`citadel_keep.lua`)

Instead of an empty circle, the arena features **32–40 curated Build Pads** arranged into natural tactical choke points across 4 cardinal approaches (**North, East, South, West**):

```text
                    [N Spawn Banner + Preview Arrows]
                                   │
                       (Outer Mining & Shrine Ring 2)
                                   │
               [Outpost Pad: Tower]  [Outpost Pad: Farm/Mine]
                                   │
        ═══════════[Wall Pad]══[N GATE PAD]══[Wall Pad]═══════════
        ║         [Tower Pad]               [Tower Pad]          ║
        ║   [Econ: House]                       [Barracks Pad]   ║
   [W GATE]                 [FORTRESS KEEP  ]                 [E GATE]
        ║   [Barracks Pad]                      [Econ: House]    ║
        ║         [Tower Pad]               [Tower Pad]          ║
        ═══════════[Wall Pad]══[S GATE PAD]══[Wall Pad]═══════════
                                   │
               [Outpost Pad: Mine]   [Outpost Pad: Tower]
```

### Socket Categories (`pad_type`)
1. **`CITADEL` (1 Central Pad):** Always built at Lv 1; upgradable to Lv 2 and Lv 3.
2. **`GATE` (4 Cardinal Pads) & `WALL` (8 Flanking Pads):** Funnel enemies into defended lanes. Gates **auto-swing open for Survivors & Allies**, blocking only enemies!
3. **`TOWER` (8 Inner Keep Pads + 4 Outer Outpost Pads):** Guard towers with branching Tier 2/3 specializations.
4. **`BARRACKS` (4 Inner Quadrant Pads):** Spawn controllable defender squads.
5. **`ECONOMY` (6 Inner Safe Pads + 4 High-Yield Outer Pads):** Houses, Berry Farms, and Gold Quarries. Outer pads yield `+50%` more Gold per Dawn but sit outside the main walls!

---

## 3. Complete Structure Catalog, Costs & Upgrades

*(Using Thronefall-style compact Gold/Coin integer numbers so players can do instant mental math during a run.)*

### 3.1 Economy Buildings (Pay Gold at Dawn if Undestroyed)
| Building | Pad Type | Cost (Lv1 / Lv2 / Lv3) | Gold Yield per Dawn | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **Pig Cottage (House)** | `ECONOMY` (Inner) | `3 / 5 / 8` Gold | `+2 / +4 / +7` Gold | Fast ROI, low HP, safe inside Keep walls unless walls fall. |
| **Windmill & Berry Farm** | `ECONOMY` (Outer) | `5 / 8 / 12` Gold | `+4 / +7 / +12` Gold | High yield + spawns minor healing berries, exposed in Ring 1. |
| **Thulecite Shaft (Mine)** | `ECONOMY` (Outer) | `6 / 10 / 15` Gold | `+4 / +8 / +13` Gold + `+15 Nitra` | Feeds both Gold treasury and *DRG: Survivor* Supply Pod Nitra! |

### 3.2 Guard Towers (`TOWER` Pads — Branching Tier 2 Paths)
Every Tower Pad builds a **Lv 1 Watchtower (`4 Gold`)** first, then branches at **Lv 2 (`7 Gold`)** and **Lv 3 (`11 Gold`)** into one of 4 combat schools:

| Branch (Lv 2/3) | School | Attack Pattern & Tactical Role | Lv 3 Pinnacle Upgrade |
| :--- | :--- | :--- | :--- |
| **A. Ballista Spire** | **Bow** | Long-range (`18` range), slow heavy bolts (`3x` damage vs `SIEGER` / Bosses, pierces 3). | **Twin-Rail Arbalest:** Fires 2 armor-shattering bolts; marks Bosses (`+20%` Crit taken). |
| **B. Bombard Cannon** | **Gun** | Medium range (`13`), lobbed explosive shell with AoE splash + heavy knockback. | **Hellfire Mortar:** Leaves burning pitch pool + `1.5x` blast radius. |
| **C. Arcane Moon Pylon** | **Magic** | Medium range (`12`), chains moon-lightning to `4` targets + applies `30%` Frost Slow. | **Solar-Lunar Obelisk:** Pulses continuous AoE slow aura + high Overcrit chance. |
| **D. Blade-Whirl Bastion** | **Sword** | Short range (`6`), rapid 360° spinning sawblades + high HP tank lure for choke points. | **Aegis Saw-Keep:** Reflects `40%` melee damage + periodic knockback shockwave. |

### 3.3 Gates & Walls (`GATE` / `WALL` Pads)
| Tier | Cost | HP | Special Effect |
| :--- | :--- | :--- | :--- |
| **Lv 1 Wooden Palisade / Gate** | `3` Gold | `450` | Blocks/funnels enemies; gates open automatically for Survivors. |
| **Lv 2 Reinforced Stone Wall** | `6` Gold | `1,100` | Reduces ranged `ARTILLERY` splash; minor thorns damage (`15`). |
| **Lv 3 Thulecite Spike Bastion** | `10` Gold | `2,400` | Heavy thorns (`45`), slows attackers, emits stun pulse on break. |

### 3.4 Barracks (`BARRACKS` Pads — Rallyable Squads)
Cost: `5` Gold (Lv 1) → `9` Gold (Lv 2).
Players can press **`[G]` (Command/Rally)** while standing near a Barracks or Gate to pin that squad's **Rally Flag** (either guarding a Gate choke point or following the Survivor as an escort):
- **Pig Halberdiers (Sword):** Tanky frontline blockers who intercept `HUNTER` & `SIEGER` units in gates.
- **Merm Blow-Archers (Bow):** Ranged volley squad ideal for standing safely behind Lv 2/3 Stone Walls.
- **Clockwork Musketeers (Gun):** High single-target burst squad for sniping `ARTILLERY` Bishops & Elites.
- **Shadow Acolytes (Magic):** Cast slowing hexes & splash bolts around the Fortress.

---

## 4. Fortress Core Upgrades (Thronefall Castle Hall Perks)

Upgrading the central **Fortress Keep** unlocks a **3-card Fortress Perk choice** at each tier:

- **Fortress Lv 2 (`10` Gold — Unlocks Cycle 2+):**
  - *Builder's Guild:* Automatically upgrades **1 random Economy building** for free at every Dawn.
  - *Commander's Aura:* Survivors inside Ring 0 gain `+25% Attack Speed`, `+20% Move Speed`, and passive HP regen.
  - *Castle Masonry:* All Towers & Walls gain `+40% Max HP` and `+20%` Range.
- **Fortress Lv 3 (`18` Gold — Unlocks Cycle 3+):**
  - *Royal Treasury:* All Economy buildings yield `+35%` extra Dawn Gold.
  - *Overclocked Arsenal:* Every Guard Tower fires `30%` faster and inherits `25%` of nearby Survivors' **Overcrit Chance**.
  - *Glass-Cannon Decree:* Fortress & Tower damage `+60%`, Wall HP `-25%` (high-skill speedclear perk).

---

## 5. Wave Preview & Day/Dusk/Night Loop Integration

How **Thronefall** pacing merges smoothly with **Survivor** action:

1. **Dawn (`0:00` of each Cycle):**
   - Destroyed towers, walls, and economy buildings **snap back to full HP for free**.
   - Surviving Economy buildings pop floating `+Gold` coin showers into the team treasury.
   - `wave_director` rolls the **next Night Siege's lanes & composition** and spawns **Glowing Ground Path Arrows + Floating Threat Banners** on the threatened edge(s) (e.g., `NORTH: 18 Rooks + Shadow Deerclops | EAST: 30 Spitters`).
2. **Day & Dusk (`3:30` Prep & Skirmish Window):**
   - Light/medium `HUNTER` waves still spawn continuously so the **Vampire Survivors** XP/auto-attack loop *never stops*!
   - Players roam out to **Ring 1–2** to mine Gold/Nitra, charge Shrines, and collect XP—while glancing at the **Wave Preview Arrows** to decide where to spend Gold on the way back through the Keep.
   - **War Gong (`[B]` at Fortress):** If all players (or solo player) feel ready early, ringing the gong immediately starts Night Siege and grants **`+3 to +6` Bonus Gold**!
3. **Night Siege (`1:30` Climax):**
   - **Build Lockout:** New construction is locked once Night begins (just like Thronefall—forcing preparation before sunset!).
   - Heavy `SIEGER` waves + Bosses surge down the previewed arrows. Players kite outside the gates to thin packs and intercept Bosses, or fall back behind Walls/Towers and rally Barracks squads to hold the line.

---

## 6. Technical Component Specification (`bastion_pad.lua`)

### Key Data & Netcode Design
- **Prefab `bastion_pad`:**
  - Stores `pad_id`, `pad_type`, `lane_dir` (`"N"`, `"E"`, `"S"`, `"W"`, `"NE"`, etc.), `current_building`, `tier` (`0..3`), `branch_id`, and `is_destroyed` (`bool`).
  - **Netvars:** `net_tinybyte` for `tier`, `net_string` (or enum byte) for `branch_id`, `net_bool` for `is_destroyed` and `preview_threat_active`.
- **Stand-on-Pad Channeling:**
  - Uses a `playerprox` radius (`2.2` units). When a player stands on an active pad and presses `[E]` (or auto-builds if enabled in mod config), client opens a crisp radial/3-button **Thronefall Mini-Ring** directly above the pad (e.g., `[1] Ballista (7g)`, `[2] Bombard (7g)`, `[3] Moon Pylon (7g)`), or single-tap upgrades Lv 0→1!
  - Server validates `treasury_gold >= cost`, `not TheWorld.state.isnight`, and deducts Gold atomically via RPC `RequestBuildOnPad(pad_id, branch_id)`.
- **Free Dawn Rebuild Hook:**
  ```lua
  inst:ListenForEvent("phasechanged", function(world, phase)
      if phase == "day" then
          for _, pad in ipairs(all_pads) do
              if pad.is_destroyed then
                  pad:RestoreStructureFree() -- No gold yielded if it was economy!
              elseif pad.IsEconomyBuilding and pad.tier > 0 then
                  pad:PayDawnYield()
              end
          end
      end
  end, TheWorld)
  ```
- **Path Funneling (`horde_unit.lua`):**
  - `SIEGER` units target the nearest intact `GATE` or `WALL` blocking their lane before switching to the central `CITADEL` core—making Gates and flanking Towers genuinely meaningful choke points without needing expensive per-frame A* pathfinding!
