# 01 — Technical Architecture

> **Not in the build:** the Prestige idea (skins that give stats). No skin changes any number (TODO-09, closed 2027-01-02).

> **Written before the playtests.** Where this differs from the [conflict tracker](../conflict-tracker.md) or the numbers in the [balance review](../Testing/v0.1.0/P0/review/README.md), those count.

## 1. Locked Target Platform: *Don't Starve Together* (`322330`)

**Decision Confirmed:** Build exclusively on ***Don't Starve Together* (Steam App `322330`)** to unlock multiplayer co-op horde defense (while still allowing solo runs via local "Host Game").

| Criterion | *Don't Starve Together* (`322330`) — **Selected** | *Don't Starve* (`219740`) — *Out of Scope* |
| :--- | :--- | :--- |
| **Singleplayer & Multiplayer** | Supports both solo local hosting ("Host Game" offline/friends-only) AND 2–6+ player co-op natively. | Strictly singleplayer. |
| **Modding API Depth** | `game_modes` in `modinfo.lua`, `AddModRPCHandler`, `AddClientModRPCHandler`, `net_*` replication, `SkillTree` framework, modern `worldsettings`, richer `AddClassPostConstruct` hooks. | Older engine branch; lacks DST's modern hooks and multiplayer netcode. |
| **Base Roster** | **19 core characters** (+ Wonkey + Starter Pack 2027 Prestige variants). | 5 DS-only DLC characters (*Walani, Wilbur, Woodlegs, Wheeler, Wilba*) may optionally be ported into DST later as custom Outlander heroes. |

> **Engineering Rule:** Designing for DST's Server/Client separation from Day 1 costs ~15% extra boilerplate (`TheWorld.ismastersim` guards, `net_*` vars, RPCs) and guarantees singleplayer + multiplayer support forever.

---

## 2. Mod Directory & File Structure

```text
survive_together/
├── modinfo.lua                     -- Metadata, API v10, DST flags, config options
├── modmain.lua                     -- Entry point: assets, prefabs, GameMode, HUD, RPCs
├── modworldgenmain.lua             -- Custom TaskSet, Rooms, Bastion arena worldgen
├── modicon.tex / modicon.xml
├── images/
│   ├── inventoryimages/            -- Weapon/item/tome icons (.tex/.xml)
│   └── ui/                         -- Draft cards, HUD bars, skill icons
├── anim/                           -- Compiled Spriter packages (.zip)
├── sound/                          -- Optional FMOD banks (.fsb/.fev)
└── scripts/
    ├── defs/                       -- Pure-data design tables (easy balancing)
    │   ├── weapons.lua             -- Swords, Bows, Guns, Magic definitions & scaling
    │   ├── overclocks.lua          -- Lv 6/12/18 weapon mutators
    │   ├── tomes.lua               -- Passive rule-changing tomes
    │   ├── artifacts.lua           -- Supply Drop / Shrine passive items
    │   ├── characters.lua          -- Starting skills, weapons, stat curves
    │   └── waves.lua               -- Wave compositions, siege bosses, timers
    ├── components/
    │   ├── survivor_loadout.lua    -- 4-6 weapon slots, tomes, artifacts, stats
    │   ├── auto_attacker.lua       -- Independent weapon cooldowns & targeting
    │   ├── proc_engine.lua         -- Overcrit math, proc coefficients, on-hit chain
    │   ├── xp_collector.lua        -- Magnet radius, level curve, draft triggers
    │   ├── bastion_core.lua        -- Castle HP, shield, aura buffs, repair state
    │   ├── turret_hardpoint.lua    -- Automated defense towers & targeting
    │   ├── wave_director.lua       -- Budgeted spawner, flank/siege routing, bosses
    │   └── horde_unit.lua          -- Ultra-lightweight mob AI (replaces Brain)
    ├── prefabs/
    │   ├── bastion_citadel.lua
    │   ├── bastion_turrets.lua
    │   ├── survivor_weapons.lua    -- Data-driven weapon/projectile emitters
    │   ├── xp_gem.lua              -- Tiered XP gems + consolidation support
    │   ├── mining_vein.lua         -- Gold / Nitra / Thulecite destructible nodes
    │   ├── map_shrine.lua          -- Charge shrines, Reforge Crock-Pot, Supply Pod
    │   └── horde_mobs.lua          -- Lightweight enemy prefabs
    ├── widgets/
    │   ├── survivor_hud.lua        -- Master overlay (Wave, Castle HP, Weapons, XP)
    │   ├── draft_modal.lua         -- 3-choice level-up / overclock / artifact UI
    │   ├── bastion_build_bar.lua   -- Turret/wall/upgrade quickbar
    │   └── damage_numbers.lua      -- Client-side floating crit / overcrit popups
    └── map/
        ├── tasksets/bastion_arena.lua
        ├── rooms/bastion_zones.lua
        └── layouts/citadel_keep.lua
```

---

## 3. Core `modinfo.lua` & `modmain.lua` Skeleton

### `modinfo.lua`
```lua
name = "Survive Together"
description = "Total conversion: Vampire Survivors + DRG: Survivor + Castle Defense."
author = "YourName"
version = "0.1.0"
api_version = 10

dont_starve_compatible = false
reign_of_giants_compatible = false
dst_compatible = true

all_clients_require_mod = true
server_filter_only = false

configuration_options = {
    {
        name = "hazard_level",
        label = "Hazard Level",
        options = {
            {description = "Haz 1 (Standard)", data = 1},
            {description = "Haz 2 (Veteran)", data = 2},
            {description = "Haz 3 (Nightmare)", data = 3},
            {description = "Haz 4 (Hell)", data = 4},
        },
        default = 1,
    },
    {
        name = "draft_timeout",
        label = "Level-Up Draft Window",
        options = {
            {description = "5 Seconds (Recommended)", data = 5},
            {description = "8 Seconds (Relaxed)", data = 8},
        },
        default = 5,
    },
    {
        name = "floating_damage_numbers",
        label = "Floating Damage Numbers (Experimental)",
        options = {
            {description = "Off (Clean View)", data = "off"},
            {description = "Overcrits Only (Test)", data = "overcrits"},
            {description = "All Hits", data = "all"},
        },
        default = "off",
    },
    {
        name = "horde_cap",
        label = "Max Active Enemies",
        options = {
            {description = "150 (Low-End PC)", data = 150},
            {description = "250 (Balanced)", data = 250},
            {description = "350 (Chaos)", data = 350},
        },
        default = 250,
    },
}
```

### `modmain.lua` Initialization Hooks
1. **Register Custom Game Mode:** Define `game_modes = { { name = "survive_together", ... } }` in `modinfo.lua` (replacing the removed `AddGameMode` hook) so vanilla survival expectations (ghost drain, starvation, freezing) are cleanly bypassed.
2. **Override Player Initialization (`AddPlayerPostInit`):**
   - Attach `survivor_loadout`, `auto_attacker`, `proc_engine`, `xp_collector`.
   - Disable or repurpose vanilla components:
     - `hunger`: Freeze drain or repurpose into **Adrenaline / Ammo Reserve** (0–100, fuels active skills).
     - `sanity`: Repurpose into **Arcane Resonance / Madness** (higher or lower thresholds trigger magic/crit perks rather than random Crawling Horrors ruining auto-aim).
     - `temperature`: Disable seasonal freezing/overheating penalties unless triggered by specific elemental waves.
   - Replace vanilla `playeractionpicker` left-click attack dependency: walking (`WASD` or click-to-move) controls positioning while `auto_attacker` fires equipped weapons continuously, plus optional **Manual Aim / Cursor Bias** toggle (`Space` or `Right-Click` active dash/skill).
3. **Override World Initialization (`AddPrefabPostInit("world", ...)`):**
   - Attach `wave_director` and `spatial_grid` on `TheWorld.ismastersim`.
   - Spawn or convert the central `multiplayer_portal` (Florid Postern) into `bastion_citadel`.

---

## 4. World Generation (`modworldgenmain.lua`)

Instead of an enormous random continent, generate a **purpose-built concentric arena** (~180x180 to 240x240 tiles) with distinct tactical rings:

1. **Ring 0 — The Fortress Keep (Radius 0–14 tiles, Daytime Sanctuary):**
   - Central **Fortress Keep** surrounded by **4 pre-built Lv 1 Gate Pads**, **4 pre-built Lv 1 Wall Pads**, **2 pre-built Lv 1 Watchtowers**, plus expandable empty **Tower Pads** and **Inner Economy Pads** (*Castle Story* / *Thronefall* hybrid; Barracks pads deferred post-v1.0 MVP).
2. **Ring 1 — Contested Outskirts & Outpost Pads (Radius 14–55 tiles):**
   - Open combat lanes with **Forward Tower Pads** and **High-Yield Exposed Economy Pads** (Windmill Farms / Thulecite Mines), plus **minable Gold/Nitra resource veins** (no tilemap terrain carving—only Gates, Walls, and Towers are destructible).
   - Displays **Glowing Wave Preview Arrows & Threat Banners** before Night Siege showing exact incoming attack directions.
3. **Ring 2 — Outer Frontier & Shrines (Radius 55–95 tiles):**
   - High-value **Map Objectives** designed to pull players away from the castle:
     - **Charge Shrines** (stand inside zone for 10s → guaranteed Rare+ upgrade or Bastion repair).
     - **Crock-Forge "Microwaves"** (Megabonk-style: spend Gold to duplicate a held Artifact or reroll rarity).
     - **Boss Summon Altars** (optional risk/reward: spawn an early Mini-Boss + Curse multiplier for an Artifact Chest).
     - **Supply Drop Landing Zones** (triggered by mining Nitra/Saltpeter veins).

---

## 5. Combat, Auto-Attack & Math Engine

### 5.1 Weapon Slot & Auto-Attack Architecture
Each player has:
- **4 Active Weapon Slots** (expandable to 5–6 via Artifacts/Meta-progression).
  - Slot 1 is locked to the character's **Starting Signature Weapon** (or chosen Class Mod weapon).
  - Slots 2–4 can be filled from any of the 4 schools (**Sword, Bow, Gun, Magic**) during level-up drafts.
- **4 Passive Tome Slots** (scaling global rules: Attack Speed, Projectile Count, Area/Cleave Size, Crit/Overcrit, Magnet/XP, Bastion Engineering).
- **Unlimited Artifacts** (stackable passive relics from Supply Drops/Chests/Shrines).

Each weapon runs an independent timer inside `auto_attacker.lua`:
```lua
weapon_state.cooldown_remaining = weapon_state.cooldown_remaining - dt
if weapon_state.cooldown_remaining <= 0 then
    local targets = TheWorld.components.spatial_grid:QueryRadius(px, py, weapon.range)
    if #targets > 0 or weapon.fire_without_target then
        weapon:Fire(inst, targets)
        weapon_state.cooldown_remaining = weapon.base_cd / stats.attack_speed_mult
    end
end
```

### 5.2 Overcrit & Proc Coefficient Engine (`proc_engine.lua`)
Inspired directly by *Megabonk* and *Risk of Rain* / *DRG: Survivor*:

- **Overcrit Formula:**
  - Let $C = \text{CritChance}$ (e.g., $1.45 = 145\%$) and $M = \text{CritDamageBonus}$ (default $+1.0$, i.e., $2.0\times$ on Tier 1).
  - Guaranteed crit tier: $T_{\text{base}} = \lfloor C \rfloor$.
  - Fractional roll: if $\text{rand}() < (C - \lfloor C \rfloor)$, $T = T_{\text{base}} + 1$, else $T = T_{\text{base}}$.
  - Damage multiplier: $\text{Mult} = 1 + (T \times M)$.
  - Visual feedback: Tier 0 = White, Tier 1 = Gold, Tier 2 = Orange, Tier 3+ = Crimson/Violet with hitstop/scale pop!
- **Proc Coefficients:**
  - Every weapon/attack passes a `proc_coeff` $\in [0.1, 1.5]$ into `ApplyDamageWithProcs(attacker, target, raw_dmg, weapon_tags, proc_coeff)`.
  - On-hit items (e.g., *Lightning Rod*, *Vampiric Fang*, *Explosive Powder*) roll `item.base_chance * proc_coeff`.
  - Prevents rapid-fire Guns (Gatling: `0.15`) from infinitely outscaling slow heavy Bows/Swords (`1.0–1.5`).
- **Kinetic Physics (Megabonk Feel):**
  - Instead of vanilla DST static flinches, apply short velocity impulses via `target.Physics:SetMotorVelOverride` / `SetVel` over `0.12–0.25s` away from impact vector, scaling with weapon `knockback` vs mob `mass`.

---

## 6. Castle Defense & Wave Director

### 6.1 Bastion Core, Build Pads & Economy (`bastion_core.lua`, `bastion_pad.lua`)
*(Full Thronefall-inspired design in [07-thronefall-bastion-system.md](07-thronefall-bastion-system.md).)*
- **Fortress Keep:** Shared team objective with Lv 1–3 upgrades granting global **Fortress Perks** (*Builder's Guild*, *Commander's Aura*, *Royal Treasury*, etc.).
- **Predefined Build Pads:** Walk onto fixed sockets (`GATE`, `WALL`, `TOWER`, `BARRACKS`, `ECONOMY`) and hold `[E]` to stream Gold into upgrades.
- **Thronefall Dawn Cycle:** Economy structures (*Pig Houses*, *Farms*, *Mines*) pay Gold at Dawn **only if undestroyed**, while any destroyed structures **auto-rebuild at Dawn for free** if the Fortress survives.
- **Build Lockout & War Gong:** Construction locks once Night Siege starts; players can ring the Fortress War Gong during Day/Dusk to summon Night early for bonus Gold.

### 6.2 Day / Dusk / Night Wave Pacing
A full match lasts **15–20 minutes** (3–5 escalating Day/Dusk/Night cycles) or Endless mode:
- **Day (90s):** Skirmishers + Flyers + Miners' Window. Ideal time to mine veins and activate outer Shrines.
- **Dusk (60s):** Faster elites, ranged spitters, and split-lane flankers.
- **Night (60–90s):** **Siege Wave.** Darkness closes in outside player/Bastion light radius (using *Shadow Shield* / *Lantern Aura* rather than instant Charlie one-shot kills). Siege-breaker elites & Bosses march directly toward the Bastion Core.

---

## 7. Performance Architecture (Critical for Horde Survival in DST)

Vanilla DST lags severely with 100+ standard mobs because every mob runs a full C++ `Physics`, `Network`, `Brain` behavior tree, and `StateGraph` every tick, plus `TheSim:FindEntities` O(N) C++ lookups.

To smoothly sustain **250–350+ enemies** in multiplayer:

1. **Strip `Brain` & `StateGraph` Bloat on Fodder Mobs:**
   - Do **not** give horde fodder (`hound`, `spider`, `shadow_thrall`) full vanilla `Brain` tables (`PriorityNode` trees).
   - Use a single C-friendly `horde_unit` component updated in **4 staggered round-robin buckets** (25% of mobs recalculate steering/target vector per tick = 7.5 Hz steering, smooth 30 Hz physics movement).
2. **Server Spatial Hash Grid (`spatial_grid.lua`):**
   - Partition the arena into `4x4` unit cells updated at 10–15 Hz.
   - All auto-aim targeting, AoE explosions, and projectile-vs-enemy hits query the Lua hash grid instead of calling `TheSim:FindEntities` 60 times/second.
3. **XP Gem Consolidation ("Mega-Gem" Merging):**
   - Hard-cap ground XP entities (e.g., `MAX_GEMS = 100`).
   - When exceeded, merge the oldest/nearest 10 small gems within 8 units into 1 high-value **Condensed Gem** (blue → purple → red → gold). Keeps network replication and entity count flat even after killing 2,000 mobs.
4. **Entity Pooling & Client-Only Cosmetic Projectiles:**
   - Pool damage popups, hit sparks, and XP gems instead of constant `SpawnPrefab` / `Remove` churn.
   - For high-RoF Guns/Bows: compute hit detection server-side (swept line/capsule against `spatial_grid`), and broadcast a single compact event/net-event so **clients spawn non-networked (`local inst = CreateEntity()`) visual tracers**. This reduces network bandwidth by 80–90%.
5. **5-Second Server-Authoritative Co-op Draft Window & Ultra-Simple HUD:**
   - **Minimal HUD:** Keep the screen clean—just a slim top bar (**Wave / Phase · Fortress HP · Treasury Gold · Team Level & XP**) and a small floating Pad prompt only when standing on a socket.
   - **5-Second Auto-Pick Draft:** On team Level-Up, the server rolls 3 choices per player and starts an authoritative **`5.0s` countdown**. A compact 3-card strip slides in (`[1]`, `[2]`, `[3]` or click, taking strict input priority over Pad hotkeys). If a player selects nothing before `5.0s` expires, the **server automatically grants 1 of the 3 choices at random** so co-op flow never stalls or pauses.
   - **Experimental Floating Damage Numbers:** Keep hit-flash + audio as baseline; gate floating Overcrit popups behind a toggle (`off` / `overcrits` / `all`) to playtest visual clarity against DST's 2.5D art.

---

## 8. Networking & Asset Pipeline

### 8.1 Server/Client Contract
- **Server (`TheWorld.ismastersim`):** Authoritative for all HP, XP, cooldowns, weapon rolls, Bastion upgrades, and mob positions.
- **Netvars (`net_*`):** Sync HUD values (`net_ushortint` for Wave/Timer/BastionHP, `net_string` JSON/packed payload only on level-up draft generation or inventory change).
- **RPCs (`SendModRPCToServer` / `AddModRPCHandler`):**
  - `SelectDraftChoice(choice_index)` — server validates `choice_index` against the player's stored pending draft table!
  - `BuildOrUpgradeTurret(hardpoint_id, turret_type)` — server validates resources & proximity/permissions.
  - `TriggerActiveSkill(aim_x, aim_z)` — server validates cooldown & player alive state.

### 8.2 Art & Animation Pipeline
- **Phase 1–2 (Rapid Prototyping):** Reuse existing DST `.zip` animation banks (`nightsword`, `glasscutter`, `spear`, `blowdart`, `slingshot`, `firestaff`, `icestaff`, `winona_catapult`) with tinted `AnimState:SetMultColour` / `SetScale`.
- **Phase 3+ (Custom Weapons, UI & Mobs):**
  1. Author 2D cutout art as PNG layers.
  2. Animate in **Spriter** (`.scml`).
  3. Compile via **Don't Starve Mod Tools** (`scml.exe` / community `krane` + `ktech`) into `anim.bin`, `build.bin`, and `.tex`/`.xml` atlases inside `anim/*.zip`.
