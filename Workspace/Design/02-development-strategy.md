# 02 — Development Strategy & Roadmap

> **Written before the playtests.** Where this differs from the [conflict tracker](../conflict-tracker.md) or the numbers in the [balance review](../Testing/v0.1.0/P0/review/README.md), those count.

## 1. Strategic Approach: Build the Fun Loop First (Locked Scope Guardrails)

Total conversions fail when creators spend 3 months rewriting worldgen, terrain destruction, and custom Spriter art before testing whether the 5-minute loop feels addictive. These **4 Non-Negotiable Production Rules** now govern development:

1. **Zero Custom `.scml` Art Until Phase 2 Is Playtested & Fun:** Reuse and tint/scale native DST animation banks until combat, *Castle Story*/*Thronefall* pacing, and multiplayer co-op feel great.
2. **No True Destructible Terrain:** Only **Gates, Walls, and Towers** are destructible (and auto-rebuild at Dawn). Do not build DRG-style tilemap terrain carving.
3. **Calm Day Prep → Night Siege (*Castle Story* + *Thronefall* Pacing):** Players start with a **basic pre-built Keep** (Fortress + 4 Lv 1 Gates + 4 Lv 1 Walls + 2 Lv 1 Watchtowers). During **Day**, only small, low-aggression mob groups roam outside the Ring-0 Sanctuary so players can scout, gather, and upgrade defenses calmly. At **Night**, full aggressive Siege Waves converge on the Keep.
4. **Ship Content in Modular Batches (4 Core Archetypes First):**
   - **Launch Core (Phase 1–2):** **4 Core Schools/Archetypes** (*Wilson* Gun, *Wigfrid/Wolfgang* Sword, *Walter/Webber* Bow, *Willow/Wanda* Magic), **4 Weapons**, and **Batch 1 (12 Hilarious DST Powerups)**.
   - **Modular Post-Core Waves:** Roll out the remaining roster, Starter Pack 2024–2027 **Strict Sidegrade** variants, and Powerup Batches 2–4 once the core loop is hooked.

---

## 2. Five High-Impact Engineering & Design Enhancements

To maximize game feel, map reliability, and multiplayer stability while keeping scope lean, five architectural enhancements are embedded directly into Phases 1–2:

1. **Deterministic Static Map Layout (`scripts/map/static_layouts/bastion_arena.lua` — Phase 2):**
   - Replace unpredictable procedural `forest` rooms with a handcrafted tile-grid island featuring **4 cardinal bridge/lane approaches** leading into the Keep, framed by impassable chasm/water edges.
   - Guarantees *Thronefall* / *Castle Story*-grade choke points, eliminates ocean-spawn edge cases permanently, and makes directional **Wave Preview Arrows** 100% deterministic.
2. **Dedicated `bastion_state` Replicated Network Component (`forest_network` — Phase 1, *Scaffolded*):**
   - Attach `scripts/components/bastion_state.lua` to `forest_network` syncing `gold`, `nitra`, `xp`, `xp_next`, `level`, `wave`, `citadel_hp`, `citadel_max`, and `next_siege_lanes` via compact `net_*` variables (`net_ushortint` / `net_uint` / `net_byte`).
   - Powers a real-time **Survivor + Thronefall HUD** across all connected clients without polling or RPC spam.
3. **Client-Side Hit-Flash, Audio Juice & Optional Floating Numbers (Phase 1–2, *Hit-Flash Scaffolded*):**
   - Deliver crisp combat feedback **without custom `.scml` art**:
     - Baseline: `0.07s` white hit-flash (`AnimState:SetAddColour`), subtle `TheCamera:Shake` on heavy slams/Overcrits, and pitch-escalating XP pickup chimes.
     - **Experimental Toggle (`floating_damage_numbers`):** Gate floating Overcrit damage numbers behind an optional config toggle (`Off` / `Overcrits Only` / `All`) so we can playtest whether they feel cool or cluttered in DST's 2.5D camera before committing to them.
4. **Standalone Pure-Lua Math & Balance Test Suite (`tests/` — Phase 1–2):**
   - Keep core math (`Overcrit` distribution, `XP curve`, `MAX_PROC_DEPTH = 2` cascade guard, `Wave Credit budgets`, `DPS vs EHP curves`) decoupled from DST globals so automated simulations run in `<1 second` from CLI before every playtest.
5. **Minimalist 4-Button Thronefall Build Wheel / World-Space Pad Prompt (Phase 2):**
   - Standing on any Build Pad displays a crisp, zero-clutter floating prompt directly above the socket:
     - **Tower Pad:** `[1] Ballista 4g | [2] Bombard 4g | [3] Moon Pylon 4g | [4] Saw-Keep 4g`
     - **Gate / Wall / Economy / Fortress Pad:** `[E] Build / Upgrade (Cost g)` + Dawn Gold yield preview.
   - Works smoothly during calm Day/Dusk prep inside the Ring-0 Sanctuary without obscuring combat.

---

## 3. Phased Development Roadmap

### Phase 0: Environment & Reference Study (Week 1)
- **Tooling Setup:**
  - Use local DST install (`mods\survive_together` symlink/junction) + cloned `Tools/ds_mod_tools` (no Steam Workshop required until remote playtests).
  - Read native components (`combat`, `health`, `locomotor`, `grue`, `prefabskins`) directly from `databundles/scripts.zip`.
  - Use `game_modes` in `modinfo.lua` (replacing deprecated `AddGameMode`) and suppress vanilla survival spawners (`hounded`, `shadowcreaturespawner`, `deerclopsspawner`, `beargerspawner`).
- **Test Harness:**
  - Configure a local dedicated server script (`dontstarve_dedicated_server_nullrenderer_x64`) with `-skip_update` and `c_reset()` hot-reload, plus the `tests/` standalone Lua balance runner.

### Phase 1: Core Survivor Vertical Slice (Weeks 2–4)
**Goal:** Playable 5-minute solo/2-player horde loop with starter Keep, HUD, and Batch-1 powerups.
- Strip hunger/temperature/Charlie (`grue`) traps and vanilla crafting clutter.
- Ship the **4 Core Launch Archetypes** (*Wilson* Gun, *Wigfrid/Wolfgang* Sword, *Walter/Webber* Bow, *Willow/Wanda* Magic), **4 Core Weapons**, and **Batch 1 (12 Funny DST Powerups)**.
- Implement `spatial_grid`, `horde_unit` (Daytime Ring-0 Sanctuary + calm sparse Day mobs → aggressive Night waves), centralized `xp_manager` (`MAX_GEMS = 100` merging), `bastion_state` netvars, batched 10 Hz proximity-filtered tracer FX, hit-flash juice (plus experimental floating numbers toggle), and an **Ultra-Simple HUD + 5-Second Auto-Pick 3-Choice Draft** (`[1]`/`[2]`/`[3]`, auto-random after 5s).
- **Exit Gate:** 200+ enemies on screen at 60 FPS with satisfying auto-attacks, knockback, Overcrit juice, and calm Day → tense Night pacing.

### Phase 2: Thronefall / Castle Story Defense + DRG/Megabonk Loop (Weeks 5–8)
**Goal:** Transform the starter keep into the full hybrid game (still **zero custom `.scml` art**).
- Migrate arena to the **Deterministic Static Map Layout (`static_layouts/bastion_arena.lua`)** with 4 cardinal bridge choke points and pre-built starter Lv 1 Keep (Fortress + 4 Gates + 4 Walls + 2 Watchtowers).
- Implement the **Minimalist 4-Button Thronefall Build Wheel**, Lv 1–3 **Fortress Perks**, **Wave Preview Arrows & Threat Banners**, Economy Dawn Gold payouts, free Dawn rebuilds, Night build-lockout, and the **War Gong** early-wave bonus *(Barracks squads deferred post-v1.0 MVP)*.
- Add **Minable Resource Veins** (Gold, Nitra/Saltpeter — no tilemap terrain carving) + **Supply Drop Pods** + **Charge Shrines** + **Crock-Forge Reforge Station** in Ring 1–2.
- Implement **Weapon Lv 6 / 12 / 18 Overclocks** and 1–2 Siege Bosses (*Armored Clockwork Rook*, *Shadow-Forged Deerclops*).
- **Exit Gate:** Playtested solo & 2-player co-op loop feels genuinely addictive; only after passing this gate do we unlock custom `.scml` art in Phase 5.

### Phase 3: Multiplayer Netcode & Performance Hardening (Weeks 9–10)
**Goal:** Rock-solid 1–6 player co-op with zero desyncs or lag spikes.
- Convert high-frequency projectiles/tracers & floating damage numbers to **client-side cosmetic spawning** driven by lightweight server events.
- Implement **XP Gem Consolidation** (`MAX_GEMS = 100` auto-merge).
- Implement **Server-Authoritative 5-Second Auto-Pick Drafts** (players pick `[1]`/`[2]`/`[3]` within 5s with strict input priority over Pad hotkeys; if unpicked or AFK, server auto-selects 1 of the 3 choices randomly so co-op never pauses or stalls).
- Add **Ghost / Revive Beacon** co-op rescue mechanic (stand in downed ally's circle for 3s to revive; no Telltale Heart soft-locks).
- **Exit Gate:** 4-player stress test reaching Wave 10+ (300+ mobs) with stable server tick time (<15ms/frame).

### Phase 4: Modular Roster & Powerup Batch Expansion (Weeks 11–16)
**Goal:** Roll out content in focused, testable batches once the core loop is addictive:
- **Batch 1 (Already in Phase 1–2):** 4 Core Archetypes (*Wilson*, *Wigfrid/Wolfgang*, *Walter/Webber*, *Willow/Wanda*), 4 Weapons, **12 Launch Funny Powerups**.
- **Batch 2 (Physics & Co-op Chaos):** Ragdoll bowling/yeet powerups + DST Multiplayer Co-op Synergy items + next 5 DST characters.
- **Batch 3 (Economy, Cursed & Overclocks):** Cursed Boss Altar items, Crock-Forge Microwave duplication, Weapon Overclocks & Evolutions + next 5 DST characters.
- **Batch 4 (Full Roster & Starter Pack 2024–2027 Sidegrades):** Complete all 19 DST characters + Wonkey + all 16 Starter Pack 2024–2027 **Strict Sidegrade** variants + Meta-Progression (`Thulecite Crowns`).
- Optionally port the **5 DS Singleplayer DLC characters** (Walani, Wilbur, Woodlegs, Wheeler, Wilba) later as custom DST Outlander heroes.

### Phase 5: Art Polish, Audio, Balance & Workshop Launch (Weeks 17–20)
- Replace placeholder visuals with custom `.scml` → `.zip` animations for unique guns, bows, swords, staffs, shrines, and UI cards.
- Add crisp audio feedback (hitmarkers, crit chimes, level-up fanfare, Bastion under-attack alarm).
- Balance **Hazard Levels 1–4** and co-op enemy scaling (`1 + 0.55 * (players - 1)` HP, `+35%` spawn rate per extra player).
- Publish as **Beta Branch** on Steam Workshop first, gather telemetry/feedback, then push v1.0.

---

## 4. Core Gameplay & Economy Design Strategy

### 4.1 Solving the "Camping the Castle" Problem
A common pitfall in Castle Defense + Survivor hybrids is players sitting motionless behind walls letting turrets kill everything. Prevent this with **4 structural incentives**:
1. **Short Auto-Pickup Radius:** XP gems remain where mobs die; staying behind walls leaves XP uncollected until it decays or forces late risky runs.
2. **Shrines & Supply Pods Spawn Outside:** High-tier **Artifacts** and **Overclocks** cannot be bought at the Keep—players must leave the walls during Day/Dusk to charge Shrines and mine Nitra.
3. **Turrets Are Support, Not Solo Carries:** Turrets hold flanks and chip waves, but **Siege-Breaker Elites** deal bonus damage to structures and drop high-tier chests when intercepted outside the gate.
4. **Crock-Forge Economy:** Gold mined in Ring 1–2 duplicates artifacts and buys Weapon Upgrades/Turrets, directly rewarding map control.

### 4.2 Shared Co-op vs. Solo Economy
- **XP:** Shared team XP pool (every gem picked up feeds all players evenly, preventing "greedy speedster" griefing in co-op) OR shared global XP + individual bonus pickups from personal kills. **Recommended: Shared Team XP Pool** with slight per-player scaling so everyone hits Level-Up Drafts together at wave milestones, while individual kills still feed personal weapon mastery/active charges.
- **Gold & Nitra:** Shared **Bastion Treasury** for turrets/walls/repairs, plus individual **Reroll/Reforge tokens**.

### 4.3 Balance Guardrails
- **Damage Scaling Curve:** Keep multiplicative buckets distinct (`Base Damage × Attack Speed × Crit/Overcrit × Elemental/Vulnerability`) so builds feel explosive without overflowing server math.
- **Anti-Stall Failsafe:** If a wave stalls or a boss gets stuck on geometry, apply an automatic phase-blink / wall-breaker rush after 10 seconds of zero path progress.

---

## 5. Technical & Design Risk Register

| Risk | Severity | Mitigation |
| :--- | :--- | :--- |
| **Server Lag at 250+ Mobs** | High | Strip vanilla `Brain`; use 4-bucket staggered `horde_unit`; spatial hash grid; client-only projectile tracers; gem merging. |
| **Co-op Draft Desync / Griefing** | Medium | Server-authoritative 5-second auto-pick draft window (`[1]`/`[2]`/`[3]` or random fallback); zero server pauses. |
| **Character Scope Creep (19+5 chars)** | High | Build a data-driven `characters.lua` + `weapons.lua` framework first; launch Phase 1–2 with 4–6 iconic characters, then ship remaining roster in themed updates. |
| **Custom Art Bottleneck** | Medium | Reuse and tint/rescale DST's huge native art library (`anim/*.zip`) during gameplay tuning; commission/draw custom Spriter assets only for locked designs. |
| **Vanilla Mod Conflicts** | Medium | Explicitly mark total conversion incompatibility with standard survival overhaul mods in `modinfo.lua` and document recommended server setup. |
