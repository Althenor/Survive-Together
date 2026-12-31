-- scripts/draft_card_text.lua
-- Turns a draft choice into card text. Every number comes from defs/, so a card cannot drift from the balance values.
-- Also packs choices for the DraftState RPC, which can only carry plain values.

local WEAPON_DATA = require("defs/weapons")
local WEAPONS = WEAPON_DATA.WEAPONS
local POWERUPS = require("defs/powerups")

local function Pct(x) return string.format("%d%%", math.floor(x * 100 + 0.5)) end
local function Num(x) return tostring(math.floor(x + 0.5)) end

local WEAPON_ACTION = {
    cleave = function() return "Slashes every enemy in front of you." end,
    pierce_line = function(d) return string.format("An arrow that goes through up to %d enemies.", d.pierce) end,
    bullet = function() return "Fast shots at the nearest enemy." end,
    fireburst = function() return "A fireball that hits everything near its target." end,
}

local POWERUP_TEXT = {
    beefalo_boot = function(d) return string.format("Hits knock enemies back %s further.", Pct(d.knockback_per_stack)) end,
    magnifying_glass = function(d) return string.format("+%s crit chance and +%s crit damage.", Pct(d.crit_chance_per_stack), Pct(d.crit_damage_per_stack)) end,
    loaded_maxwell_dice = function(d) return string.format("+%s crit chance. Double crits have a %s chance to drop 1 gold.", Pct(d.crit_chance_per_stack), Pct(d.overcrit_gold_chance)) end,
    volt_goat_socks = function(d) return string.format("Hits have up to a %s chance to zap %d nearby enemies for %d.", Pct(d.base_proc_chance), d.chain_count, d.chain_damage) end,
    spontaneous_muffin = function(d) return string.format("Hits have up to a %s chance to explode for %d damage.", Pct(d.base_proc_chance), d.blast_damage) end,
    angry_bee_jar = function(d) return string.format("Hits have up to a %s chance to sting for %d and slow the enemy.", Pct(d.base_proc_chance), d.sting_damage) end,
    screaming_mandrake = function(d) return string.format("When you are hurt, stuns nearby enemies for %.1fs. Recharges in %ds.", d.stun_duration, d.cooldown) end,
    weaponized_wet_goop = function(d) return string.format("Hits have up to a %s chance to slow an enemy and make it take %s more damage.", Pct(d.base_proc_chance), Pct(d.vuln_bonus)) end,
    unionized_wrench = function(d) return string.format("All towers fire %s faster.", Pct(d.turret_rof_per_stack)) end,
    illegal_gate_spikes = function(d) return string.format("Gates and walls deal %d damage to enemies that hit them.", d.gate_thorns_per_stack) end,
    cowards_shoes = function(d) return string.format("You move %s faster.", Pct(d.move_speed_per_stack)) end,
    best_friend_bracelets = function(d) return string.format("+%s damage and +%s crit chance for each teammate who also has these.", Pct(d.coop_might_per_ally), Pct(d.coop_crit_per_ally)) end,
}

local RARITY_COLOUR = {
    Common   = { 0.62, 0.66, 0.62, 1 },
    Uncommon = { 0.35, 0.62, 0.95, 1 },
    Rare     = { 0.80, 0.45, 0.95, 1 },
}

local M = {}

function M.WeaponDamage(def, level)
    return def.base_damage * (1 + WEAPON_DATA.LEVEL_DAMAGE_BONUS * (level - 1))
end

-- owned: current weapon level or powerup stacks. slots_full: no free slot for a new weapon.
-- Returns { icon, title, tag, colour, body, status }, or nil for an unknown choice.
function M.Describe(kind, id, owned, slots_full)
    owned = owned or 0
    if kind == "weapon" and WEAPONS[id] then
        local d = WEAPONS[id]
        local card = { icon = d.icon, title = d.name, tag = d.school .. " weapon", colour = d.color }
        if owned == 0 and slots_full then
            card.body = string.format("Your %d weapon slots are full. You get +%s damage with everything instead.",
                WEAPON_DATA.MAX_SLOTS, Pct(WEAPON_DATA.SLOTS_FULL_MIGHT))
            card.status = "Slots full"
            return card
        end
        card.body = string.format("%s %s damage every %.2fs.", WEAPON_ACTION[d.pattern](d), Num(M.WeaponDamage(d, owned + 1)), d.base_cd)
        if d.bonus_crit_chance then
            card.body = card.body .. string.format(" +%s crit chance.", Pct(d.bonus_crit_chance))
        end
        card.status = owned == 0 and "New"
            or string.format("Level %d to %d (was %s damage)", owned, owned + 1, Num(M.WeaponDamage(d, owned)))
        return card
    elseif kind == "powerup" and POWERUPS[id] then
        local d = POWERUPS[id]
        return {
            icon = d.icon, title = d.name, tag = d.rarity .. " powerup", colour = RARITY_COLOUR[d.rarity],
            body = POWERUP_TEXT[id](d),
            status = owned == 0 and "New" or string.format("You have %d, this adds 1 more", owned),
        }
    end
end

-- choices: array of { kind, id, owned, slots_full }
function M.Pack(choices)
    local out = {}
    for i, c in ipairs(choices) do
        out[i] = string.format("%s,%s,%d,%d", c.kind, c.id, c.owned or 0, c.slots_full and 1 or 0)
    end
    return table.concat(out, ";")
end

function M.Unpack(packed)
    local out = {}
    for kind, id, owned, full in string.gmatch(packed or "", "([%w_]+),([%w_]+),(%d+),(%d)") do
        out[#out + 1] = { kind = kind, id = id, owned = tonumber(owned), slots_full = full == "1" }
    end
    return out
end

return M
