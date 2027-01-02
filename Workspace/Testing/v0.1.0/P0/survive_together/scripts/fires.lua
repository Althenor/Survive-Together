-- scripts/fires.lua
-- Torch Stands and Campfires that players have placed: TheWorld.bastion_fires holds them. Used on the server.

local RULES = require("defs/enemies").FIRES

local M = {}

local function Each(fn)
    for _, fire in ipairs(TheWorld and TheWorld.bastion_fires or {}) do
        if fire:IsValid() then
            local x, _, z = fire.Transform:GetWorldPosition()
            fn(fire, x, z)
        end
    end
end

-- The closest one, and how far away it is. only: "torch_stand" leaves out campfires
function M.Nearest(x, z, reach, only)
    local best, best_d2 = nil, (reach or 1e6) ^ 2
    Each(function(fire, fx, fz)
        local d2 = (fx - x) ^ 2 + (fz - z) ^ 2
        if d2 < best_d2 and (only == nil or fire.components.bastion_fire.id == only) then best, best_d2 = fire, d2 end
    end)
    return best, best and math.sqrt(best_d2)
end

-- More damage from towers for an enemy in the light of a Torch Stand. Several lights do not add up.
function M.TowerWeakness(target)
    local most = 0
    if TheWorld == nil or TheWorld.bastion_fires == nil or #TheWorld.bastion_fires == 0 then return most end
    local x, _, z = target.Transform:GetWorldPosition()
    Each(function(fire, fx, fz)
        local def = fire.components.bastion_fire.def
        if def.tower_weakness and (fx - x) ^ 2 + (fz - z) ^ 2 <= def.light_radius ^ 2 then most = math.max(most, def.tower_weakness) end
    end)
    return most
end

-- The chance that a monster of this wave goes for the nearest fire, of either kind
function M.Chance(wave)
    return math.max(0, math.min(RULES.fire_aggro_max, RULES.fire_aggro_per_wave * (wave - RULES.fire_aggro_from_wave + 1)))
end

-- What a new monster goes for: true for the nearest fire, "torch_stand" for torches only, or false. roll: 0 to 1
function M.Roll(wave, roll)
    local chance = M.Chance(wave)
    return roll < chance or roll < chance * RULES.torch_aggro_mult and "torch_stand"
end

return M
