-- scripts/scarecrow.lua
-- Suspicious Marble, put down outside the walls: monsters run from it and attack nothing near it (components/horde_unit.lua).
-- Inside the walls, or while it is carried, it does nothing. Server only. The radius is in defs/fortress.lua.

local RADIUS = require("defs/fortress").MARBLE.fear_radius
local Walls = require("walls")

local M = { IDS = { "sculpture_knighthead", "sculpture_bishophead", "sculpture_rooknose" } }
local marbles = {}

local function Works(marble)
    if not marble:IsValid() or marble:IsInLimbo() or marble.components.inventoryitem:IsHeld() then return false end
    local x, _, z = marble.Transform:GetWorldPosition()
    return not Walls.Inside(x, z)
end

function M.Add(marble)
    marbles[marble] = true
    marble:ListenForEvent("onremove", function() marbles[marble] = nil end)
    marble:ListenForEvent("ondropped", function()
        marble:DoTaskInTime(0.3, function()
            local x, y, z = marble.Transform:GetWorldPosition()
            local player = FindClosestPlayerInRangeSq(x, y, z, 16, true)
            if player and player.components.talker then
                player.components.talker:Say(Works(marble) and "No monster will dare to come near this!" or "In here it scares nobody. It belongs in front of the walls.")
            end
        end)
    end)
end

-- The nearest marble that scares whoever stands at (x, z): where it is, or nil. Nobody inside the walls is afraid.
function M.Near(x, z)
    local mx, mz, best = nil, nil, RADIUS ^ 2
    for marble in pairs(marbles) do
        if Works(marble) then
            local px, _, pz = marble.Transform:GetWorldPosition()
            local d2 = (px - x) ^ 2 + (pz - z) ^ 2
            if d2 < best then mx, mz, best = px, pz, d2 end
        end
    end
    if mx and not Walls.Inside(x, z) then return mx, mz end
end

return M
