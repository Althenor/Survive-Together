-- scripts/walls.lua
-- Where the line of the fortress walls is, and what stands on it between two points.
-- Used for bites and melee weapons, which do not reach through a standing wall, and for the Butcher Mole, which brings down what it digs under.

local LINE = require("defs/pads").FORTRESS.wall

local M = { BLOCKS = { GATE = true, WALL = true, TOWER = true } }

-- margin: how far outside the line still counts as inside
function M.Inside(x, z, margin)
    local cx, cz = TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z
    return cx ~= nil and math.max(math.abs(x - cx), math.abs(z - cz)) < LINE + (margin or 0)
end

-- Whether this piece of the fortress is built of stone
local STONE_FROM = { GATE = 3, WALL = 3, TOWER = 3, TREASURY = 3, STORAGE = 3, CITADEL = 4 }
function M.IsStone(bp) return bp.tier >= (STONE_FROM[bp.pad_type] or 99) end

-- The parts of the way, 0 to 1, at which it enters and leaves the square. nil when it misses it.
function M.Crossing(x1, z1, x2, z2, margin)
    local cx, cz = TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z
    if cx == nil then return end
    local half, t0, t1 = LINE + (margin or 0), 0, 1
    for _, axis in ipairs({ { x1 - cx, x2 - x1 }, { z1 - cz, z2 - z1 } }) do
        local from, step = axis[1], axis[2]
        if math.abs(step) < 1e-6 then
            if math.abs(from) >= half then return end
        else
            local a, b = (-half - from) / step, (half - from) / step
            if a > b then a, b = b, a end
            t0, t1 = math.max(t0, a), math.min(t1, b)
        end
    end
    if t0 >= t1 then return end
    return t0, t1
end

-- The piece nearest to a point on the line covers it
local function PieceAt(x, z)
    local nearest, best_d2 = nil, 1e12
    for _, pad in ipairs(TheWorld.bastion_pads or {}) do
        if pad:IsValid() and M.BLOCKS[pad.components.bastion_pad.pad_type] then
            local px, _, pz = pad.Transform:GetWorldPosition()
            local d2 = (px - x) ^ 2 + (pz - z) ^ 2
            if d2 < best_d2 then nearest, best_d2 = pad, d2 end
        end
    end
    return nearest
end

-- The standing wall, gate or tower between two points, or nil. Rubble is a gap, and so is a gate while it is open, unless open_too.
function M.Between(x1, z1, x2, z2, open_too)
    local t0, t1 = M.Crossing(x1, z1, x2, z2)
    if t0 == nil then return end
    for _, t in ipairs({ t0, t1 }) do
        if t > 0 and t < 1 then
            local pad = PieceAt(x1 + (x2 - x1) * t, z1 + (z2 - z1) * t)
            local bp = pad and pad.components.bastion_pad
            if bp and bp.tier > 0 and not bp.is_destroyed and (open_too or not bp.is_open) then return pad end
        end
    end
end

return M
