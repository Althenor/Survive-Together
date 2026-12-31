# 06 — Spriter/KTEX Asset Pipeline & Starter Pack 2027 Prestige System

This document covers two key production pillars:
1. The exact **Art & Animation Pipeline** (native asset reuse vs. custom Spriter `.scml` → `.tex`/`.xml`/`.zip` compilation).
2. **Premium / Prestige Unlockables & *DST: Starter Pack 2027* Integration** (strictly compliant with Klei / Steam Workshop rules).

---

## Part 1: Spriter, `krane` & `ktech` Asset Workflow

### 1.1 Two-Stage Strategy (**LOCKED: Zero Custom `.scml` Art Until Phase 2 Is Fun**)
1. **Stage A (Phase 1 & Phase 2 — Mandatory Placeholder Lock):** Do **not** author or compile custom `.scml` art until the core Day-Prep / Night-Siege loop is playtested and genuinely fun. Reuse DST's built-in `.zip` animation banks via `AnimState` overrides:
   - Swords: `nightsword`, `glasscutter`, `spear_wathgrithr`, `batbat`
   - Bows/Slingshots: `slingshot`, `blowdart` (rescaled/tinted)
   - Guns: `winona_catapult` parts, `trinket_...` or rescaled `cane` + muzzle-flash FX (`explode_small`)
   - Magic: `firestaff`, `icestaff`, `orangestaff`, `yellowstaff`, `book_brimstone`
   - Tint & scale variants cleanly using `inst.AnimState:SetMultColour(r, g, b, a)` and `inst.Transform:SetScale(x, y, z)`.
2. **Stage B (Custom Production Art):** Author bespoke weapons, UI cards, turrets, and Prestige skins via the pipeline below.

### 1.2 Tooling Stack
- **BrashMonkey Spriter** (Pro or Mod-Tools bundled version): 2D cutout skeletal animation (`*.scml`).
- **Don't Starve Mod Tools** (Steam Tools library) **and/or Klei's Open-Source `ds_mod_tools` (`https://github.com/kleientertainment/ds_mod_tools.git`):**
  - Installing **Don't Starve Mod Tools** from Steam provides prebuilt Windows binaries (`scml.exe` / `autogen_anim`, texture packers) and the **Steam Workshop Uploader** for publishing later.
  - Cloning **`kleientertainment/ds_mod_tools.git`** gives the full C++ compiler source (`src/premake4.bat` → Visual Studio solution in `build/proj/` → `build/win32/`), ideal for inspecting exact `.bin`/`.tex` format specs or running automated CLI asset builds without Steam GUI wrappers.
- **`ktools` (`krane` + `ktech`)**: Open-source CLI tools widely used by DST modders:
  - **`krane`**: Unpacks existing Klei `anim.bin`/`build.bin` + `.tex` from `DontStarveTogether/data/anim/*.zip` into editable `.scml` + PNG folders (invaluable for matching Klei's exact character hand-pivot coordinates and `swap_object` symbol orientation!).
  - **`ktech`**: Converts `.png` ↔ `.tex` (KTEX DXT5/RGBA) and generates sprite atlases.

### 1.3 Step-by-Step Custom Weapon / Character Asset Pipeline

#### Unpacking a Klei Template (Recommended First Step)
1. Copy a reference animation archive (e.g., `swap_nightsword.zip` or `wilson.zip`) from DST's `data/anim/` into a scratch folder outside the mod.
2. Run `krane` to extract `.scml` + layer PNGs so you have exact bone pivots (`swap_object`, `arm_lower`, `hand`) and ground-shadow scale.

#### Authoring & Compiling Custom Assets
1. **Draw PNG Layers:** Export 32-bit RGBA PNGs with transparent padding; keep sprite parts named sequentially if animated (`blade_0.png`, `blade_1.png`, or static `swap_flintlock-0.png`).
2. **Spriter Setup (`.scml`):**
   - For held weapons: place artwork inside a folder/entity matching Klei's `swap_object` pivot so `owner.AnimState:OverrideSymbol("swap_object", "my_gun_build", "swap_my_gun")` aligns cleanly in every character's hand.
   - Keep bone/symbol names consistent across animations (`idle`, `run`, `atk`).
3. **Compile via Mod Tools / Compiler:**
   - Place `.scml` and PNG folders inside `<mod_root>/exported/<asset_name>/`.
   - Run Klei's Mod Tools autocompiler (`scml.exe` / Steam `Don't Starve Mod Tools` launch) — or CLI batch build — to emit `<mod_root>/anim/<asset_name>.zip` containing:
     - `anim.bin` (timelines & transforms)
     - `build.bin` (symbol lookup tables)
     - `atlas-0.tex` + `atlas-0.xml` (compressed texture atlas + UV coordinates)
4. **Inventory & UI Icons (`.tex` + `.xml`):**
   - Pack 64×64 PNG icons into a single atlas (`images/inventoryimages/bastion_icons.tex` + `bastion_icons.xml`) using `ktech` / TexturePacker/Klei atlas builder.
   - Register in `modmain.lua` via `RegisterInventoryItemAtlas("images/inventoryimages/bastion_icons.xml", "icon_name.tex")`.

---

## Part 2: Premium / Unlockable Characters & *Starter Pack 2027* Considerations

### 2.1 Critical Klei & Steam Workshop Compliance Rule
> [!CAUTION]
> **Never spoof or bypass `TheInventory:CheckOwnership` for official Klei paid DLC characters or official Klei skin IDs.**
> Unlocking paid Klei store items (like *Wanda*, *Wilson's Triumphant*, *Willow's Roseate*, or *Wigfrid's Winged Victory*) for accounts that did not purchase them violates Klei's modding rules and will get a mod removed from the Steam Workshop.

### 2.2 The Workshop-Safe Dual-Track "Prestige Variant" Architecture
You **can** safely support **DST: Starter Pack 2027** as a highlight feature using a **Dual-Track Unlock System**:

1. **Track A — Official Entitlement Bonus (Cosmetic + Instant Prestige Access):**
   - Legally query `TheInventory:CheckOwnership(official_item_id)` on the client/server (or read equipped lobby skin via `skinner`).
   - If the player **legitimately owns** *Wanda*, *Wilson's Triumphant*, *Willow's Roseate*, or *Wigfrid's Winged Victory* from **Starter Pack 2027** (or individually), they **immediately unlock** the matching **Prestige Variant Loadout** in *Bastion Survivors* on Day 1 with full official Klei skin visuals!
2. **Track B — In-Mod Meta-Progression Unlock (Fair Play for Everyone):**
   - Players who do *not* own the Starter Pack 2027 skins can still earn the **mechanical Prestige Variants** (with **mod-custom** `bastion_prestige_*` custom-drawn/recolored builds, never using Klei's locked skin IDs!) by completing in-mod challenges (e.g., *Clear Hazard 2*, *Deal 100k Fire Damage*, *Survive Night 3 with Zero Wall Losses*) and spending **Thulecite Crowns**.
   - **Result:** Zero pay-to-win complaints, 100% Klei-policy compliant, and *Starter Pack 2027* owners get instant prestige bragging rights + seamless skin synergy!

```lua
-- Compliant Prestige Eligibility Check (scripts/defs/prestige.lua)
function CanUsePrestigeVariant(player, variant_def)
    -- 1. Check in-mod persistent progression unlock
    if HasModAchievementUnlock(player.userid, variant_def.mod_unlock_id) then
        return true, "mod_unlocked"
    end
    -- 2. Read-only check for legitimate Klei Starter Pack / Skin ownership
    -- (Never overwrite or force true for official Klei keys!)
    if variant_def.klei_ownership_key and TheInventory:CheckOwnership(variant_def.klei_ownership_key) then
        return true, "klei_owned"
    end
    return false, "locked"
end
```

---

## Part 3: *Starter Pack 2024 – 2027* Premium Heroes & Prestige Loadouts

All four DST Starter Packs (**2024**, **2025**, **2026**, and **2027**) are supported via the Workshop-compliant Dual-Track system (`scripts/defs/prestige.lua`):
- **Anti-P2W Strict Sidegrade Rule:** Every Starter Pack Prestige Variant is strictly a **Sidegrade** (alternate starting weapon/playstyle + explicit stat trade-off such as `-15% Max HP`, `-10% Move Speed`, or `-15% Attack Speed`), never flat power creep.
- **Premium Heroes (DLC Unlocks):** **Wurt** (2024), **Wanda** (2025 & 2027), and **Wortox** (2026) receive balanced Sidegrade Prestige baselines (`ResolveEquippedPrestige` checks `skinner` / prefab natively).
- **16 Prestige Skin Variants (4 per Starter Pack):** Wearing an owned Starter Pack skin grants instant Sidegrade access; non-owners unlock the matching mechanical variant (using mod-custom visuals) via fast in-mod challenges (1–2 runs).

---

### 3.1 *Starter Pack 2024* (Hero: **Wurt, the Half-Pint**)
*(Pack also includes Pastoral Chest, Narwalrus Chester, and Yawny Jammies Ensemble.)*

| Hero / Skin Variant | Klei Skin Key | Starting Weapon (*4 Schools*) | Passive Twist | Active / Relic Twist |
| :--- | :--- | :--- | :--- | :--- |
| **Wurt, the Half-Pint** *(Premium Hero)* | `wurt_none` | **Royal Merm Trident-Blade** (*Sword*) | **Merm Guard** + Marsh Turf (`+25%` Atk Spd, `+15%` Might) | **Call of the Merm King** + **Crown of the Marsh** |
| **Wilson — Verdant** (*Botanical Gunner*) | `wilson_nature` | **Thorn-Vine Longbow** (*Bow*) · *Alt:* Sap-Blaster (*Gun*) | Beard tiers sprout **Bramble Turret Vines** (`+15%` Luck, `+10%` Might) | **Verdant Transmute** (grows temporary healing bushes in Ring 0) |
| **Willow — Swashbuckler** (*Broadside Pyromancer*) | `willow_pirate` | **Dragonsbreath Flintlock** (*Gun*) · *Alt:* Cutlass (*Sword*) | `+15%` Attack Speed & `+25%` Knockback; burning foes drop extra Gold | **Pirate Bernie Broadside** (Bernie fires flaming cannonballs) |
| **Wolfgang — Gladiator** (*Forge Pit Champion*) | `wolfgang_gladiator` | **Gladiator's Arena Greatsword** (*Sword*) | `+20%` Might & `+35%` Knockback; crowd-kills grant Arena Roar Armor | **Colosseum Slam** (draws & crushes enemies inside Ring 0 gates) |
| **WX-78 — Moonbound** (*Lunar Circuit Overlord*) | `wx78_lunar` | **Lunar Prism Arc-Staff** (*Magic*) · *Alt:* Moon-Glass Rifle (*Gun*) | `+12%` Crit Chance, `+20%` Magic Damage; circuits gain Lunar Overcrit arcs | **Celestial Overload** (fires orbiting moon-glass shards) |

---

### 3.2 *Starter Pack 2025* (Hero: **Wanda, the Timekeeper**)
*(Pack also includes Fanged Firepit, Catcoon Carryall, and Sleepytime Ensemble.)*

| Hero / Skin Variant | Klei Skin Key | Starting Weapon (*4 Schools*) | Passive Twist | Active / Relic Twist |
| :--- | :--- | :--- | :--- | :--- |
| **Wanda, the Timekeeper** *(Premium Hero)* | `wanda_none` | **Alarming Clock-Whip Sword** (*Sword/Magic*) · *Alt:* Chrono-Revolver (*Gun*) | **Age & Timeline Scaling** (`+15%` Crit, `+15%` Atk Spd) | **Backstep & Bastion Rewind** + **Second Chance Watch** |
| **Wilson — Swashbuckler** (*Powder-Mage Corsair*) | `wilson_pirate` | **Corsair's Flintlock Repeater** (*Gun*) · *Alt:* Sabre (*Sword*) | `+20%` Gun Damage & `+20%` Luck; beard stores bonus Powder charges | **Plunder Supply** (spawns Gold & Nitra bursts on cooldown) |
| **Wendy — Triumphant** (*Shadow-Sister Medium*) | `wendy_shadow` | **Nightmare Lament Staff** (*Magic*) · *Alt:* Shadow Scythe (*Sword*) | **Triumphant Abigail** pulses Shadow Chill (`+20%` Magic, `+10%` Crit) | **Umbral Haunt** (Abigail splits into twin shadow apparitions) |
| **Winona — Victorian** (*Clockwork Artificer*) | `winona_victorian` | **Brass-Chambered Rivet Rifle** (*Gun*) | `+18%` Gun Dmg, `+12%` Atk Spd; *Thronefall* Towers gain brass armor | **Steam-Powered Field Turret** (fires piercing clockwork bolts) |
| **Maxwell — Snowfallen** (*Frost-Throne Sovereign*) | `waxwell_ice` | **Glacial Codex Staff** (*Magic*) · *Alt:* Ice-Shard Bow (*Bow*) | `+35%` Crit Damage & `+20%` Magic; Shadow Duelists chill on hit | **Permafrost Prison** (freezes ringed enemies for `+50%` shatter dmg) |

---

### 3.3 *Starter Pack 2026* (Hero: **Wortox, the Soul Starved**)
*(Pack also includes Baroque Birdcage, Terracotta Cooking Pot, and Yawny Jammies Ensemble.)*

| Hero / Skin Variant | Klei Skin Key | Starting Weapon (*4 Schools*) | Passive Twist | Active / Relic Twist |
| :--- | :--- | :--- | :--- | :--- |
| **Wortox, the Soul Starved** *(Premium Hero)* | `wortox_none` | **Soul-Harvest Lantern / Twin Daggers** (*Magic/Sword*) | **Soul Harvester** (`+12%` Crit, `+10%` Might + Soul stacks) | **Soul Hop** (blink + AoE heal/damage) + **Imp's Soul Pouch** |
| **Wilson — Survivor** (*Grizzled Scrap-Ranger*) | `wilson_survivor` | **Makeshift Scrap Longbow** (*Bow*) · *Alt:* Pipe-Rifle (*Gun*) | `+12%` Might & `+20%` Knockback; gains bonus Armor while outside Ring 0 | **Field Scavenge** (extracts Nitra & Gold from broken rocks) |
| **Wendy — Roseate** (*Crimson Thorn-Haunt*) | `wendy_rose` | **Rose-Thorn Whisper Bow** (*Bow*) · *Alt:* Briar Blade (*Sword*) | **Roseate Abigail** applies Bleed inside aura (`+15%` Crit, `+18%` Bow) | **Thorny Embrace** (Abigail roots Siege mobs around Gates) |
| **Webber — Farmspider** (*Harvest Swarm-Archer*) | `webber_boy` | **Pitchfork-String Web Bow** (*Bow*) | `+15%` Atk Spd, `+15%` Luck; spiders guard *Thronefall* Economy farms | **Barn-Raising Brood** (spiders temporarily repair damaged Pads) |
| **Warly — Snowfallen** (*Cryo-Gourmet Duelist*) | `warly_ice` | **Frosted Cleaver-Skewer** (*Sword*) · *Alt:* Ice-Pepper Gun (*Gun*) | `+18%` Sword Dmg, `+25%` Crit Dmg; Field Dishes chill attackers | **Chilled Banquet** (drops cooling zone slowing Night Siege packs) |

---

### 3.4 *Starter Pack 2027* (Hero: **Wanda, the Timekeeper** + 4 Prestige Variants)
*(Pack also includes Porcelain Ice Box, Charmed Heatstone, and Sleepytime Ensemble.)*

### 1. Wanda, the Timekeeper *(Starter Pack 2025 & 2027 Hero — Unlockable / Premium)*
- **Theme:** Temporal Executioner — bends cooldowns, Overcrit windows, and Bastion rewind protection.
- **Unlock Condition:** Own **Wanda** officially via Klei/Starter Pack 2027, *OR* complete *"Beat Cycle 3 under 14:30"* for her custom **Bastion Chrono-Adept** variant (if permitted as custom hero) — note: for official `wanda` prefab selection, DST natively enforces ownership in the character select screen, which you respect natively.
- **Starting Weapon:** **Alarming Clock-Whip Sword** (*Sword / Magic*)
  - Auto-sweeps a sweeping temporal chain-blade; hits at the outer `30%` tip range (**Sweetspot**) automatically **+1 Overcrit Tier** and slice through armor.
  - *Lv 12 Overclocks:* **Paradox Pendulum** (swings twice in opposite arcs) / **Second-Hand Reap** (kills reduce all active cooldowns by `0.15s`).
  - *Alt Class Mod Kit:* **Chrono-Revolver** (*Gun* — fires 6 rapid time-frozen rounds that detonate simultaneously after `1.5s`).
- **Initial Passive — *Ageless Timeline*:**
  - Uses **Age (20–80)** instead of standard HP.
  - *Young (20–35):* `+20% Move Speed`, `+15% Cooldown Reduction`.
  - *Middle (36–60):* Balanced baseline.
  - *Old (61–80):* `+65% Shadow/Magic & Sword Damage`, `+25% Crit Chance` (high-risk glass cannon).
- **Initial Active — *Backstep & Bastion Rewind* (`20s CD`):**
  - Rewinds Wanda's position and restores Age lost in the last `4s`; if triggered inside Ring 0, also **rewinds 50% of damage the Bastion Core took in the last 3s**!
- **Starting Item:** **Second Chance Pocket Watch** — Automatically revives the first downed co-op ally nearby (or prevents lethal Age hit once per Cycle) and provides `-15%` global weapon cooldowns.

---

### 2. Wilson — *Triumphant Prestige Variant* ("The Shadow-Alchemist")
- **Theme:** Wilson succumbed to Maxwell's Shadow Throne aesthetic—shifts Wilson from balanced alchemist into a **Shadow-Gun & Dark-Magic** hybrid.
- **Starter Pack Sync:** Instant unlock if owning **Wilson's Triumphant** skin set; otherwise unlockable via *Clear Night 3 using 2+ Magic weapons* (uses custom dark-coat mod skin).
- **Starting Weapon:** **Shadow-Bore Duelist Rifle** (*Gun / Magic*)
  - Fires piercing nightmare-infused rounds; every 5th shot conjures a **Shadow Tendril** erupting under the target that roots Elites for `1.5s`.
  - *Lv 12 Overclocks:* **Throne-Forged Barrel** (bullets split into 2 shadow bolts on Overcrit) / **Sanity Siphon** (crits restore skill charge).
- **Initial Passive — *Dark Experimentation*:**
  - Beard stages now stack **Shadow Resonance** (`+12% Magic & Gun Damage`, `+8% Crit Chance` per tier, up to Tier 3), at the cost of `-10%` Max HP.
- **Initial Active — *Transmute Nightmare* (`35s CD`):**
  - Detonates all nearby dropped XP shards/shadow orbs in a `12`-unit blast (`+300%` Magic damage, pulls remaining loot inward) without losing XP value.
- **Starting Item:** **Triumphant Throne Monocle** — Weapon evolutions require 1 fewer level (`Lv 9` instead of `Lv 10`) and reveal hidden Elite spawn vectors early.

---

### 3. Willow — *Roseate Prestige Variant* ("The Crimson Thorn-Pyromancer")
- **Theme:** Gothic thorn-and-rose fire—blends **Fire Magic + Thorn-Bow/Whip** bleed synergies instead of pure Bernie tanking.
- **Starter Pack Sync:** Instant unlock if owning **Willow's Roseate** skin set; otherwise unlockable via *Ignite 5,000 enemies in total runs* (uses custom crimson-petal mod skin).
- **Starting Weapon:** **Roseate Ember-Bow** (*Bow / Magic*)
  - Fires flaming thorn-arrows that **Pierce 3 targets** and apply both **Burn** and **Bleed**; enemies afflicted with both take `+30%` Crit Damage.
  - *Lv 12 Overclocks:* **Briar Wildfire** (arrows bloom into spinning rose-blade rings on final hit) / **Cinder Petals** (fires 5-arrow fan).
- **Initial Passive — *Ashen Bloom*:**
  - Walking leaves a trail of **Crimson Rose Embers** that burn and slow (`-25%` move speed) pursuing hordes; Crit hits extend active Burn duration indefinitely.
- **Initial Active — *Roseate Bernie & Petal Nova* (`32s CD`):**
  - Summons **Roseate Bernie** who radiates a `10`-unit ring of razor petals + fireballs, pulling aggro off damaged Bastion gates.
- **Starting Item:** **Charmed Rose Lighter** *(Starter Pack nod!)* — Emits warm light during Night Sieges, grants `+20%` Burn Tick Speed, and heals `1 HP` whenever 15 burning enemies die.

---

### 4. Wigfrid — *Winged Victory Prestige Variant* ("The Celestial Valkyrie")
- **Theme:** Gleaming winged-helm paladin—shifts Wigfrid from grounded vanguard into a **Radiant Spear-Sword & Orbital-Light** juggernaut.
- **Starter Pack Sync:** Instant unlock if owning **Wigfrid's Winged Victory** skin set; otherwise unlockable via *Win a run with Bastion Core > 80% HP* (uses custom golden-feather mod skin).
- **Starting Weapon:** **Winged Victory Solar Halberd** (*Sword*)
  - Long-reach golden arc cleave that fires a forward **Radiant Shockwave Lance** (`Range 14`) on every 3rd swing, piercing entire lanes toward the Bastion gates.
  - *Lv 12 Overclocks:* **Seraphic Whirl** (360° golden wings cleave + projectile deflect) / **Judgement Bolt** (sweetspot hits call a lightning-light beam from above).
- **Initial Passive — *Valkyrie's Ascent*:**
  - `+15% Move Speed` (wings hover above mud/web slows) and **+1 Orbital Light-Blade** permanently circling her per 250 kills (max 4).
- **Initial Active — *Celestial Descent* (`22s CD`):**
  - Vaults high into the air (brief invulnerability) and crashes down at cursor/target gate, dealing massive radiant AoE damage, knocking back all Siege units, and granting a `+25%` Damage Shield to nearby allies & Turrets for `8s`.
- **Starting Item:** **Winged Victory Crest** — Grants `+20%` Bastion Turret Fire Rate while Wigfrid stands in Ring 0 and boosts team Overcrit Damage by `+25%`.

---

### Optional Bonus Tie-Ins from *Starter Pack 2027*
If you want to acknowledge the rest of the bundle cleanly:
- **Woodie's Moonbound Skin (`woodie_lunar` — "Lunar Pack-Leader"):** `+15%` Might & `+25%` Knockback; Were-forms unleash **Moon-Glass Bow/Sword lunar shards** on attacks.
- **Cosmetic Bastion Skins:** *Porcelain Ice Box* (2027), *Charmed Heatstone* (2027), *Baroque Birdcage* & *Terracotta Cooking Pot* (2026), *Fanged Firepit* (2025), and *Pastoral Chest* & *Narwalrus Chester* (2024) map cleanly onto Ring 0 Keep props and Chester Vacuum skins.
