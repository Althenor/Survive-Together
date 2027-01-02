-- scripts/embers.lua
-- The fire a Red Hound leaves behind: players who touch it catch fire, and hay or wood next to it may too. Server only.

local WallFire = require("wall_fire")
local Lookout = require("lookout")
local Damage = require("damage")

local TICK, NEXT_TO = 0.5, 3.5 -- NEXT_TO: how far the middle of a piece of wall may be away

local M = {}

-- stats: the monster's entry in defs/enemies.lua. roll: 0 to 1, random unless given
function M.Leave(id, stats, x, z, roll)
    TheWorld:QueueBastionAttack(id, x - 0.9, z, x + 0.9, z, true)
    local left, task = math.floor(stats.embers_seconds / TICK + 0.5), nil
    task = TheWorld:DoPeriodicTask(TICK, function()
        for _, player in ipairs(AllPlayers) do
            if player:IsValid() and player.components.bastion_burning and not Lookout.IsUp(player) then
                local px, _, pz = player.Transform:GetWorldPosition()
                if (px - x) ^ 2 + (pz - z) ^ 2 <= stats.embers_radius ^ 2 then player.components.bastion_burning:Ignite(0) end
            end
        end
        left = left - 1
        if left <= 0 then task:Cancel() end
    end)

    if (roll or math.random()) >= stats.embers_wall_chance * Damage.Rain() then return false end
    local nearest, best = nil, NEXT_TO ^ 2
    for _, pad in ipairs(TheWorld.bastion_pads or {}) do
        local bp = pad:IsValid() and pad.components.bastion_pad
        if bp and bp.pad_type ~= "CITADEL" and not bp.is_destroyed and WallFire.Material(bp) then
            local px, _, pz = pad.Transform:GetWorldPosition()
            local d2 = (px - x) ^ 2 + (pz - z) ^ 2
            if d2 <= best then nearest, best = bp, d2 end
        end
    end
    return nearest ~= nil and WallFire.Ignite(nearest)
end

return M
