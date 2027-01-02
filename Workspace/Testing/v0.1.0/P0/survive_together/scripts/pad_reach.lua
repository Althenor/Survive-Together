-- scripts/pad_reach.lua
-- The piece of the fortress that U works on: the nearest within reach. Used by the HUD's hint and by the server.

local REACH = 3
local HALF_SIZE = { CITADEL = 2.2 } -- solid, so it is measured from its side

local M = { FURTHEST = REACH + HALF_SIZE.CITADEL }

function M.Nearest(x, z, pads)
    local best, best_d = nil, REACH
    for _, pad in ipairs(pads) do
        local bp = pad:IsValid() and pad.components.bastion_pad
        if bp then
            local _, _, kind = bp:GetState()
            local px, _, pz = pad.Transform:GetWorldPosition()
            local d = math.sqrt((px - x) ^ 2 + (pz - z) ^ 2) - (HALF_SIZE[kind] or 0)
            if d < best_d then best, best_d = pad, d end
        end
    end
    return best, best_d
end

-- Works on server and client
function M.Find(player)
    local x, _, z = player.Transform:GetWorldPosition()
    local pad, d = M.Nearest(x, z, TheSim:FindEntities(x, 0, z, M.FURTHEST, { "bastion_pad" }))
    if pad then return pad.components.bastion_pad, d end
end

-- A standing tower, for the tower panel
function M.Tower(player)
    local pad = M.Find(player)
    if pad == nil then return end
    local tier, destroyed, kind = pad:GetState()
    return kind == "TOWER" and tier > 0 and not destroyed and pad or nil
end

return M
