# Don't Starve Together: Survive Together — Total Conversion Design & Technical Bible

> **Locked Target:** **Don't Starve Together** (`app/322330`), built for **2–6 player co-op horde defense** (and fully playable solo via local host). Combines **Vampire Survivors / Diablo 2 Survivors** auto-combat hordes, **Deep Rock Galactic: Survivor** mining & weapon overclocks, **Megabonk** unhinged funny powerups, physics & overcrit scaling, and **Thronefall** socketed tower/economy defense.

> **Documents 01 to 08 were written before the playtests.** Many of their ideas have changed since, such as all weapons firing at once. The [conflict tracker](../conflict-tracker.md) and the [balance review](../Testing/v0.1.0/P0/review/README.md) say what counts today.

---

## Documents in This Suite

1. **[01 — Technical Architecture](01-technical-architecture.md)**
   - Platform recommendation (**Don't Starve Together** vs. singleplayer **Don't Starve**)
   - Mod file structure (`modinfo.lua`, `modmain.lua`, `modworldgenmain.lua`, components, prefabs, widgets)
   - Stripping/repurposing vanilla survival systems (Hunger, Sanity, Crafting, Respawns)
   - Core engine systems: Auto-Attacker & Weapon Slots, Overcrit & Proc Coefficient Math, Bastion & Turret Hardpoints, Mining/Shrine Map Loop
   - **Critical Performance Architecture** for 250–400+ mob hordes in Klei's Lua/C++ engine (Spatial Grid, Brain-stripping, Entity Pooling, XP Gem Consolidation)
   - Multiplayer synchronization (`net_*` vars, RPC validation, co-op draft UX) and Spriter/KTEX asset pipeline

2. **[02 — Development Strategy & Roadmap](02-development-strategy.md)**
   - Locked Scope Guardrails (Zero `.scml` art until Phase 2 fun gate, No tilemap terrain carving, Calm Day Prep → Night Siege, 4 Core Archetypes + Batch 1 Launch)
   - **5 High-Impact Enhancements:** Deterministic Static Map Layout, `bastion_state` netvars, Client Floating Overcrit/Hit-Flash Juice, Standalone `tests/` Lua Balance Suite, and 4-Button Thronefall Build Wheel
   - Phased production plan (Phases 0–5), Modular Content Batches 1–4, economy balancing, and risk mitigation

3. **[03 — Character Loadouts, Initial Skills, Weapons & Items](../Backlog/03-character-loadouts-and-weapons.md)**
   - Complete **4-Pillar Weapon Matrix** (**Swords**, **Bows**, **Guns**, **Magic**) with auto-attack mechanics, evolutions, and Overclocks
   - Exhaustive starting kits (**Starting Weapon**, **Alternate Class Mod Weapons**, **Passive Skill**, **Active/Signature Skill**, and **Starting Relic/Item**) for:
     - **All 19 Core DST Survivors** + **Wonkey**
     - **All 5 Singleplayer DS DLC-Exclusive Survivors** (*Shipwrecked* & *Hamlet*, for DS builds or DST ports)
   - Shared **Castle Defense Structures**, **Tomes**, and **Megabonk/DRG-Style Artifacts**

4. **[04 — Exact XP, Damage, Overcrit & Economy Formulas](04-math-xp-and-combat-formulas.md)**
   - Level-up XP curve, co-op XP pooling, and `MAX_GEMS = 100` consolidation algorithm
   - Multiplicative damage buckets, armor mitigation, **Overcrit tier math**, **Proc Coefficient cascade cap (`MAX_PROC_DEPTH = 2`)**, and kinetic knockback formulas
   - Target DPS vs. Enemy EHP scaling from `0:00` to `20:00`

5. **[05 — Wave Director, Spawn Tables & Castle Siege Pacing](05-wave-director-and-spawn-tables.md)**
   - Enemy target-priority taxonomy (`HUNTER`, `SIEGER`, `ARTILLERY`, `DISRUPTOR`)
   - Minute-by-minute **Cycle 1–4 (Waves 1–12) + Endless Mode** spawn tables, Elite ambushes, and Siege Bosses
   - Map objective cadence (Gold/Nitra veins, Charge Shrines, Crock-Forge, Supply Pods)

6. **[06 — Spriter/KTEX Asset Pipeline & Starter Pack 2024–2027 Prestige System](../Backlog/06-asset-pipeline-and-prestige-unlocks.md)** (frozen; no skin gives stats in the build)
   - Step-by-step **Spriter (`.scml`) → `krane` / `scml.exe` → `ktech` (`.tex`/`.xml`) → `anim/*.zip`** workflow (plus `kleientertainment/ds_mod_tools`)
   - Workshop-compliant **Dual-Track Prestige System** integrating **DST: Starter Packs 2024, 2025, 2026, and 2027** (**Wurt**, **Wanda**, **Wortox**, plus all **16 Character Skin Prestige Variants**) without violating Klei's `TheInventory:CheckOwnership` rules

7. **[07 — Thronefall-Inspired Bastion & Tower Defense Architecture](07-thronefall-bastion-system.md)**
   - Predefined **Socketed Build Pads** (`CITADEL`, `GATE`, `WALL`, `TOWER`, `BARRACKS`, `ECONOMY`) with stand-on-pad Coin construction
   - **Thronefall Economy-vs-Defense Loop:** Houses, Farms, & Mines yield Gold at Dawn *only if they survive Night*; destroyed structures auto-rebuild for free at Dawn
   - **Branching Tower Specs** (Bow Ballista, Gun Bombard, Magic Moon Pylon, Sword Saw-Keep), **Rallyable Barracks Squads**, **Fortress Perks**, **Wave-Direction Preview Arrows**, and **War Gong early-wave Gold bonus**

8. **[08 — Megabonk-Style Funny Powerups & DST Multiplayer Co-op Systems](../Backlog/08-megabonk-powerups-and-coop.md)**
   - **68 Stackable, Humorous Powerups & Artifacts** across 7 categories (Ragdoll Yeet Physics, Overcrit Gambling, Elemental Procs, Bastion Greed, Kiting Utility, Cursed Boss Items, and Co-op Synergies)
   - **DST Co-op Architecture:** Role synergy, Revive Beacons + shockwaves, shared XP / personal Draft rolls, and Tactical Ping Wheel

9. **[09 — Rarity](09-rarity.md)**
   - Common, rare and unique, each with its own chance, and stacking that pays off in the long run. Epic, for the characters' traits; epic cards are a proposal on the [rarity page](../Testing/v0.1.0/P0/review/rarity.md#proposal-epic-cards)

10. **[10 — Skill ideas](10-skill-ideas.md)** (first eight built, the rest a proposal)
   - New skills per weapon type and character, fortress upgrades, and uses for unique materials

11. **[11 — Damage types and effects](11-damage-types-and-effects.md)** (proposal)
   - Five types of damage with resistances, and one set of rules for burning and knockback

12. **[12 — Marksmen](12-marksmen.md)** (Crossbow and Winona built, the rest a proposal)
   - The crossbow against bosses, Winona, ideas for her own cards, and a scoped Flintlock as the first epic card

13. **[13 — Team size and the long run](13-team-and-long-run.md)** (proposal)
   - How waves grow with the number of players, and more health for players and fortress with every beaten boss

14. **[14 — First epic cards](14-first-epic-cards.md)** (proposal)
   - One for each character, with numbers and drawings

---

## Core Design Pillars at a Glance

| Pillar | Inspiration | Implementation in Don't Starve |
| :--- | :--- | :--- |
| **Auto-Horde Combat** | *Vampire Survivors*, *Diablo 2 Survivors* | 4–6 auto-firing weapon slots per survivor, XP gem drops, chest evolutions, escalating wave director |
| **Castle Defense** | **Thronefall**, **Castle Story** | Pre-built starter Keep (Gates, Walls, Watchtowers) + expandable socketed Build Pads, calm Day prep outside Ring-0 Sanctuary, Night Siege waves, & free Dawn rebuilds |
| **Mining & Overclocks** | *DRG: Survivor* | Minable Gold/Nitra veins (no true destructible terrain—only Gates/Walls/Towers break), Supply Pods, Lv 6/12/18 Weapon Overclocks |
| **Chaos Physics & Shrines** | *Megabonk* | Heavy knockback impulses, **Overcrit (>100% crit tiering)**, **Proc Coefficients**, 4 modular batches of funny DST powerups, Shrines & Crock-Forges |
| **4 Combat Schools** | User Specification | **Swords** (cleaves/dashes/parries), **Bows** (pierce/ricochet/volleys), **Guns** (flintlocks/shotguns/gatlings), **Magic** (staves/tomes/summons/rituals) |
