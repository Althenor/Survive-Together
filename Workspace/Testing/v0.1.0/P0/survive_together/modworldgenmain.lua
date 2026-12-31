-- modworldgenmain.lua
-- Purpose: Configures a flat, obstacle-free Bastion Arena worldgen layout for DST.
-- BUGFIX #3: Explicitly wires level.overrides.task_set = "bastion_arena_taskset" for forest survival worlds.

-- GLOBAL comes from Klei's mod environment (mods.lua); that environment has no _G.
local GLOBAL = GLOBAL
local AddLevelPreInitAny = AddLevelPreInitAny
local AddRoom = AddRoom
local AddTask = AddTask
local AddTaskSet = AddTaskSet
local WORLD_TILES = GLOBAL.WORLD_TILES

AddRoom("BastionArenaCenter", {
    colour = { r = 0.25, g = 0.65, b = 0.35, a = 0.5 },
    value = WORLD_TILES.GRASS,
    contents = {
        countprefabs = {
            multiplayer_portal = 1,
        },
        distributepercent = 0.01,
        distributeprefabs = {
            rock1 = 0.4,
            grass = 0.6,
        },
    },
})

AddRoom("BastionArenaOutskirts", {
    colour = { r = 0.55, g = 0.50, b = 0.30, a = 0.5 },
    value = WORLD_TILES.SAVANNA,
    contents = {
        distributepercent = 0.025,
        distributeprefabs = {
            rock1 = 0.5,
            rock2 = 0.3,
            sapling = 0.2,
        },
    },
})

AddTask("BastionArenaTask", {
    locks = {},
    keys_given = {},
    room_choices = {
        ["BastionArenaCenter"] = 1,
        ["BastionArenaOutskirts"] = 4,
    },
    room_bg = WORLD_TILES.GRASS,
    background_room = "BastionArenaOutskirts",
    colour = { r = 0.2, g = 0.7, b = 0.4, a = 1 },
})

AddTaskSet("bastion_arena_taskset", {
    name = "Bastion Arena",
    location = "forest",
    tasks = {
        "BastionArenaTask",
    },
    valid_start_tasks = {
        "BastionArenaTask",
    },
    set_pieces = {},
})

-- Wire custom arena taskset & suppress vanilla survival clutter on Forest worlds
AddLevelPreInitAny(function(level)
    if level == nil or level.location ~= "forest" then return end
    level.overrides = level.overrides or {}
    level.overrides.task_set = "bastion_arena_taskset"
    level.overrides.start_location = "default"
    level.overrides.boons = "never"
    level.overrides.touchstone = "never"
    level.overrides.traps = "never"
    level.overrides.hounds = "never"
    level.overrides.wildfires = "never"
    level.overrides.frograin = "never"
    level.overrides.meteorshowers = "never"
    level.overrides.petrification = "none"
    level.overrides.season_start = "autumn"
    level.overrides.autumn = "verylongseason"
end)
