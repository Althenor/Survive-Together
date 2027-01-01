-- scripts/defs/pads.lua
-- Where everything stands. Prices, health and tower stats are in defs/fortress.lua (from manifests/fortress.json).

-- The fortress is a square of 6x6 ground tiles (4 units each).
-- Its centre is the point where four tiles meet. Towers stand on the four corners of the wall.
-- A wall is 6 units long and a gate 4. rot turns a piece; a tower turns with its weapon to the outside.
local FORTRESS = {
    start_tier = 1,   -- level of walls, gates and towers in a new world. 0 starts them as ruins to repair
    wall = 12,        -- distance from the centre to the line of walls, on both axes
    tiles = 6,        -- tiles along each side
    floor = "DESERT_DIRT",
    clear = 13,       -- trees and boulders closer than this on both axes are removed
    box = { dx = 5, dz = -5 }, -- the storage box; the treasure box stands opposite
    stall = { dx = 7, dz = 4.5 }, hearth = { dx = -7, dz = -4.5 }, -- built when somebody picks their card
    spawn = { dx = 0, dz = -5 }, -- where players arrive, in front of the Keep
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
        { type = "TOWER",   dx = 11,  dz = 11,  branch = "ballista" },
        { type = "TOWER",   dx = -11, dz = -11, rot = 180, branch = "pylon" },
        { type = "TOWER",   dx = 11,  dz = -11, rot = 90, branch = "bombard" },
        { type = "TOWER",   dx = -11, dz = 11,  rot = 270, branch = "sawkeep" },
        { type = "TREASURY", dx = -5, dz = 5 },
        { type = "ECONOMY", dx = 4,   dz = 8.5 },
        { type = "ECONOMY", dx = -4,  dz = -8.5 },
        -- Outside the walls: more risk, more income
        { type = "ECONOMY", dx = 22,  dz = 7 },
        { type = "ECONOMY", dx = -22, dz = -7 },
    },
}

return { FORTRESS = FORTRESS }
