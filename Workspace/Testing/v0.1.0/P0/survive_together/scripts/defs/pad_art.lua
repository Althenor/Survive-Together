-- scripts/defs/pad_art.lua
-- How every part of the fortress looks. Everything but the treasure chest is our own drawing: art/README.md.
-- The builds also drive the prefab's asset list.

local WALLS = { "st_wall_hay", "st_wall_wood", "st_wall_stone" } -- levels 1, 2 and 3
local RUIN = "st_wall_stone" -- a wall or gate nobody has built yet

local HURT_TINT = { 0.74, 0.66, 0.62, 1 }
local RUIN_TINT = { 0.72, 0.62, 0.60, 1 }

-- Walls, gates and towers are drawn once for every direction the camera can look from (Tools/draw_fort.py).
-- They are made of pieces: x along the wall, z across it, turn in degrees.
local WALL = { { x = -2.4 }, { x = -1.2 }, { x = 0 }, { x = 1.2 }, { x = 2.4 } }
local GATE = { { x = 0, door = true }, { x = -1.5 }, { x = 1.5 } }
-- A tower stands on a corner. The wall runs up to it from both sides.
local TOWER = { { x = 0, tower = true }, { x = -1.4, z = 1 }, { x = -2.4, z = 1 }, { x = 1, z = -1.4, turn = 90 }, { x = 1, z = -2.4, turn = 90 } }

local KEEP = { { x = 0, tower = true, stands = "KEEP", anim = "keep" } }
local KEEPS = { "st_keep_hay", "st_keep_mixed", "st_keep_wood", "st_keep_stone", "st_keep_gold" } -- levels 1 to 5
local KEEP_RUINS = { "st_keep_hay", "st_keep_hay", "st_keep_wood", "st_keep_stone", "st_keep_stone" }
local BALLISTAS = { "st_tower_ballista_hay", "st_tower_ballista_wood" } -- levels 1 and 2. All other towers are stone.
-- The two boxes: build and anim of levels 1 to 4. Every ruin is in the same file as what stood there.
local TREASURY = { { x = 0, stands = "BOX", box = { "treasury", "treasury_hut", "treasury_stone", "treasury_gold" } } }
local STORAGE = { { x = 0, stands = "BOX", box = { "storage", "storage_barn", "storage_stone", "storage_gold" } } }

local M = {
    PIECES = { WALL = WALL, GATE = GATE, TOWER = TOWER, CITADEL = KEEP, TREASURY = TREASURY, STORAGE = STORAGE },
    WALL_VIEWS = 4, -- a wall looks the same from both sides
    TOWER_VIEWS = 8,
    ANIM_FILES = { "st_wall_hay", "st_wall_wood", "st_wall_stone", "st_tower_ballista", "st_tower_ballista_hay", "st_tower_ballista_wood", "st_tower_bombard", "st_tower_pylon",
        "st_tower_sawkeep", "st_tower_ruins", "st_plot", "st_plaza", "st_keep_hay", "st_keep_mixed", "st_keep_wood", "st_keep_stone", "st_keep_gold", "st_treasury", "st_treasury_hut", "st_treasury_stone", "st_treasury_gold", "st_storage", "st_storage_barn",
        "st_storage_stone", "st_storage_gold", "treasure_chest" },
}

-- What is drawn on the spot of the pad itself: the Keep's ring of cobbles, or a treasure plot
function M.Get(kind, tier, destroyed)
    if kind == "CITADEL" then -- a ring on the ground around the Keep
        return { bank = "st_plaza", build = "st_plaza", anim = "idle", ground = true, scale = 1.3, tint = destroyed and { 0.60, 0.25, 0.22, 1 } or nil }
    elseif tier <= 0 then
        return { bank = "st_plot", build = "st_plot", anim = "sign" }
    end
    return { bank = "chest", build = "treasure_chest", anim = "closed", scale = 1.2, tint = destroyed and { 0.35, 0.20, 0.20, 0.9 } or nil }
end

-- One piece of a wall, gate or tower: build, anim (without the number of the view), number of views, tint.
-- hurt: it still stands, but has lost more than half of its health
function M.GetPiece(kind, piece, branch, tier, destroyed, hurt, open)
    local wall = WALLS[tier] or (tier <= 0 and RUIN or WALLS[#WALLS])
    local broken = destroyed or tier <= 0
    if kind == "CITADEL" then
        local level = math.max(1, math.min(#KEEPS, tier))
        return (broken and KEEP_RUINS or KEEPS)[level], broken and "keep_ruin" or "keep", M.TOWER_VIEWS, hurt and HURT_TINT or nil
    elseif piece.box then
        local look = piece.box[math.max(1, math.min(#piece.box, tier))]
        return "st_" .. look, look .. (broken and "_ruin" or ""), M.TOWER_VIEWS, hurt and HURT_TINT or nil
    elseif piece.tower and branch == "ballista" and BALLISTAS[tier] then
        return BALLISTAS[tier], broken and "ruins" or "ballista", M.TOWER_VIEWS, broken and RUIN_TINT or hurt and HURT_TINT or nil
    elseif piece.tower then
        return "st_tower_" .. (broken and "ruins" or branch), broken and "ruins" or branch, M.TOWER_VIEWS, broken and RUIN_TINT or hurt and HURT_TINT or nil
    elseif broken then
        return wall, "broken", M.WALL_VIEWS, RUIN_TINT
    elseif piece.door then
        return wall, open and "open" or "gate", M.WALL_VIEWS, hurt and HURT_TINT or nil
    end
    return wall, hurt and "hurt" or kind == "GATE" and "post" or "full", M.WALL_VIEWS, nil
end

return M
