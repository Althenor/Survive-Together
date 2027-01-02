-- scripts/see_through.lua
-- Client only: walls and towers between the camera and the player fade, so you can walk along the inside of the walls
-- and still see yourself.

local FADED, STEP, INTERVAL = 0.35, 0.15, 0.06
local SEARCH = 13
-- How far behind a piece it still covers the player, and how far to the side, in units
local REACH = { WALL = { 3.6, 1.5 }, GATE = { 4.2, 1.5 }, TOWER = { 5.2, 2.0 }, KEEP = { 11, 4.2 }, BOX = { 1.8, 1.2 }, HUT = { 3.6, 1.9 } }

local Lookout = require("lookout")

local alphas, wait = {}, 0 -- alphas: [piece] = how visible it is now, for all that are not fully visible
local M = { FADED = FADED, alphas = alphas }

-- down and right: directions on the ground that point down and right on the screen
function M.Covers(kind, px, pz, x, z, down, right)
    local reach = REACH[kind]
    if reach == nil then return false end
    local dx, dz = px - x, pz - z -- from the player to the piece
    local front = dx * down.x + dz * down.z
    return front > 0 and front < reach[1] and math.abs(dx * right.x + dz * right.z) < reach[2]
end

function M.Update(player, dt)
    wait = wait - dt
    if wait > 0 or TheCamera == nil then return end
    wait = INTERVAL
    local x, _, z = player.Transform:GetWorldPosition()
    local down, right, covering = TheCamera:GetDownVec(), TheCamera:GetRightVec(), {}
    for _, pad in ipairs(TheSim:FindEntities(x, 0, z, SEARCH, { "bastion_pad" })) do
        local bp = pad.components.bastion_pad
        if bp then
            bp:ForEachPiece(function(piece, kind)
                local px, _, pz = piece.Transform:GetWorldPosition()
                if not (kind == "KEEP" and Lookout.IsUp(player)) and M.Covers(kind, px, pz, x, z, down, right) then
                    covering[piece] = true
                    alphas[piece] = alphas[piece] or 1
                end
            end)
        end
    end
    for piece, alpha in pairs(alphas) do
        alpha = covering[piece] and math.max(FADED, alpha - STEP) or alpha + STEP
        if not piece:IsValid() then
            alphas[piece] = nil
        elseif alpha >= 1 then
            alphas[piece] = nil
            piece.AnimState:OverrideMultColour()
        else
            alphas[piece] = alpha
            piece.AnimState:OverrideMultColour(1, 1, 1, alpha)
        end
    end
end

return M
