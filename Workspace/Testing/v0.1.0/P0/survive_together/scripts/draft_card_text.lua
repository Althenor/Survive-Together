-- scripts/draft_card_text.lua
-- Turns a weapon, powerup or Forge item into card text. Every number comes from defs/, so a card cannot drift from the balance values.
-- Also packs choices for the DraftState RPC, which can only carry plain values.

local WEAPON_DATA = require("defs/weapons")
local WEAPONS = WEAPON_DATA.WEAPONS
local ARMOUR = require("defs/equipment").ARMOUR
local POWERUPS = require("defs/powerups")
local GEAR = require("defs/gear").GEAR
local CHARACTERS = require("defs/characters")
local FORMS = require("defs/forms")
local Materials = require("materials")
local Rarity = require("rarity")
local Damage = require("damage")
local HEAL, GEMS = require("defs/player").HEAL_CARD, require("defs/player").GEM_CARD
local SMOKED_KEEPS = require("defs/player").SURVIVAL.smoked_keeps
local RESISTS = require("defs/damage_types")

local function Pct(x) return string.format("%d%%", math.floor(x * 100 + 0.5)) end
local function Num(x) return tostring(math.floor(x + 0.5)) end

local GEM_RANGE = require("defs/player").GATHERING.gem_range
local GOODS, STALL_ORDER = require("defs/market").GOODS, require("defs/market").ORDER
-- What a level of the sales stall adds, as in "logs, rocks and hay"
local function StallGoods(level)
    local goods = {}
    for _, id in ipairs(STALL_ORDER) do
        if GOODS[id].stall_level == level then goods[#goods + 1] = string.lower(GOODS[id].name) end
    end
    return #goods > 1 and table.concat(goods, ", ", 1, #goods - 1) .. " and " .. goods[#goods] or goods[1] or "nothing new"
end
local FORT = require("defs/fortress")
local WEAPON_ACTION = {
    cleave = function(d) return d.arc_deg == 360 and "Swings all the way around you." or "Slashes every enemy in front of you." end,
    pierce_line = function(d)
        if d.school == "Sword" then return string.format("Stabs through up to %d enemies in a line.", d.pierce) end
        if d.aim == "strongest" then
            return string.format("A heavy bolt at the enemy with the most health, through up to %d in its way.", d.pierce)
                .. (d.mark_seconds and string.format(" Ballistas aim at what it hits, for %s more damage.", Pct(d.mark_damage)) or "")
        end
        return string.format("An arrow that goes through up to %d enemies.", d.pierce)
    end,
    bullet = function(d) return d.pierce > 1 and string.format("Shots that go through up to %d enemies in a line.", d.pierce) or "Fast shots at the nearest enemy." end,
    fireburst = function(d) return d.school == "Gun" and "A huge shot that blows up everything near its target, but takes long to reload." or "A fireball that hits everything near its target." end,
    slam = function() return "Smashes the ground and hits everything near the target." end,
}

-- With this many copies, and with a weapon that triggers fully
local function Chance(d, copies) return Pct(math.min(1, d.base_proc_chance * Rarity.Power(d.id, copies))) end

local POWERUP_TEXT = {
    beefalo_boot = function(d) return string.format("Hits knock enemies back %s further.", Pct(d.knockback_per_stack)) end,
    magnifying_glass = function(d) return string.format("+%s crit chance and +%s crit damage.", Pct(d.crit_chance_per_stack), Pct(d.crit_damage_per_stack)) end,
    loaded_maxwell_dice = function(d) return string.format("+%s crit chance. Double crits have a %s chance to drop 1 gold.", Pct(d.crit_chance_per_stack), Pct(d.overcrit_gold_chance)) end,
    volt_goat_socks = function(d, n) return string.format("Hits have up to a %s chance to zap %d nearby enemies for %d.", Chance(d, n), d.chain_count, d.chain_damage) end,
    spontaneous_muffin = function(d, n) return string.format("Hits have up to a %s chance to explode for %d damage.", Chance(d, n), d.blast_damage) end,
    angry_bee_jar = function(d, n) return string.format("Hits have up to a %s chance to sting for %d and slow the enemy.", Chance(d, n), d.sting_damage) end,
    screaming_mandrake = function(d) return string.format("When you are hurt, stuns nearby enemies for %.1fs. Recharges in %ds.", d.stun_duration, d.cooldown) end,
    weaponized_wet_goop = function(d, n) return string.format("Hits have up to a %s chance to slow an enemy and make it take %s more damage for %ds, up to %s if it happens again.", Chance(d, n), Pct(d.vuln_bonus), d.duration, Pct(d.vuln_max)) end,
    unionized_wrench = function(d) return string.format("All towers and the Keep fire %s faster.", Pct(d.turret_rof_per_stack)) end,
    illegal_gate_spikes = function(d) return string.format("Gates and walls deal %d more damage to enemies that hit them.", d.gate_thorns_per_stack) end,
    trampoline_battlements = function() return "Gates and walls kick back every enemy that hits them. More copies kick harder." end,
    pop_up_spikes = function(d, n)
        return string.format("Every %d seconds, spikes shoot out of gates and walls and deal %.4g damage to enemies close by.", n > 1 and d.spike_seconds_more or d.spike_seconds, d.spike_damage * Rarity.Power(d.id, n))
    end,
    beefalo_wool_insulation = function(d) return string.format("The Keep, walls, gates, towers and both boxes have %s more health.", Pct(d.fort_health_per_stack)) end,
    night_shift_masons = function(d) return string.format("Walls, gates and towers that still stand repair %.1f%% of their health every second.", d.fort_repair_per_stack * 100) end,
    pointier_ammunition = function(d) return string.format("All towers and the Keep deal %s more damage.", Pct(d.turret_damage_per_stack)) end,
    nosy_lookout = function(d) return string.format("All towers and the Keep reach %s further.", Pct(d.turret_range_per_stack)) end,
    frozen_cannon_grease = function(d, n) return string.format("Enemies hit by a tower or the Keep are %s slower for %ds.", Pct(math.min(1 - d.slowest, d.chill_per_stack * Rarity.Power(d.id, n))), d.slow_duration) end,
    explosive_rubble = function(d, n) return string.format("A wall, gate or tower that breaks explodes and deals %d damage to enemies nearby.", d.rubble_damage * Rarity.Power(d.id, n)) end,
    gunpowder_torches = function(d, n)
        return string.format("A Torch Stand that monsters destroy explodes: %d damage to every enemy up to %d squares away in each direction.", d.torch_blast_damage * Rarity.Power(d.id, n), d.torch_blast_squares)
    end,
    cosy_hearth = function(d) return string.format("Plans for a hearth in the fort: build it for %s. Players inside the walls then heal %.1f health every second, and food smoked on it keeps %d times as long as cooked food.", Materials.Text(FORT.OTHER.cosy_hearth.build_cost), d.hearth_heal_per_stack, SMOKED_KEEPS) end,
    bombard_plans = function() return string.format("The team can rebuild any stone Ballista as a Bombard Cannon: %d damage to everything near its target. Stand at a tower and press U.", FORT.TOWERS.bombard.base_damage) end,
    pylon_plans = function() return string.format("The team can rebuild any stone Ballista as an Arcane Moon Pylon: %d damage that jumps to %d enemies. Stand at a tower and press U.", FORT.TOWERS.pylon.base_damage, FORT.TOWERS.pylon.jump_hits) end,
    sawkeep_plans = function() return string.format("The team can rebuild any stone Ballista as a Blade-Whirl Bastion: %d damage to everything near its target, very fast. Stand at a tower and press U.", FORT.TOWERS.sawkeep.base_damage) end,
    morning_cleanup_crew = function(d, n)
        return string.format("At dawn, %s of the experience gems on the ground fly in and count for the team, unless the Keep fell that night.", Pct(math.min(1, d.dawn_gems + d.dawn_gems_per_copy * (n - 1))))
    end,
    sales_stall = function() return string.format("Plans for a stall in the fort: build it for %s. It sells %s for gold. Purchases raise prices until dawn. Gold also buys the stall more goods.", Materials.Text(FORT.OTHER.sales_stall.build_cost), StallGoods(1)) end,
    light_fingered_magpie = function(d, n) return string.format("Experience gems come to you from %.1f units away instead of %.1f.", GEM_RANGE * (1 + d.gem_range_per_stack * n), GEM_RANGE * (1 + d.gem_range_per_stack * (n - 1))) end,
    cowards_shoes = function(d) return string.format("You move %s faster.", Pct(d.move_speed_per_stack)) end,
    brine_pickled_cucumbers = function(d) return string.format("+%s maximum health, counted from what you started with. %s.", Pct(d.health_per_stack), d.heal_on_pick >= 1 and "Also heals you completely right now" or "Also heals you for " .. Pct(d.heal_on_pick) .. " right now") end,
    overcaffeinated_jellybeans = function(d) return string.format("All your weapons attack %s faster.", Pct(d.attack_speed_per_stack)) end,
    impatient_war_horn = function(d)
        return string.format("Each kill makes you attack %s faster for %ds, up to %d kills in a row.", Pct(d.frenzy_speed_per_stack), d.frenzy_duration, d.frenzy_kills)
    end,
    bonus_bullets = function(d, n)
        local extra = d.extra_shots + d.extra_per_copy * (n - 1)
        return string.format("Your guns fire %d shots at once. Each extra one deals %s of the damage and adds %s to the chance of a jam. They fire %s slower, the revolver %s. Bosses take %s less from your guns.",
            1 + extra, Pct(d.extra_damage), Pct(d.extra_jam), Pct(extra * d.extra_slow), Pct(extra * WEAPONS.black_powder_revolver.slow_per_extra_shot), Pct(extra * d.extra_boss_less))
            .. (n >= d.miss_from_copy and string.format(" %s of the time one extra shot misses.", Pct(d.miss_chance + d.extra_miss * extra)) or "")
    end,
    echoing_fire_alarm = function(d, n) return string.format("Your staffs throw %d fireballs at once. Each extra one deals %s of the damage.", 1 + d.extra_shots + d.extra_per_copy * (n - 1), Pct(d.extra_damage)) end,
    unlicensed_firewall = function(d, n)
        return string.format("Magic attacks have a %s chance to raise a wall of fire: %d damage a second, critical hits too. Teammates and the fort burn just as much!", Pct(d.cast_chance * n), d.fire_damage * n)
    end,
    retroactive_permit = function(d, n)
        return string.format("Your walls of fire are %d units longer, burn %d seconds longer and deal %s more damage. To everyone.", d.fire_length_per_stack * n, d.fire_seconds_per_stack * n, Pct(d.fire_damage_per_stack * n))
    end,
    unnecessary_spin = function(d, n) return string.format("Every %dth attack with a sword-type weapon also hits everything around you for %s of its damage.", d.spin_every, Pct(d.spin_damage + d.spin_per_copy * (n - 1))) end,
    commitment_issues = function(d, n)
        return string.format("After its last hit, your arrow jumps to %d more %s for %s of the damage.", d.jumps_per_copy * n, d.jumps_per_copy * n == 1 and "enemy" or "enemies", Pct(d.jump_damage))
    end,
    beard_insurance = function(d) return string.format("A deadly hit costs you your beard, not your life: you survive with %s health. The beard grows back night by night.", Pct(d.survive_health)) end,
    friendly_fire_department = function() return "Your explosions and walls of fire no longer hurt teammates or the fort." end,
    full_moon_subscription = function(d)
        return string.format("You can turn into a werewolf below %s health instead of %s. Each kill as one adds %.1fs, up to %ds.",
            Pct(d.below_health), Pct(FORMS.werewolf.below_health), d.seconds_per_kill, d.most_extra_seconds)
    end,
    anger_mismanagement = function(d, n)
        return string.format("Each hit while you are badly hurt has a %s chance to turn you into a werewolf, instead of %s.", Pct(math.min(1, FORMS.werewolf.form_chance + d.chance_per_stack * n)), Pct(FORMS.werewolf.form_chance))
    end,
    whos_a_good_boy = function(d, n)
        return string.format("Every kill as a werewolf gives +%s damage until you change back, up to +%s, and heals you for %d.", Pct(d.frenzy_per_kill * n), Pct(d.frenzy_per_kill * n * d.frenzy_most_kills), d.frenzy_heal * n)
    end,
    paws_for_applause = function(d, n) return string.format("Your werewolf swipes %d times in a row instead of %d, each one %s stronger than the last.", FORMS.werewolf.swipes + d.extra_swipes * n, FORMS.werewolf.swipes, Pct(d.row_damage * n)) end,
    off_the_leash = function(d, n) return string.format("Your werewolf rests %.2fs between rows of swipes instead of %ds.", FORMS.werewolf.swipe_rest - d.claw_rest_less_per_stack * n, FORMS.werewolf.swipe_rest) end,
    overdue_manicure = function(d) return string.format("As a werewolf you deal %s more damage to enemies, on-hit skills too.", Pct(d.claw_damage_per_stack)) end,
    moonlight_savings_time = function(d, n) return string.format("You stay a werewolf for %d seconds instead of %d.", FORMS.werewolf.form_seconds + d.seconds_per_stack * n, FORMS.werewolf.form_seconds) end,
    holy_smackdown = function(d, n) return string.format("When your oath heals, golden light deals %d damage to enemies close to you.", d.smite_damage * Rarity.Power(d.id, n)) end,
    aura_of_personal_space = function(d, n) return string.format("In the paladin set (helm, plate, Halberd), you and teammates nearby take %s less damage.", Pct(d.aura_guard_per_stack * n)) end,
    more_the_mermier = function(d, n)
        return string.format("In the paladin set (helm, plate, Halberd), you take %s less damage for every enemy close to you, up to %s.", Pct(d.guard_per_enemy * n), Pct(d.guard_per_enemy * n * d.guard_most_enemies))
    end,
    lay_on_fins = function(d, n) return string.format("In the paladin set (helm, plate, Halberd), every enemy a swing hits heals you for %s, up to %d a swing.", Num(d.leech_per_hit * n), d.leech_most_hits) end,
    generous_tithe = function(d) return string.format("In the paladin set (helm, plate, Halberd), your oath heals you and teammates nearby for %d more.", d.oath_heal_per_stack) end,
    divine_snooze_button = function(d)
        return string.format("In the paladin set, a hit below %s health: nothing hurts you or teammates nearby for %ds. Once every %ds.", Pct(d.shield_below), d.shield_seconds, d.shield_rest)
    end,
    the_other_side = function(d)
        return string.format("Each attack has a %s chance to let tendrils grow around its target. They hold every monster and player they touch until destroyed. Your attacks cut what holds you, and fire hurts it most.", Pct(d.tendril_chance))
    end,
    miracle_grudge = function(d) return string.format("Your tendrils have %s more health.", Pct(d.tendril_health_per_stack)) end,
    green_thumbscrew = function(d, n)
        return string.format("Each attack has a %s chance to let tendrils grow, instead of %s.", Pct(POWERUPS.the_other_side.tendril_chance + d.tendril_chance_per_stack * n), Pct(POWERUPS.the_other_side.tendril_chance))
    end,
    invasive_species = function(d, n) return string.format("%d more tendrils grow at a time.", d.tendrils_per_stack * n) end,
    courier_pigeons = function() return "Materials that monsters drop fly straight into the storage box." end,
    best_friend_bracelets = function(d) return string.format("+%s damage and +%s crit chance for each teammate who also has these.", Pct(d.coop_might_per_ally), Pct(d.coop_crit_per_ally)) end,
}

local COOKED = require("defs/player").SURVIVAL.cooked_heal

local function GearBody(d, level)
    if d.armor_per_level then
        return string.format("You take %s less damage.", Pct(1 - 100 / (100 + d.armor_per_level * level)))
    elseif d.max_health_per_level then
        return string.format("+%d maximum health.", d.max_health_per_level * level)
    elseif d.might_per_level then
        return string.format("All your weapons deal %s more damage.", Pct(d.might_per_level * level))
    elseif d.attack_speed_per_level then
        return string.format("All your weapons attack %s faster.", Pct(d.attack_speed_per_level * level))
    elseif d.claw_damage_per_level then
        return string.format("As a werewolf you deal %s more damage and rest %.2fs less.", Pct(d.claw_damage_per_level * level), d.claw_rest_less_per_level * level)
    elseif d.jam_less_per_level then
        return string.format("Takes %s off the chance that a gun jams: most guns on %s of shots instead of %s.", Pct(d.jam_less_per_level * level), Pct(WEAPON_DATA.JAM_CHANCE - d.jam_less_per_level * level), Pct(WEAPON_DATA.JAM_CHANCE))
    elseif d.heal then
        return string.format("Restores %d health right away.", d.heal)
    elseif d.bonus_cards then
        return "Everyone in the team picks a card, with the Butcher Mole's good chances. Once a day."
    end
    if d.places then
        if d.tower_weakness then
            return string.format("Place it anywhere. It lights the night, and towers deal %s more damage to monsters in its light. Some monsters try to put it out.", Pct(d.tower_weakness))
        end
        return string.format("Place it anywhere and cook on it: cooked food heals %s as much. Burns whoever walks over it, you too. Some monsters try to put it out.",
            COOKED == 2 and "twice" or string.format("%.3g times", COOKED))
    end
    local piece, resists = ARMOUR[d.gives], Damage.ResistText(RESISTS.ARMOUR[d.gives])
    if piece then
        return string.format("Wear it on your %s to take %s less damage.%s It never breaks.", piece.slot, Pct(1 - 100 / (100 + piece.worn_armor)),
            piece.worn_speed and string.format(" You walk %s slower.", Pct(1 - piece.worn_speed)) or "")
            .. (resists and " Also " .. resists .. "." or "") .. (Rarity.IsUnique("gear", d.id) and " Only one for the whole team." or "")
    end
    return d.gathers .. " It goes in your free hand, and your weapon keeps fighting."
end

local function Resists(who)
    local text = Damage.ResistText(RESISTS.CHARACTERS[who])
    return text and " You take " .. text .. "." or ""
end

local PASSIVE_TEXT = {
    wilson = function(d)
        return string.format("Every night you survive grows your beard: +%d health and %s less damage taken, up to %d times. Dying resets it. Your guns jam %.1f%% less per team level.",
            d.max_health_per_level, Pct(1 - 100 / (100 + d.armor_per_level)), d.levels, d.jam_less_per_team_level * 100)
    end,
    willow = function(d)
        return string.format("Your fire has a %s chance to set enemies ablaze. Each second, a burning one has a %s chance to explode for %s of the hit's damage, which hurts teammates and the fort too. Fire hurts you %s less.",
            Pct(d.ignite_chance), Pct(d.explode_chance), Pct(d.blast_share), Pct(RESISTS.CHARACTERS.willow.fire))
    end,
    wolfgang = function(d)
        return string.format("Kills and a heavy backpack (%d items) give up to +%s damage, but only +%s at %s hunger or less, and make you up to %s slower. Kills fade after %d seconds. Badly hurt: werewolf form.",
            d.backpack_items, Pct(d.damage_at_full), Pct(d.damage_at_full * (1 - d.hungry_damage)), Pct(d.hungry_below), Pct(d.slow_at_full), d.calm_after) .. Resists("wolfgang")
    end,
    werewolf = function(d)
        return string.format("At night, each hit below %s health: %s chance to be a werewolf for %ds. %s faster, %d swipes all around, %ds rest. Every %d kills give %d health and %d food. Drops your backpack, hurts teammates and the fort.",
            Pct(d.below_health), Pct(d.form_chance), d.form_seconds, Pct(d.speed_bonus), d.swipes, d.swipe_rest, d.kills_per_drain, d.drain_heal, d.drain_food)
    end,
    winona = function(d)
        return string.format("Towers and the Keep within %d units shoot %s faster. Ballistas aim at what your arbalest hits. Critical hits deal %s more to enemies that tendrils hold, %s if held otherwise, %s if slowed.",
            d.overtime_radius, Pct(d.overtime_speed), Pct(d.weak_held), Pct(d.weak_other), Pct(d.weak_slowed)) .. Resists("winona")
    end,
    wurt = function(d)
        local armor = 0
        for _, piece in ipairs(d.outfit) do armor = armor + ARMOUR[piece].worn_armor end
        return string.format("Every %d kills heal you and teammates nearby for %d. Your chest plate and helm stop %s of the damage you take.",
            d.kills_per_heal, d.oath_heal, Pct(1 - 100 / (100 + armor))) .. Resists("wurt")
    end,
}

local HEAL_COLOUR, GEM_COLOUR, SUPPLY_COLOUR = { 0.86, 0.30, 0.30, 1 }, { 0.35, 0.75, 0.40, 1 }, { 0.72, 0.54, 0.30, 1 }

local M = { LOCKED_ORDER = {} }
for id, d in pairs(POWERUPS) do
    if d.unlock then M.LOCKED_ORDER[#M.LOCKED_ORDER + 1] = id end
end
table.sort(M.LOCKED_ORDER)

function M.IsLocked(id, have)
    for item, n in pairs(POWERUPS[id].unlock or {}) do
        if (have[item] or 0) < n then return true end
    end
    return false
end

-- Price of the next level, or nil when it is already at the top level
function M.GearCost(id, level)
    local d = GEAR[id]
    return d.costs[d.levels and level + 1 or 1]
end

function M.WeaponDamage(def, level)
    return def.base_damage * (1 + WEAPON_DATA.LEVEL_DAMAGE_BONUS * (level - 1))
end

-- Seconds between attacks. bonus: attack speed from everything else, added to what the weapon's level gives.
function M.WeaponTime(def, level, bonus)
    return math.max(def.min_cd, def.base_cd / math.max(0.25, 1 + (bonus or 0) + (def.speed_per_level or 0) * (level - 1)))
end

-- owned: current weapon level or powerup stacks. slots_full: no free slot for a new weapon.
-- current: describe what the player has now, instead of what the next copy would give.
-- Returns { icon, title, tag, colour, body, status }, or nil for an unknown choice.
function M.Describe(kind, id, owned, slots_full, current)
    owned = owned or 0
    if kind == "passive" and (CHARACTERS[id] or FORMS[id]) then
        local d = CHARACTERS[id] or FORMS[id]
        return {
            icon = d.icon, title = d.name, tag = Rarity.NAME[Rarity.Of("passive", id)] .. ": your default trait", colour = Rarity.COLOUR[Rarity.Of("passive", id)], body = PASSIVE_TEXT[id](d),
            status = d.levels and string.format("Level %d of %d", owned, d.levels) or d.form_rest and string.format("Then %ds of rest", d.form_rest) or "Always on",
        }
    end
    if current then
        local card = M.Describe(kind, id, math.max(0, owned - 1), false)
        if card then
            card.status = (kind ~= "powerup" and "Level " or POWERUPS[id].group and "The team has " or "You have ") .. owned
            local power = kind == "powerup" and Rarity.Power(id, owned) or owned
            if power > owned then card.status = card.status .. ", they work like " .. power end
        end
        return card
    end
    if kind == "heal" then
        return { icon = HEAL.icon, title = HEAL.name, tag = "Healing, right now", colour = HEAL_COLOUR,
            body = (HEAL.heal_card_share >= 1 and "Brings you back to full health" or string.format("Restores %s of your maximum health", Pct(HEAL.heal_card_share)))
                .. (HEAL.heal_card_hunger >= 1 and " and fills your stomach." or string.format(" and %s of your hunger.", Pct(HEAL.heal_card_hunger))), status = "Used at once" }
    end
    if kind == "gems" then
        return { icon = GEMS.icon, title = GEMS.name, tag = "Experience, right now", colour = GEM_COLOUR, body = "Every experience gem on the ground flies to you.", status = "Used at once" }
    end
    if kind == "supply" then -- owned: the size of the stack
        return { icon = id, title = Materials.Text({ [id] = owned }), tag = "Supply drop", colour = SUPPLY_COLOUR,
            body = "Goes straight into the storage box, for the fortress and the Forge.", status = "Delivered at once" }
    end
    if kind == "gear" and GEAR[id] then
        local d = GEAR[id]
        local maxed = d.levels ~= nil and owned >= d.levels
        local tier = Rarity.Of("gear", id)
        local tag = Rarity.NAME[tier] .. " " .. string.lower(d.group)
        if d.levels then
            tag = maxed and string.format("%s, level %d", d.group, owned) or string.format("%s, level %d of %d", d.group, owned + 1, d.levels)
        end
        return {
            icon = d.icon, title = d.name, tag = tag, colour = Rarity.COLOUR[tier],
            body = GearBody(d, maxed and owned or owned + 1),
            status = maxed and "Fully upgraded" or Materials.Text(M.GearCost(id, owned)),
        }
    end
    if kind == "weapon" and WEAPONS[id] then
        local d = WEAPONS[id]
        local card = { icon = d.icon, title = d.name, tag = string.format("%s %s: %s", Rarity.NAME[Rarity.Of("weapon", id)], string.lower(d.school), Damage.TypeText(id) or "weapon"), colour = Rarity.COLOUR[Rarity.Of("weapon", id)] }
        if slots_full then
            card.title, card.tag = "Veteran", "Every weapon slot is fully upgraded"
            card.body = string.format("+%s damage with everything you have.", Pct(WEAPON_DATA.SLOTS_FULL_MIGHT))
            card.status = "Adds up each time"
            return card
        end
        card.body = string.format("%s %s damage every %.2fs.", WEAPON_ACTION[d.pattern](d), Num(M.WeaponDamage(d, owned + 1)), M.WeaponTime(d, owned + 1))
        if d.bonus_crit_chance then
            card.body = card.body .. string.format(" +%s crit chance.", Pct(d.bonus_crit_chance))
        end
        if d.boss_damage then card.body = card.body .. string.format(" %s more to bosses.", Pct(d.boss_damage)) end
        if d.school == "Gun" then card.body = card.body .. string.format(" %s of shots jam it for %ds.", Pct(WEAPON_DATA.JAM_CHANCE + (d.extra_jam_chance or 0)), WEAPON_DATA.JAM_SECONDS) .. string.format(" Up to %s weaker at close range.", Pct(WEAPON_DATA.CLOSE_RANGE.zone_1_less)) end
        if d.burn_chance then card.body = card.body .. string.format(" %s of attacks fail: you catch fire, and the next one takes %ds longer.", Pct(d.burn_chance), d.burn_seconds) end
        if d.chop_power then card.body = card.body .. string.format(" It also chops trees, %s faster with an axe.", Pct(d.axe_bonus)) end
        if d.mine_power then card.body = card.body .. string.format(" It also mines rocks, %s faster with a pickaxe.", Pct(d.pickaxe_bonus)) end
        card.status = owned == 0 and "New. Click its icon to use it."
            or string.format(d.speed_per_level and "Level %d to %d (was %s every %.2fs)" or "Level %d to %d (was %s damage)",
                owned, owned + 1, Num(M.WeaponDamage(d, owned)), M.WeaponTime(d, owned))
        return card
    elseif kind == "powerup" and POWERUPS[id] then
        local d, tier = POWERUPS[id], Rarity.Of("powerup", id)
        local status = string.format(d.group and "The team has %d, this adds 1 more" or "You have %d, this adds 1 more", owned)
        if tier == "unique" then
            status = d.group and "One copy only, for the whole team" or "One copy only"
        elseif d.max_copies then
            status = string.format("Copy %d of %d", math.min(owned + 1, d.max_copies), d.max_copies)
        elseif owned == 0 then
            status = "New"
        elseif Rarity.IsDouble(id, owned + 1) then
            status = string.format(d.group and "Team has %d, this one counts double!" or "You have %d, this one counts double!", owned)
        end
        return {
            icon = d.icon, title = d.name, tag = Rarity.NAME[tier] .. (d.group and " fortress upgrade" or " skill") .. (Damage.TypeText(id) and ": " .. Damage.TypeText(id) or ""), colour = Rarity.COLOUR[tier],
            body = POWERUP_TEXT[id](d, math.min(owned + 1, d.max_copies or math.huge)), status = status,
        }
    end
end

-- The school of weapon that something needs to work. Everything else works with any weapon, and one is always held.
local NEEDS = { gear = { cleaning_oil = "Gun" } }

-- What the server reports as doing nothing right now (SendBuild in modmain.lua)
local INACTIVE = {
    best_friend_bracelets = "Inactive: no teammate has it",
    beard_insurance = "Inactive: no beard yet",
}
for _, id in ipairs({ "overdue_manicure", "whos_a_good_boy", "paws_for_applause", "off_the_leash", "studded_collar" }) do INACTIVE[id] = "Waits until you are a werewolf" end

-- Why something the player owns does nothing right now, or nil while it works. held: id of the held weapon.
function M.WhyInactive(entry, held)
    if entry.kind == "weapon" then
        if held == nil then return "On hold: a werewolf only uses his claws" end
        return entry.id ~= held and "Not in use. Click to hold it." or nil
    end
    local form = entry.kind == "passive" and FORMS[entry.id]
    if entry.kind == "passive" and entry.id == "willow" then return not Damage.IsFire(held) and "Inactive: needs a weapon that deals fire damage" or nil end
    if form then return entry.inactive and string.format("Waits for a hit at night, below %s health", Pct(form.below_health)) or nil end
    if entry.inactive then return INACTIVE[entry.id] or entry.kind == "powerup" and POWERUPS[entry.id].needs_outfit and "Inactive: wear the helm and plate" or "Inactive" end
    local weapon = entry.kind == "powerup" and POWERUPS[entry.id].needs_weapon
    if weapon then return weapon ~= held and "Inactive: needs the " .. WEAPONS[weapon].name .. " in hand" or nil end
    local needs, def = NEEDS[entry.kind] and NEEDS[entry.kind][entry.id] or entry.kind == "powerup" and POWERUPS[entry.id].needs, WEAPONS[held]
    if needs and (def == nil or not string.find(needs, def.school, 1, true)) then return string.format("Inactive: needs a %s weapon", needs) end
end

-- choices: array of { kind, id, owned, slots_full, inactive }
function M.Pack(choices)
    local out = {}
    for i, c in ipairs(choices) do
        out[i] = string.format("%s,%s,%d,%d,%d", c.kind, c.id, c.owned or 0, c.slots_full and 1 or 0, c.inactive and 1 or 0)
    end
    return table.concat(out, ";")
end

function M.Unpack(packed)
    local out = {}
    for kind, id, owned, full, inactive in string.gmatch(packed or "", "([%w_]+),([%w_]+),(%d+),(%d),(%d)") do
        out[#out + 1] = { kind = kind, id = id, owned = tonumber(owned), slots_full = full == "1", inactive = inactive == "1" }
    end
    return out
end

-- { cutgrass = 3 } to "cutgrass:3" and back, for the UnlockState RPC
function M.PackCounts(counts)
    local out = {}
    for item, n in pairs(counts) do out[#out + 1] = string.format("%s:%d", item, n) end
    return table.concat(out, ";")
end

function M.UnpackCounts(packed)
    local out = {}
    for item, n in string.gmatch(packed or "", "([%w_]+):(%d+)") do out[item] = tonumber(n) end
    return out
end

M.StallGoods = StallGoods

return M
