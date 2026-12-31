-- scripts/defs/prestige.lua
-- Starter Pack 2024, 2025, 2026, and 2027 Premium Heroes & STRICT SIDEGRADE Prestige Variants.
-- Workshop-Compliant & Anti-P2W:
--   1. Never spoofs official Klei ownership checks.
--   2. Every Starter Pack skin variant is a strict SIDEGRADE (distinct weapon/playstyle + explicit trade-off),
--      never raw pay-to-win power creep.

local PRESTIGE_HEROES = {
    wurt = {
        pack_years = { 2024 },
        title = "Wurt, the Half-Pint",
        starter_weapon = "iron_broadsword",
        sidegrade_note = "+15% Attack Speed, -10% Max HP",
        bonuses = { attack_speed_bonus = 0.15, max_hp_mult = 0.90 },
    },
    wanda = {
        pack_years = { 2025, 2027 },
        title = "Wanda, the Timekeeper",
        starter_weapon = "ember_staff",
        sidegrade_note = "+15% Crit Chance, -15% Max HP",
        bonuses = { crit_chance = 0.15, max_hp_mult = 0.85 },
    },
    wortox = {
        pack_years = { 2026 },
        title = "Wortox, the Soul Starved",
        starter_weapon = "ember_staff",
        sidegrade_note = "+12% Move Speed & +10% Crit, -15% Max HP",
        bonuses = { move_speed_mult = 1.12, crit_chance = 0.10, max_hp_mult = 0.85 },
    },
}

local PRESTIGE_VARIANTS = {
    -- Starter Pack 2024 (Strict Sidegrades)
    wilson_verdant = {
        pack_year = 2024,
        base_prefab = "wilson",
        klei_skin_key = "wilson_nature",
        mod_unlock_id = "unlock_prestige_wilson_verdant",
        title = "Botanical Ranger",
        starter_weapon = "hunters_longbow",
        sidegrade_note = "+18% Bow Dmg & +15% Luck | -12% Max HP",
        bonuses = { school_bow = 0.18, luck_bonus = 0.15, max_hp_mult = 0.88 },
    },
    willow_swashbuckler = {
        pack_year = 2024,
        base_prefab = "willow",
        klei_skin_key = "willow_pirate",
        mod_unlock_id = "unlock_prestige_willow_swashbuckler",
        title = "Broadside Pyromancer",
        starter_weapon = "flintlock_repeater",
        sidegrade_note = "+20% Gun Dmg & +25% Knockback | -10% Move Speed",
        bonuses = { school_gun = 0.20, knockback_bonus = 0.25, move_speed_mult = 0.90 },
    },
    wolfgang_gladiator = {
        pack_year = 2024,
        base_prefab = "wolfgang",
        klei_skin_key = "wolfgang_gladiator",
        mod_unlock_id = "unlock_prestige_wolfgang_gladiator",
        title = "Forge Pit Champion",
        starter_weapon = "iron_broadsword",
        sidegrade_note = "+25% Sword Dmg & +35% Knockback | -15% Attack Speed",
        bonuses = { school_sword = 0.25, knockback_bonus = 0.35, attack_speed_bonus = -0.15 },
    },
    wx78_moonbound = {
        pack_year = 2024,
        base_prefab = "wx78",
        klei_skin_key = "wx78_lunar",
        mod_unlock_id = "unlock_prestige_wx78_moonbound",
        title = "Lunar Circuit Overlord",
        starter_weapon = "ember_staff",
        sidegrade_note = "+22% Magic Dmg & +10% Crit | -15% Max HP",
        bonuses = { school_magic = 0.22, crit_chance = 0.10, max_hp_mult = 0.85 },
    },

    -- Starter Pack 2025 (Strict Sidegrades)
    wilson_swashbuckler = {
        pack_year = 2025,
        base_prefab = "wilson",
        klei_skin_key = "wilson_pirate",
        mod_unlock_id = "unlock_prestige_wilson_swashbuckler",
        title = "Powder-Mage Corsair",
        starter_weapon = "flintlock_repeater",
        sidegrade_note = "+22% Gun Dmg & +20% Luck | -15% Might on non-Guns",
        bonuses = { school_gun = 0.22, luck_bonus = 0.20, might_bonus = -0.10 },
    },
    wendy_triumphant = {
        pack_year = 2025,
        base_prefab = "wendy",
        klei_skin_key = "wendy_shadow",
        mod_unlock_id = "unlock_prestige_wendy_triumphant",
        title = "Shadow-Sister Medium",
        starter_weapon = "ember_staff",
        sidegrade_note = "+25% Magic Dmg & +10% Crit | -20% Max HP",
        bonuses = { school_magic = 0.25, crit_chance = 0.10, max_hp_mult = 0.80 },
    },
    winona_victorian = {
        pack_year = 2025,
        base_prefab = "winona",
        klei_skin_key = "winona_victorian",
        mod_unlock_id = "unlock_prestige_winona_victorian",
        title = "Clockwork Artificer",
        starter_weapon = "flintlock_repeater",
        sidegrade_note = "+20% Gun Dmg & +15% Attack Speed | -12% Move Speed",
        bonuses = { school_gun = 0.20, attack_speed_bonus = 0.15, move_speed_mult = 0.88 },
    },
    maxwell_snowfallen = {
        pack_year = 2025,
        base_prefab = "waxwell",
        klei_skin_key = "waxwell_ice",
        mod_unlock_id = "unlock_prestige_maxwell_snowfallen",
        title = "Frost-Throne Sovereign",
        starter_weapon = "ember_staff",
        sidegrade_note = "+40% Crit Damage & +15% Magic | -15% Attack Speed",
        bonuses = { crit_damage_bonus = 0.40, school_magic = 0.15, attack_speed_bonus = -0.15 },
    },

    -- Starter Pack 2026 (Strict Sidegrades)
    wilson_survivor = {
        pack_year = 2026,
        base_prefab = "wilson",
        klei_skin_key = "wilson_survivor",
        mod_unlock_id = "unlock_prestige_wilson_survivor",
        title = "Grizzled Scrap-Ranger",
        starter_weapon = "hunters_longbow",
        sidegrade_note = "+20% Max HP & +25% Knockback | -12% Crit Chance",
        bonuses = { max_hp_mult = 1.20, knockback_bonus = 0.25, crit_chance = -0.10 },
    },
    wendy_roseate = {
        pack_year = 2026,
        base_prefab = "wendy",
        klei_skin_key = "wendy_rose",
        mod_unlock_id = "unlock_prestige_wendy_roseate",
        title = "Crimson Thorn-Haunt",
        starter_weapon = "hunters_longbow",
        sidegrade_note = "+18% Crit Chance & +15% Bow | -15% Base Might",
        bonuses = { crit_chance = 0.18, school_bow = 0.15, might_bonus = -0.12 },
    },
    webber_farmspider = {
        pack_year = 2026,
        base_prefab = "webber",
        klei_skin_key = "webber_boy",
        mod_unlock_id = "unlock_prestige_webber_farmspider",
        title = "Harvest Swarm-Archer",
        starter_weapon = "hunters_longbow",
        sidegrade_note = "+20% Attack Speed & +15% Luck | -15% Knockback & -10% HP",
        bonuses = { attack_speed_bonus = 0.20, luck_bonus = 0.15, knockback_bonus = -0.15, max_hp_mult = 0.90 },
    },
    warly_snowfallen = {
        pack_year = 2026,
        base_prefab = "warly",
        klei_skin_key = "warly_ice",
        mod_unlock_id = "unlock_prestige_warly_snowfallen",
        title = "Cryo-Gourmet Duelist",
        starter_weapon = "iron_broadsword",
        sidegrade_note = "+22% Sword Dmg & +25% Crit Dmg | -10% Move Speed",
        bonuses = { school_sword = 0.22, crit_damage_bonus = 0.25, move_speed_mult = 0.90 },
    },

    -- Starter Pack 2027 (Strict Sidegrades)
    wilson_triumphant = {
        pack_year = 2027,
        base_prefab = "wilson",
        klei_skin_key = "wilson_shadow",
        mod_unlock_id = "unlock_prestige_wilson_triumphant",
        title = "Shadow-Alchemist",
        starter_weapon = "flintlock_repeater",
        sidegrade_note = "+15% Gun/Magic Dmg & +12% Crit | -20% Max HP",
        bonuses = { school_gun = 0.15, school_magic = 0.15, crit_chance = 0.12, max_hp_mult = 0.80 },
    },
    willow_roseate = {
        pack_year = 2027,
        base_prefab = "willow",
        klei_skin_key = "willow_rose",
        mod_unlock_id = "unlock_prestige_willow_roseate",
        title = "Crimson Thorn-Pyromancer",
        starter_weapon = "hunters_longbow",
        sidegrade_note = "+30% Crit Dmg & +15% Bow/Magic | -15% Attack Speed",
        bonuses = { crit_damage_bonus = 0.30, school_bow = 0.15, school_magic = 0.15, attack_speed_bonus = -0.15 },
    },
    wigfrid_winged_victory = {
        pack_year = 2027,
        base_prefab = "wathgrithr",
        klei_skin_key = "wathgrithr_valkyrie",
        mod_unlock_id = "unlock_prestige_wigfrid_winged_victory",
        title = "Celestial Valkyrie",
        starter_weapon = "iron_broadsword",
        sidegrade_note = "+25% Sword Dmg & +12% Move Speed | -20% Max HP",
        bonuses = { school_sword = 0.25, move_speed_mult = 1.12, max_hp_mult = 0.80 },
    },
    woodie_moonbound = {
        pack_year = 2027,
        base_prefab = "woodie",
        klei_skin_key = "woodie_lunar",
        mod_unlock_id = "unlock_prestige_woodie_moonbound",
        title = "Lunar Pack-Leader",
        starter_weapon = "iron_broadsword",
        sidegrade_note = "+20% Might & +30% Knockback | -15% Attack Speed",
        bonuses = { might_bonus = 0.20, knockback_bonus = 0.30, attack_speed_bonus = -0.15 },
    },
}

local BY_KLEI_SKIN = {}
for id, def in pairs(PRESTIGE_VARIANTS) do
    def.id = id
    if def.klei_skin_key then
        BY_KLEI_SKIN[def.klei_skin_key] = def
    end
end

local function ApplyPrestigeBonuses(player, bonuses)
    local proc = player.components.proc_engine
    if proc == nil or bonuses == nil then return end

    proc.might_bonus = proc.might_bonus + (bonuses.might_bonus or 0)
    proc.crit_chance = math.max(0, proc.crit_chance + (bonuses.crit_chance or 0))
    proc.crit_damage_bonus = math.max(0.25, proc.crit_damage_bonus + (bonuses.crit_damage_bonus or 0))
    proc.attack_speed_bonus = math.max(-0.5, proc.attack_speed_bonus + (bonuses.attack_speed_bonus or 0))
    proc.knockback_bonus = math.max(-0.5, proc.knockback_bonus + (bonuses.knockback_bonus or 0))
    proc.luck_bonus = proc.luck_bonus + (bonuses.luck_bonus or 0)

    proc.school_bonus.Sword = proc.school_bonus.Sword + (bonuses.school_sword or 0)
    proc.school_bonus.Bow   = proc.school_bonus.Bow   + (bonuses.school_bow or 0)
    proc.school_bonus.Gun   = proc.school_bonus.Gun   + (bonuses.school_gun or 0)
    proc.school_bonus.Magic = proc.school_bonus.Magic + (bonuses.school_magic or 0)

    -- Apply Max HP Sidegrade trade-off
    if bonuses.max_hp_mult and player.components.health then
        local new_max = math.max(50, math.floor(player.components.health.maxhealth * bonuses.max_hp_mult + 0.5))
        player.components.health:SetMaxHealth(new_max)
    end

    -- Apply Move Speed Sidegrade trade-off
    if bonuses.move_speed_mult and player.components.locomotor then
        player.components.locomotor:SetExternalSpeedMultiplier(player, "bastion_prestige", bonuses.move_speed_mult)
    end
end

local function ResolveEquippedPrestige(player)
    if player == nil then return nil end
    if player.components.skinner ~= nil then
        local clothing = player.components.skinner:GetClothing()
        local base_skin = clothing and clothing.base
        if base_skin and BY_KLEI_SKIN[base_skin] then
            return BY_KLEI_SKIN[base_skin]
        end
    end
    if PRESTIGE_HEROES[player.prefab] then
        return PRESTIGE_HEROES[player.prefab]
    end
    return nil
end

return {
    PRESTIGE_HEROES = PRESTIGE_HEROES,
    PRESTIGE_VARIANTS = PRESTIGE_VARIANTS,
    BY_KLEI_SKIN = BY_KLEI_SKIN,
    ApplyPrestigeBonuses = ApplyPrestigeBonuses,
    ResolveEquippedPrestige = ResolveEquippedPrestige,
}
