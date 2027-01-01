-- scripts/defs/pad_art.lua
-- How every part of the fortress looks. Everything but the treasure chest is our own drawing: art/README.md.
-- The builds also drive the prefab's asset list.

local WALLS = { "st_wall_hay", "st_wall_wood", "st_wall_stone" } -- levels 1, 2 and 3
local RUIN = "st_wall_stone" -- a wall or gate nobody has built yet

local HURT_TINT = { 0.74, 0.66, 0.62, 1 }
local RUIN_TINT = { 0.72, 0.62, 0.60, 1 }

-- Extra pieces next to the middle one: x along the wall, z across it
local WALL_PIECES  = { { -2.4, 0 }, { -1.2, 0 }, { 1.2, 0 }, { 2.4, 0 } }
local GATE_POSTS   = { { -1.5, 0 }, { 1.5, 0 } }
local TOWER_JOINTS = { { -1, 1 }, { 1, -1 } } -- close the gap between a tower and the walls beside it

local M = {
    PIECES = { WALL = WALL_PIECES, GATE = GATE_POSTS, TOWER = TOWER_JOINTS },
    ANIM_FILES = { "st_wall_hay", "st_wall_wood", "st_wall_stone", "st_towers", "st_plaza", "treasure_chest" },
}

-- The middle piece is bank, build and anim; side_build and side_anim are for the extra ones.
-- hurt: it still stands, but has lost more than half of its health
function M.Get(kind, branch, tier, destroyed, hurt)
    local wall = WALLS[tier] or (tier <= 0 and RUIN or WALLS[#WALLS])
    local broken = destroyed or tier <= 0
    if kind == "CITADEL" then -- a ring on the ground around the spawn portal
        return { bank = "st_plaza", build = "st_plaza", anim = "idle", ground = true, tint = destroyed and { 0.60, 0.25, 0.22, 1 } or nil }
    elseif kind == "WALL" then
        local anim = broken and "broken" or hurt and "hurt" or "full"
        return { bank = wall, build = wall, anim = anim, side_build = wall, side_anim = anim, tint = broken and RUIN_TINT or nil }
    elseif kind == "GATE" then
        return { bank = wall, build = wall, anim = broken and "broken" or "gate", side_build = wall,
            side_anim = broken and "broken" or hurt and "hurt" or "post", tint = broken and RUIN_TINT or hurt and HURT_TINT or nil }
    elseif kind == "ECONOMY" then
        if tier <= 0 then return { bank = "st_towers", build = "st_towers", anim = "sign" } end
        return { bank = "chest", build = "treasure_chest", anim = "closed", scale = 1.2, tint = destroyed and { 0.35, 0.20, 0.20, 0.9 } or nil }
    end
    return { bank = "st_towers", build = "st_towers", anim = broken and "ruins" or branch, side_build = wall,
        side_anim = broken and "broken" or hurt and "hurt" or "full", tint = broken and RUIN_TINT or hurt and HURT_TINT or nil }
end

return M
