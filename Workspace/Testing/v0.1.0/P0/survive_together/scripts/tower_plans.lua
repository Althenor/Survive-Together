-- scripts/tower_plans.lua
-- What can be done with a standing tower: the next level of a Ballista, or another type for a stone one.
-- Only the other types need a card, the plans. Everything costs gold nuggets and materials (defs/fortress.lua). Used by the tower panel and, for the real thing, by bastion_pad.lua.

local FORT = require("defs/fortress")
local FortUpgrades = require("fort_upgrades")

local M = { ORDER = { "ballista", "bombard", "pylon", "sawkeep" } }

-- Copies of a card in the whole team. Works on server and client.
local function Team(player, id)
    if TheWorld.ismastersim then return FortUpgrades.Stacks(id) end
    for _, entry in ipairs(player._bastion_build or {}) do
        if entry.kind == "powerup" and entry.id == id then return entry.owned end
    end
    return 0
end

-- Each: id ("level" or a type), branch, level, cost, and needs: the id of a card the team does not have yet.
-- A hay or wooden Ballista can only become the next one. Only a tower of stone can be rebuilt as another type.
function M.Options(pad, player)
    local tier, _, _, branch = pad:GetState()
    local costs = FORT.STRUCTURES.TOWER.costs
    if costs[tier + 1] then return { { id = "level", branch = branch, level = tier + 1, cost = costs[tier + 1] } } end
    local out = {}
    for _, id in ipairs(M.ORDER) do
        if id ~= branch then
            local card = id .. "_plans"
            out[#out + 1] = { id = id, branch = id, level = #costs, cost = FORT.TOWERS[id].plan_cost, needs = id ~= "ballista" and Team(player, card) == 0 and card or nil }
        end
    end
    return out
end

local BALLISTAS = { "st_ballista_hay", "st_ballista_wood" }
function M.Icon(branch, level) return branch == "ballista" and BALLISTAS[level] or "st_" .. branch end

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
