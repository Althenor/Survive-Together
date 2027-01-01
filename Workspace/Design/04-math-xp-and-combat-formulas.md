# 04 — Exact XP, Damage, Overcrit & Economy Formulas

> **Written before the playtests.** Where this differs from the [conflict tracker](../conflict-tracker.md) or the numbers in the [balance review](../Testing/v0.1.0/P0/review/README.md), those count.

This document specifies the deterministic Lua formulas used by `xp_collector.lua`, `proc_engine.lua`, `auto_attacker.lua`, and `wave_director.lua` so combat scaling stays crisp through Minute 20+ without integer overflow or runaway exponential lag.

---

## 1. XP Progression & Gem Consolidation

### 1.1 Level-Up XP Curve
A 20-minute match targets **Player Level 25–35** on a standard clear (and Level 45+ in Endless):

$$\text{XPRequired}(L) = \text{round}\!\left(25 + 15 \cdot L + 3.2 \cdot L^{1.65}\right)$$

| Level Transition | XP Required | Cumulative XP | Target Match Time |
| :--- | :--- | :--- | :--- |
| $1 \to 2$ | 43 | 43 | ~0:20 |
| $2 \to 3$ | 65 | 108 | ~0:45 |
| $5 \to 6$ | 146 | 476 | ~2:15 |
| $10 \to 11$ | 318 | 1,685 | ~5:30 |
| $15 \to 16$ | 528 | 3,865 | ~9:30 |
| $20 \to 21$ | 773 | 7,208 | ~13:30 |
| $25 \to 26$ | 1,049 | 11,880 | ~17:00 |
| $30 \to 31$ | 1,353 | 17,995 | ~20:00 |

### 1.2 Co-op Shared XP Formula
In multiplayer, XP is **pooled globally** into `TheWorld.components.team_xp` so support/defender roles at the Bastion never fall behind fast kiters. To keep leveling pace similar across 1–6 players while rewarding larger swarms:

$$\text{EffectiveXP}(x, N) = x \cdot \frac{1}{1 + 0.35 \cdot (N - 1)} \cdot (1 + \text{XPGainBonus}_{\text{team}})$$

Where:
- $x$ = raw gem value
- $N$ = active alive/connected players ($1 \dots 6$)
- $\text{XPGainBonus}_{\text{team}}$ = average of players' `xp_gain_mult` (Tomes/Artifacts/Wilson's Pocket Alchemy Kit).

### 1.3 XP Gem Tiers & Consolidation Algorithm (`MAX_GEMS = 100`)
To guarantee stable frame rates when 300+ mobs die:
- **Tier 1 (Cyan Shard):** `1–4 XP`
- **Tier 2 (Violet Gem):** `5–24 XP`
- **Tier 3 (Crimson Ruby):** `25–99 XP`
- **Tier 4 (Solar Condensed Gem):** `100+ XP`

**Merge Rule (Server Tick every 1.0s):**
```lua
local MAX_GROUND_GEMS = 100
if #active_gems > MAX_GROUND_GEMS then
    -- Sort oldest first; merge batches of 10 into a single Tier 3/4 gem
    local anchor = active_gems[1]
    local total_xp = anchor.xp_value
    for i = 2, math.min(12, #active_gems) do
        local g = active_gems[i]
        total_xp = total_xp + g.xp_value
        RecycleGemToPool(g)
    end
    anchor:SetXPValue(total_xp) -- Updates tint/scale to Tier 3/4
end
```
**Magnet Pull Speed:** When within player `pickup_radius` (base `4.5` units, scaled by Excavation Tome), gems accelerate toward the player at $v(t) = \min(28,\; 10 + 24 \cdot t_{\text{pull}})$ units/s.

---

## 2. Combat Damage, Overcrit & Proc Pipeline

### 2.1 Multiplicative Buckets Formula
Keep bonuses grouped into distinct additive buckets that multiply together (prevents single-stat stacking from breaking at $10^9$ damage while keeping synergies rewarding):

$$\text{Damage}_{\text{final}} = \text{BaseDmg}(W, L_w) \cdot M_{\text{might}} \cdot M_{\text{school}} \cdot M_{\text{elem}} \cdot M_{\text{crit}} \cdot M_{\text{vuln}} \cdot M_{\text{armor}}$$

Where:
1. **$\text{BaseDmg}(W, L_w)$:** Weapon base damage at weapon level $L_w$:
   $$\text{BaseDmg} = D_0 \cdot \left(1 + 0.18 \cdot (L_w - 1)\right) + \Delta_{\text{overclock}}$$
2. **$M_{\text{might}}$ (Global Damage Bucket):** $1 + \sum \text{GlobalDmg\%}$ (e.g., Wolfgang Mighty `+0.35`, Gilded Greed Idol `+0.01 * gold/25`).
3. **$M_{\text{school}}$ (Weapon School Bucket):** $1 + \sum \text{SchoolDmg\%}$ (`Sword`, `Bow`, `Gun`, or `Magic` specific buffs).
4. **$M_{\text{elem}}$ (Elemental / Conditional Bucket):** $1 + \sum \text{ElementalOrBoss\%}$ (e.g., `+0.25` vs Armored, `+0.50` vs Frozen targets).
5. **$M_{\text{crit}}$ (Overcrit Multiplier):** Computed dynamically per hit (Section 2.2).
6. **$M_{\text{vuln}}$ (Target Debuff):** $1 + \sum \text{Vulnerability}$ (e.g., Spectral Chill `+0.15`, Shadow Prison `+0.30`).
7. **$M_{\text{armor}}$ (Enemy Mitigation):**
   $$M_{\text{armor}} = \frac{100}{100 + \max(0,\; \text{TargetArmor} - \text{ArmorPierce})}$$

### 2.2 Megabonk-Style Overcrit Math
Let $C \ge 0$ be total Crit Chance as a decimal (e.g., `1.65` = `165%`), and $K$ be Crit Damage Bonus (base `1.0`, meaning a Tier 1 crit deals $2.0\times$ damage):

$$T_{\text{min}} = \lfloor C \rfloor, \qquad p_{\text{up}} = C - \lfloor C \rfloor$$
$$T = \begin{cases} T_{\text{min}} + 1 & \text{if } U(0,1) < p_{\text{up}} \\ T_{\text{min}} & \text{otherwise} \end{cases}$$
$$M_{\text{crit}} = 1 + T \cdot K$$

**Expected Multiplier:** $\mathbb{E}[M_{\text{crit}}] = 1 + C \cdot K$ (perfectly linear in $C$, with exciting burst variance at fractional thresholds!).

| Crit Chance ($C$) | Crit Bonus ($K$) | Guaranteed Tier | Roll Chance for Next Tier | Multiplier Range | Popup Color |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `0.25` (25%) | `1.0` | Tier 0 | 25% → Tier 1 | `1.0x` / `2.0x` | White / Gold |
| `1.35` (135%) | `1.2` | Tier 1 | 35% → Tier 2 | `2.2x` / `3.4x` | Gold / Orange |
| `2.60` (260%) | `1.5` | Tier 2 | 60% → Tier 3 | `4.0x` / `5.5x` | Orange / Crimson |
| `3.10` (310%) | `2.0` | Tier 3 | 10% → Tier 4 | `7.0x` / `9.0x` | Crimson / Violet |

### 2.3 Proc Coefficients & Anti-Loop Cascade Guard
Every attack carries a `proc_coeff` ($\rho \in [0.10, 1.50]$) and a `proc_depth` integer (primary weapon hit = `0`):

- **Trigger Probability:**
  $$P_{\text{trigger}} = \min\!\left(1.0,\; P_{\text{artifact}} \cdot \rho \cdot (1 + \text{LuckBonus})\right)$$
- **Cascade Rule (Critical for Performance & Balance!):**
  - Secondary effects spawned by an Artifact (e.g., *Lightning Rod* arc, *Volatile Nitra* explosion) inherit `proc_depth = parent_depth + 1` and reduced $\rho_{\text{child}} = 0.25 \cdot \rho_{\text{parent}}$.
  - **Hard Cap:** `MAX_PROC_DEPTH = 2`. Effects at `proc_depth >= 2` pass `proc_coeff = 0` so two on-hit items can never trigger an infinite server-crashing loop!

| Weapon Archetype Example | Base Cooldown | Hits / Sec (Base) | `proc_coeff` ($\rho$) |
| :--- | :--- | :--- | :--- |
| Clockwork Gatling | `0.12s` | `8.3` | `0.15` |
| Volley Shortbow (5 arrows) | `1.10s` | `4.5` | `0.35` per arrow |
| Flintlock Repeater | `0.85s` | `1.2` | `1.00` |
| Iron Broadsword Cleave | `1.20s` | `0.83` (multi-hit) | `0.70` |
| Titan's Iron Greatsword / Cannon | `1.80s` | `0.55` | `1.25` |

### 2.4 Kinetic Knockback & Mass Impulse
For *Megabonk*-style physical crowd scattering inside DST's 2D plane:

$$V_{\text{impulse}} = \text{clamp}\!\left(\frac{F_{\text{weapon}} \cdot (1 + \text{KnockbackBonus})}{\text{MobMass}},\; 0,\; 22\right)$$
$$\text{Duration} = 0.14\text{s} \quad (\text{Bosses: } 0.25\times \text{ impulse, immune to stun lock via } 2.0\text{s poise CD})$$

Apply via `target.Physics:SetMotorVelOverride(dir_x * V, 0, dir_z * V)` during the `0.14s` knockback tag, then restore normal `horde_unit` steering.

---

## 3. Attack Speed, Cooldown & DPS Curve Targets

### 3.1 Attack Speed Formula (Diminishing/Asymptotic Safety)
To prevent cooldowns reaching `0.000s` and firing 30 times per frame:

$$\text{EffectiveCD} = \max\!\left(\text{MinCD}_{\text{weapon}},\; \frac{\text{BaseCD}}{1 + \text{AttackSpeedBonus}}\right)$$

With $\text{MinCD}_{\text{weapon}}$ typically `0.08s` (Gatling) to `0.25s` (Heavy Sword/Cannon). Beyond $\text{MinCD}$, excess Attack Speed converts into **+Bonus Damage% (`ExcessAS * 0.5`)** so Attack Speed upgrades are never wasted!

### 3.2 Target DPS vs. Enemy EHP Scaling (Hazard 1, Solo)
| Match Time | Avg Player Level | Expected Player Single-Target DPS | Expected AoE Pack DPS | Fodder Mob EHP | Elite EHP | Boss EHP |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `0:00 – 2:00` | Lv 1–5 | `25 – 60` | `45 – 120` | `30 – 55` | `350` | — |
| `2:00 – 6:00` | Lv 6–12 | `110 – 320` | `250 – 750` | `75 – 160` | `1,200` | `8,500` (Miniboss) |
| `6:00 – 12:00` | Lv 13–21 | `450 – 1,200` | `1,100 – 3,500` | `200 – 450` | `3,800` | `28,000` (Siege Boss) |
| `12:00 – 20:00` | Lv 22–32 | `1,600 – 4,500+` | `4,500 – 15,000+` | `550 – 1,100` | `9,500` | `85,000` (Final Boss) |

---

## 4. Resource Economy (Gold, Nitra, Scrap)

- **Gold Nuggets:** Dropped by killed Elites (`3–8`), Gold Veins (`8–15`), and Loaded Dice procs. Used at **Crock-Forge Reforge Stations** (`25–75 Gold` to duplicate/upgrade an Artifact) and **Shop Shrines** (`20–50 Gold` for Weapon Levels/Rerolls).
- **Nitra / Saltpeter:** Mined from red crystalline Nitra Veins in Ring 1–2 (`6–12` per vein). Spending **`40 Nitra`** calls a **Supply Pod** anywhere in Ring 1–2 (drops 1 Artifact Choice + full ammo/skill recharge + 50% Bastion minor heal).
- **Thulecite Scrap (Bastion Currency):** Dropped by Siege waves and rock clearing. Builds & upgrades Turret Hardpoints (`25 / 50 / 90 Scrap`) and Gate Walls (`15 / 35 / 60 Scrap`).
