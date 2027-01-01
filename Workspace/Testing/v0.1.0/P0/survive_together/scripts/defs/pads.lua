-- scripts/defs/pads.lua
-- Where everything stands. Prices, health and tower stats are in defs/fortress.lua (from manifests/fortress.json).

-- The fortress is a square of 6x6 ground tiles (4 units each) without its corner tiles: 32 tiles.
-- Its centre is the point where four tiles meet. Towers stand in the four missing corners.
-- A wall is 6 units long and a gate 4. rot turns a piece, for a tower the wall pieces that join it to the walls.
local FORTRESS = {
    start_tier = 1,   -- level of walls, gates and towers in a new world. 0 starts them as ruins to repair
    wall = 12,        -- distance from the centre to the line of walls, on both axes
    tiles = 6,        -- tiles along each side
    floor = "DESERT_DIRT",
    clear = 13,       -- trees and boulders closer than this on both axes are removed
    box = { dx = 5, dz = -5 }, -- the storage box
    pads = {
        { type = "GATE",    dx = 0,   dz = 12 },
        { type = "GATE",    dx = 0,   dz = -12 },
        { type = "GATE",    dx = 12,  dz = 0,   rot = 90 },
        { type = "GATE",    dx = -12, dz = 0,   rot = 90 },
        { type = "WALL",    dx = 5,   dz = 12 },
        { type = "WALL",    dx = -5,  dz = 12 },
        { type = "WALL",    dx = 5,   dz = -12 },
        { type = "WALL",    dx = -5,  dz = -12 },
        { type = "WALL",    dx = 12,  dz = 5,   rot = 90 },
        { type = "WALL",    dx = 12,  dz = -5,  rot = 90 },
        { type = "WALL",    dx = -12, dz = 5,   rot = 90 },
        { type = "WALL",    dx = -12, dz = -5,  rot = 90 },
        { type = "TOWER",   dx = 10,  dz = 10,  branch = "ballista" },
        { type = "TOWER",   dx = -10, dz = -10, branch = "pylon" },
        { type = "TOWER",   dx = 10,  dz = -10, rot = 90, branch = "bombard" },
        { type = "TOWER",   dx = -10, dz = 10,  rot = 90, branch = "sawkeep" },
        { type = "ECONOMY", dx = 5,   dz = 5 },
        { type = "ECONOMY", dx = -5,  dz = -5 },
        -- Outside the walls: more risk, more income
        { type = "ECONOMY", dx = 22,  dz = 7 },
        { type = "ECONOMY", dx = -22, dz = -7 },
    },
}

return { FORTRESS = FORTRESS }
