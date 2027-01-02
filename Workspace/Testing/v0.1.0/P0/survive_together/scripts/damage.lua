-- scripts/damage.lua
-- How an attack's type meets a resistance, and what sets things on fire. The numbers are in defs/damage_types.lua and
-- defs/effects.lua. An attack is named by its id: a weapon, a skill, a part of the fort, or a kind of monster.

local TYPES = require("defs/damage_types")
local EFFECTS = require("defs/effects")
local Fires = require("fires")
local ENEMIES = require("defs/enemies").ENEMIES
local CHARACTERS = require("defs/characters")

local M = {}

-- Rain weakens everything that is fire, whoever it hits
function M.Rain()
    local state = TheWorld and TheWorld.state
    return state and state.israining and TYPES.rain_fire or 1
end

-- 1 without resistances, 0.7 with 30%, 1.25 with a weakness of 25%. An attack of two types does half of its damage with each.
local function Factor(id, lists)
    local types = id and TYPES.TYPES[id]
    if types == nil then return 1 end
    local total = 0
    for _, kind in ipairs(types) do
        local sum = 0
        for _, list in ipairs(lists) do sum = sum + (list[kind] or 0) end
        total = total + (1 - math.max(-TYPES.most_weakness, math.min(TYPES.most_resistance, sum))) * (kind == "fire" and M.Rain() or 1)
    end
    return total / #types
end

function M.EnemyFactor(target, id)
    local unit = target.components.horde_unit
    local hidden = unit and (unit.shell_timer or 0) > 0 and 1 - unit.stats.shell_less or 1 -- a Cave Spider in its shell
    return Factor(id, { unit and TYPES.MONSTERS[unit.id] or {} }) * hidden
end

-- Our monsters marked as one, and DST's giants
function M.IsBoss(target)
    local unit = target.components.horde_unit
    local kind = unit and ENEMIES[unit.id]
    if kind then return kind.boss == true end
    return target:HasTag("epic")
end

-- The character and everything they wear
function M.PlayerFactor(player, id)
    local lists, worn = { TYPES.CHARACTERS[player.prefab] or {} }, player.components.bastion_worn
    for _, piece in pairs(worn and worn.pieces or {}) do lists[#lists + 1] = TYPES.ARMOUR[piece] or {} end
    return Factor(id, lists)
end

-- Walls, gates and towers are hay, wood or stone by their level. Nothing else in the fort resists anything.
function M.FortFactor(pad_type, tier, id)
    local built = pad_type == "WALL" or pad_type == "GATE" or pad_type == "TOWER"
    return Factor(id, { built and TYPES.WALLS[tier] or {} })
end

-- Two slows at once: the stronger one counts, for as long as it lasts itself. A weaker one does nothing meanwhile.
-- mult: share of the speed that is left, so lower is stronger. Returns what counts now and for how long.
function M.Slow(mult, left, new_mult, new_left)
    if left <= 0 or new_mult < mult then return new_mult, new_left end
    return mult, new_mult == mult and math.max(left, new_left) or left
end

-- Extra damage an enemy takes from Weaponized Wet Goop, until it wears off
function M.Vulnerability(target)
    return (target.bastion_vuln_until or 0) > GetTime() and target.bastion_vuln or 0
end

function M.IsFire(id)
    for _, kind in ipairs(id and TYPES.TYPES[id] or {}) do if kind == "fire" then return true end end
    return false
end

-- Chance that this attack sets a monster on fire, or nil. Willow's fire does it more often.
function M.BurnChance(id, source)
    local chance, trait = EFFECTS.BURN_ON_HIT[id], source and CHARACTERS[source.prefab]
    if trait and trait.ignite_chance and M.IsFire(id) then return math.max(chance or 0, trait.ignite_chance) end
    return chance
end

-- hit: the damage before resistances. source: the player who gets the kill, or nil. base: the damage before all bonuses
function M.TryBurn(target, id, hit, source, roll, base)
    local monster = target.components.horde_unit ~= nil
    local chance, burning = monster and M.BurnChance(id, source) or EFFECTS.BURN_ON_HIT[id], target.components.bastion_burning
    if chance == nil or burning == nil or (roll or math.random()) >= chance then return false end
    local willow = monster and base and source and source.components.bastion_firestarter
    return burning:Ignite(hit * EFFECTS.burning_enemy_share, source, willow and willow:Blast(id, base) or nil)
end

-- Damage from the fort: towers, thorns, spikes and rubble. cause: the name in DST's damage events.
function M.HitEnemy(target, amount, id, source, cause, is_tower)
    local health = target.components.health
    if health == nil or health:IsDead() then return 0 end
    local damage = amount * M.EnemyFactor(target, id) * (1 + M.Vulnerability(target)) * (is_tower and 1 + Fires.TowerWeakness(target) or 1)
    health:DoDelta(-damage, nil, cause, false, source, true)
    if not health:IsDead() then M.TryBurn(target, id, amount) end
    return damage
end

-- How far a push moves this monster: 0.4 when it withstands 60%
function M.PushFactor(monster)
    return math.max(0, 1 - ((EFFECTS.MONSTERS[monster] or {}).knockback or 0))
end

function M.BurnFactor(monster)
    return math.max(0, 1 - ((EFFECTS.MONSTERS[monster] or {}).burning or 0))
end

-- "piercing + fire", or nil
function M.TypeText(id)
    return TYPES.TYPES[id] and table.concat(TYPES.TYPES[id], " + ")
end

-- "20% less from blade and piercing, 15% more from blunt", or nil
local ORDER = { "blade", "blunt", "piercing", "fire", "arcane", "poison" }
function M.ResistText(list)
    local by, sizes = {}, {}
    for _, kind in ipairs(ORDER) do
        local n = math.floor((list and list[kind] or 0) * 100 + 0.5)
        if n ~= 0 then
            if by[n] == nil then by[n] = {}; sizes[#sizes + 1] = n end
            table.insert(by[n], kind)
        end
    end
    table.sort(sizes, function(a, b) return a > b end)
    local parts = {}
    for _, n in ipairs(sizes) do
        parts[#parts + 1] = string.format("%d%% %s from %s", math.abs(n), n > 0 and "less" or "more", table.concat(by[n], " and "))
    end
    return #parts > 0 and table.concat(parts, ", ") or nil
end

return M
