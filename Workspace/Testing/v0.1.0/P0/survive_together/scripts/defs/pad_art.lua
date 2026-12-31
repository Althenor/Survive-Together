-- scripts/defs/pad_art.lua
-- Placeholder looks for build pads, made from DST's own buildings. All anim names were read from the game's anim files.
-- The bank/build pairs also drive the prefab's asset list.

local ART = {
    empty   = { bank = "gridplacer", build = "gridplacer", anim = "unit", scale = 1.8, ground = true },
    citadel = { bank = "winona_battery_placement", build = "winona_battery_placement", anim = "idle_small", scale = 2.6, ground = true },
    economy = { bank = "chest", build = "treasure_chest", anim = "closed", scale = 1.2 },
    -- Three pieces wide (scale 1.33 makes that 4 units): anim is the middle piece, side the outer two.
    -- Hay, wood and stone are levels 1, 2 and 3. A gate is a wall with a low middle.
    ruin = { bank = "wall", build = "wall_stone", anim = "broken", side = "broken", broken = "broken", scale = 1.33 },
    wall = {
        { bank = "wall", build = "wall_hay",   anim = "fullA", side = "fullA", broken = "broken", scale = 1.33 },
        { bank = "wall", build = "wall_wood",  anim = "fullA", side = "fullA", broken = "broken", scale = 1.33 },
        { bank = "wall", build = "wall_stone", anim = "fullA", side = "fullA", broken = "broken", scale = 1.33 },
    },
    gate = {
        { bank = "wall", build = "wall_hay",   anim = "onequarter", side = "fullA", broken = "broken", scale = 1.33 },
        { bank = "wall", build = "wall_wood",  anim = "onequarter", side = "fullA", broken = "broken", scale = 1.33 },
        { bank = "wall", build = "wall_stone", anim = "onequarter", side = "fullA", broken = "broken", scale = 1.33 },
    },
    tower = {
        ballista = { bank = "winona_catapult",   build = "winona_catapult",   anim = "idle_nodir", scale = 1.0 },
        bombard  = { bank = "firefighter",       build = "firefighter",       anim = "idle_off",   scale = 1.0 },
        pylon    = { bank = "lightning_rod",     build = "lightning_rod",     anim = "idle",       scale = 0.9 },
        sawkeep  = { bank = "sculpting_station", build = "sculpting_station", anim = "idle",       scale = 0.7 },
    },
}

local M = { ART = ART }

M.MARKER_COLOUR = {
    TOWER   = { 0.45, 0.75, 1.0 },
    ECONOMY = { 1.0, 0.85, 0.25 },
    GATE    = { 0.55, 0.90, 0.55 },
    WALL    = { 0.72, 0.75, 0.72 },
    CITADEL = { 1.0, 0.90, 0.45 },
}

function M.Get(pad_type, branch, tier)
    if pad_type == "CITADEL" then return ART.citadel end
    if tier <= 0 then return (pad_type == "WALL" or pad_type == "GATE") and ART.ruin or ART.empty end
    if pad_type == "ECONOMY" then return ART.economy end
    if pad_type == "WALL" then return ART.wall[tier] or ART.wall[#ART.wall] end
    if pad_type == "GATE" then return ART.gate[tier] or ART.gate[#ART.gate] end
    return ART.tower[branch] or ART.tower.ballista
end

-- Anim files the pad prefabs must load (the wall bank lives in its own file).
M.ANIM_FILES = {
    "gridplacer", "winona_battery_placement", "treasure_chest", "wall", "wall_hay", "wall_wood", "wall_stone",
    "winona_catapult", "firefighter", "lightning_rod", "sculpting_station",
}

return M
