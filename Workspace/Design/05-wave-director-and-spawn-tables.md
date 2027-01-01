# 05 — Wave Director, Spawn Tables & Castle Siege Pacing

> **Written before the playtests.** Where this differs from the [conflict tracker](../conflict-tracker.md) or the numbers in the [balance review](../Testing/v0.1.0/P0/review/README.md), those count.

This document defines the complete **20-Minute Run Structure (Waves 1–12 + Endless Mode)**, enemy archetype behaviors, boss siege mechanics, and map objective cadence for `wave_director.lua`.

---

## 1. Enemy Archetype Taxonomy (`horde_unit.lua`)

All non-boss enemies use lightweight bucketed steering (`horde_unit`) with one of **4 target priorities**:

| Tag | Target Priority | Movement & Combat Role | DST Visual Base |
| :--- | :--- | :--- | :--- |
| **`HUNTER`** | Nearest Player | Swarms players directly; forces constant kiting outside and inside gates. | Spiders, Hounds, Shadow Crawlers |
| **`SIEGER`** | **Bastion Core / Gates** | Ignores players unless blocked; deals `2.0x` structural damage to Walls/Core. Forces players back to defend! | Clockwork Rooks, Pigs/Bunnymen Raiders, Shattered Husks |
| **`ARTILLERY`** | Players / Turrets (Range 10–14) | Stops at mid-range to lob slow telegraphed projectiles (can be dodged or blocked by walls). | Spitter Spiders, Bishop Bolts, Mosslings |
| **`DISRUPTOR`** | Shrine / Player Flanks | Fast flankers or burrowers that contest Charge Shrines and split player attention. | Splumonkeys, Batilisks, Depth Worms |

---

## 2. Scaling Formulas (Time, Hazard, Co-op)

### 2.1 Match Time & Wave Multiplier
At elapsed match time $t$ (in minutes) and Hazard Level $H \in \{1, 2, 3, 4\}$ with $N$ players:

$$\text{HP}_{\text{mult}}(t, H, N) = \left(1 + 0.16 \cdot t + 0.012 \cdot t^2\right) \cdot \left(1 + 0.35 \cdot (H - 1)\right) \cdot \left(1 + 0.55 \cdot (N - 1)\right)$$

$$\text{SpawnRate}_{\text{mult}}(H, N) = \left(1 + 0.20 \cdot (H - 1)\right) \cdot \left(1 + 0.35 \cdot (N - 1)\right)$$

$$\text{ActiveCap}(H, N) = \min\!\left(\text{ConfigHordeCap},\; 80 + 25 \cdot H + 30 \cdot (N - 1) + 6 \cdot t\right)$$

### 2.2 Director Credit Budget
Every second, `wave_director` gains credits $B(t)$ and spends them on valid enemy cards from the current wave table until credits deplete or `ActiveCap` is reached:
- **Fodder cost:** `1–2` credits
- **Artillery / Fast Hunter cost:** `4–6` credits
- **Siege-Breaker cost:** `10–15` credits
- **Elite Modifier (`2.5x HP`, `1.4x Size`, glowing aura, drops Chest/Gold):** `4x` base cost, spawns on fixed Elite timers.

### 2.3 Thronefall Wave Previews & Lane Targeting
- At **Dawn** of each Cycle, `wave_director` pre-rolls that Cycle's **Night Siege spawn lanes** (1–2 lanes in Cycle 1, 2–3 lanes in Cycles 2–3, all 4 lanes in Cycle 4) and projects **Glowing Ground Preview Arrows + Threat Banners** at the corresponding Ring 2 approaches.
- Players use Day/Dusk to fortify threatened **Gate/Tower Pads**, rally **Barracks Squads**, or greedily build **Economy Pads** on unthreatened flanks before Night build-lockout begins.

---

## 3. Full 20-Minute Wave & Cycle Table (4 Cycles × 3 Phases)

Each **Cycle** lasts **5:00 minutes**: **Day (2:00)** → **Dusk (1:30)** → **Night Siege (1:30)**.

### Cycle 1 — *The Gathering Dusk* (`0:00 – 5:00`)
*Focus: Early leveling, first mining run for Nitra, building 1–2 starter Gate Turrets.*

| Wave | Time | Phase | Credits/s | Enemy Composition & Weights | Special Events / Bosses |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **W1** | `0:00–2:00` | Day 1 | `1.8` | 75% Spider Swarmers (`HUNTER`), 25% Hound Pups (`HUNTER`) | 2 Gold Veins + 2 Nitra Veins + 1 Charge Shrine active in Ring 1. |
| **W2** | `2:00–3:30` | Dusk 1 | `3.2` | 50% Spiders, 30% Adult Hounds, 20% Warrior Spiders (`HUNTER`) | **1st Elite Pack** (02:30): 2 Elite Hounds (drop Weapon Upgrade Chest). |
| **W3** | `3:30–5:00` | **Night 1** | `4.5` | 45% Shadow Crawlers, 35% Hounds, 20% **Clockwork Knight** (`SIEGER`) | **Darkness Perimeter Active.** **Mini-Boss (04:30):** *Armored Clockwork Rook* charges East Gate. |

---

### Cycle 2 — *Iron & Venom* (`5:00 – 10:00`)
*Focus: Reaching Weapon Lv 6 Overclocks, unlocking Crock-Forge Reforge station, defending 2 simultaneous gates.*

| Wave | Time | Phase | Credits/s | Enemy Composition & Weights | Special Events / Bosses |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **W4** | `5:00–7:00` | Day 2 | `6.0` | 40% Cave Spiders, 30% Spitters (`ARTILLERY`), 30% Batilisks (`DISRUPTOR`) | Ring 2 **Crock-Forge (Microwave)** & **2nd Charge Shrine** activate; fresh Ore Veins spawn. |
| **W5** | `7:00–8:30` | Dusk 2 | `8.5` | 35% Spitters, 35% Red Fire Hounds, 20% **Treeguard Saplings** (`SIEGER`), 10% Depth Worms (`DISRUPTOR`) | **Boss Altar** opens in Ring 2 (optional early summon for bonus Artifact). |
| **W6** | `8:30–10:00` | **Night 2** | `11.0` | 40% Terrorbeaks (`HUNTER`), 30% Clockwork Bishops (`ARTILLERY`), 30% **Clockwork Rooks** (`SIEGER`) | **Main Boss (09:15):** *Shadow-Forged Deerclops* (`SIEGER` — freezes turrets in cone unless intercepted outside Ring 0!). |

---

### Cycle 3 — *The Shattered Front* (`10:00 – 15:00`)
*Focus: Weapon Lv 10 Evolutions + Lv 12 Overclocks, upgrading turrets to Tier 2/3, Overcrit builds online.*

| Wave | Time | Phase | Credits/s | Enemy Composition & Weights | Special Events / Bosses |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **W7** | `10:00–12:00` | Day 3 | `14.0` | 35% Shattered Husks (`SIEGER`), 35% Blue Ice Hounds, 30% Splumonkey Raiders (`DISRUPTOR`) | **Meteor Shower Mining Event:** High-density Thulecite Scrap meteors land in Ring 2. |
| **W8** | `12:00–13:30` | Dusk 3 | `17.5` | 30% Merm Raiders, 30% Tallbirds, 25% Clockwork Bishops, 15% **Rock Lobsters** (`SIEGER` — high armor) | **Double Elite Ambush** (12:30): 3 Armored Elites spawn near active Supply Pod zone. |
| **W9** | `13:30–15:00` | **Night 3** | `22.0` | 40% Shadow Thralls, 30% Nightmare Hounds, 30% **Ancient Clockwork Siege Squad** (`SIEGER`) | **Main Boss (14:00):** *Armored Bearger* (`SIEGER` — ground-pound destroys Tier 1 Walls & knocks back players). |

---

### Cycle 4 — *The Constant's Last Stand* (`15:00 – 20:00`)
*Focus: Full 4–6 evolved weapon loadouts, Lv 18 Overclocks, surviving the Final Swarm + Siege Finale.*

| Wave | Time | Phase | Credits/s | Enemy Composition & Weights | Special Events / Bosses |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **W10** | `15:00–17:00` | Day 4 | `26.0` | 30% Brightshade Thralls, 30% Fused Shadeling Swarms, 25% Bishops, 15% Depth Worms | Last major Ring 2 Shrine & Crock-Forge discount window (`-30%` Gold cost). |
| **W11** | `17:00–18:30` | Dusk 4 | `32.0` | All-biome elite mix: 4-direction **Flank Rush** (`HUNTER` + `SIEGER` pairs) | **Turret Overcharge Beacon** activates in Ring 0 if Core HP > 50%. |
| **W12** | `18:30–20:00` | **Final Night** | `40.0` | Endless Nightmare Tide (`Shadow` + `Lunar` + `Clockwork` siege units) | **Final Boss (19:00):** *Ancient Fuelweaver Siege Avatar* (summons Bone Walls & Shield Weavers while marching on the Fortress). |

**Victory Condition:** Defeat *Ancient Fuelweaver Siege Avatar* and survive until `20:00` → Players choose **Extract / Victory** (claims Meta-Progression *Thulecite Crowns* + Unlocks) OR **Enter Endless Overtime** (`t > 20:00`: HP/Spawn scale by `+25%` every 60s, Boss spawns every 90s).

---

## 4. Map Objective Cadence Summary

| Objective | Spawn Timing | Location | Reward |
| :--- | :--- | :--- | :--- |
| **Gold & Nitra Veins** | Respawn every `90s` (at Day start) | Ring 1 & Ring 2 lanes | Gold (Reforge/Shop) & Nitra (`40` = Supply Pod) |
| **Charge Shrine** | 2 active per Cycle | Ring 1–2 (outer quadrants) | Hold 10s → Free Rare/Epic Upgrade or `+25%` Bastion Repair |
| **Crock-Forge (Microwave)** | Activates Cycle 2 (`5:00+`) | 2 fixed ruins in Ring 2 | Spend Gold to duplicate an owned Artifact or upgrade weapon rarity |
| **Boss Altar** | Optional, 1 per Cycle (Cycles 2–4) | Far Ring 2 corners | Spawns immediate Mini-Boss + guaranteed **Artifact Chest** |
| **Supply Pod** | Player-triggered (`40 Nitra`) | Target drop flare in Ring 1–2 | 1 Artifact Draft + Team Skill Cooldown Reset + Scrap bundle |
