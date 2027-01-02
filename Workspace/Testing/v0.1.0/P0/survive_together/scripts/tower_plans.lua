-- scripts/tower_plans.lua
-- What can be done with a standing tower: the next level, or another type. Both need their level-up card first, and cost
-- gold nuggets and rare materials (defs/fortress.lua). Used by the tower panel and, for the real thing, by bastion_pad.lua.

local FORT = require("defs/fortress")
local FortUpgrades = require("fort_upgrades")

local LEVELS = "tower_blueprints" -- this card allows one more level for each copy
local M = { ORDER = { "ballista", "bombard", "pylon", "sawkeep" } }

-- Copies of a card in the whole team. Works on server and client.
local function Team(player, id)
    if TheWorld.ismastersim then return FortUpgrades.Stacks(id) end
    for _, entry in ipairs(player._bastion_build or {}) do
        if entry.kind == "powerup" and entry.id == id then return entry.owned end
    end
    return 0
end

-- Each: id ("level" or a type), branch, level, cost, needs: the id of a card the team does not have yet,
-- and weak: only a tower at its highest level, which is stone, can be rebuilt.
-- cost is nil when the tower is at its highest level.
function M.Options(pad, player)
    local tier, _, _, branch = pad:GetState()
    local top = #FORT.STRUCTURES.TOWER.costs
    local out = { { id = "level", branch = branch, level = tier + 1, cost = FORT.STRUCTURES.TOWER.costs[tier + 1] } }
    if out[1].cost == nil then out[1].level = tier elseif Team(player, LEVELS) < tier then out[1].needs = LEVELS end
    for _, id in ipairs(M.ORDER) do
        if id ~= branch then
            local card = id .. "_plans"
            out[#out + 1] = { id = id, branch = id, level = top, weak = tier < top, cost = FORT.TOWERS[id].plan_cost, needs = id ~= "ballista" and Team(player, card) == 0 and card or nil }
        end
    end
    return out
end

-- "Wooden Ballista Spire", "Bombard Cannon"
function M.Name(branch, level)
    local t = FORT.TOWERS[branch]
    return t.level_names and t.level_names[level] or t.name
end

-- "74 damage every 1.3s, range 18. Hits everything near its target."
function M.Describe(branch, level)
    local t, r = FORT.TOWERS[branch], FORT.RULES
    local damage, wait = t.base_damage * (1 + r.tower_damage_per_level * (level - 1)), t.base_cd / (1 + r.tower_speed_per_level * (level - 1))
    return string.format("%d damage every %.1fs, range %d. %s", math.floor(damage + 0.5), wait, t.range,
        t.jump_hits and string.format("Jumps on to %d enemies.", t.jump_hits) or t.aoe and "Hits everything near its target." or "Hits one enemy.")
end

return M
