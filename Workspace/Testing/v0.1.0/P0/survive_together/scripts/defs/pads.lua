-- scripts/defs/pads.lua
-- Names and prices of everything built on a pad, and the starting fortress.
-- Walls, gates and towers cost gathered materials. Economy pads and the Citadel cost team gold.

local COSTS = {
    WALL    = { { log = 2 }, { rocks = 4 }, { rocks = 8, gold = 2 } },
    GATE    = { { log = 3 }, { rocks = 6 }, { rocks = 10, gold = 3 } },
    TOWER   = { { log = 4, rocks = 4 }, { log = 6, rocks = 8, gold = 3 }, { rocks = 14, gold = 6 } },
    ECONOMY = { { gold = 3 }, { gold = 5 }, { gold = 8 } },
    CITADEL = { {}, { gold = 10 }, { gold = 18 } },
}

local NAMES = { WALL = "wall", GATE = "gate", TOWER = "tower", ECONOMY = "treasure chest", CITADEL = "Citadel" }

-- The fortress is a square of 5x5 ground tiles (4 units each) without its corner tiles.
-- Towers stand in the four missing corners.
local FORTRESS = {
    start_tier = 1,   -- level of walls, gates and towers in a new world. 0 starts them as ruins to repair
    wall = 10,        -- distance from the centre to the line of walls, on both axes
    tiles = 2,        -- tiles from the centre to each side
    floor = "DESERT_DIRT",
    clear = 11,       -- trees and boulders closer than this on both axes are removed
    pads = {
        { type = "GATE",    dx = 0,   dz = 10 },
        { type = "GATE",    dx = 0,   dz = -10 },
        { type = "GATE",    dx = 10,  dz = 0,   rot = 90 },
        { type = "GATE",    dx = -10, dz = 0,   rot = 90 },
        { type = "WALL",    dx = 4,   dz = 10 },
        { type = "WALL",    dx = -4,  dz = 10 },
        { type = "WALL",    dx = 4,   dz = -10 },
        { type = "WALL",    dx = -4,  dz = -10 },
        { type = "WALL",    dx = 10,  dz = 4,   rot = 90 },
        { type = "WALL",    dx = 10,  dz = -4,  rot = 90 },
        { type = "WALL",    dx = -10, dz = 4,   rot = 90 },
        { type = "WALL",    dx = -10, dz = -4,  rot = 90 },
        { type = "TOWER",   dx = 8,   dz = 8,   branch = "ballista" },
        { type = "TOWER",   dx = -8,  dz = -8,  branch = "pylon" },
        { type = "TOWER",   dx = 8,   dz = -8,  branch = "bombard" },
        { type = "TOWER",   dx = -8,  dz = 8,   branch = "sawkeep" },
        { type = "ECONOMY", dx = 4,   dz = 4 },
        { type = "ECONOMY", dx = -4,  dz = -4 },
        -- Outside the walls: more risk, more income
        { type = "ECONOMY", dx = 18,  dz = 6 },
        { type = "ECONOMY", dx = -18, dz = -6 },
    },
}

return { COSTS = COSTS, NAMES = NAMES, FORTRESS = FORTRESS }
