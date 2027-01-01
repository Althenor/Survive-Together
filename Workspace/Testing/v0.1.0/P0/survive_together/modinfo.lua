name = "Survive Together (Dev)"
description = "Total conversion prototype: Vampire Survivors + DRG: Survivor + Megabonk + Thronefall Castle Defense for DST multiplayer."
author = "SurviveTogether"
version = "0.1.0-dev"

forumthread = ""
api_version = 10

dont_starve_compatible = false
reign_of_giants_compatible = false
dst_compatible = true

all_clients_require_mod = true
server_filter_only = false

game_modes = {
    {
        name = "survive_together",
        label = "Survive Together",
        settings = {
            level_type = "SURVIVAL",
            spawn_mode = "fixed",
            resource_renewal = false,
            ghost_sanity_drain = false,
            no_sanity = true, -- also after a revival, which would bring DST's shadow creatures
            ghost_enabled = false,
            revivable_corpse = true,
            spectator_corpse = true,
            portal_rez = false,
            no_crafting = true, -- replaced by the Forge
        },
    },
}

configuration_options = {
    {
        name = "hazard_level",
        label = "Hazard Level",
        hover = "Scales enemy HP, spawn rate, and active horde cap.",
        options = {
            {description = "Haz 1 (Standard)", data = 1},
            {description = "Haz 2 (Veteran)", data = 2},
            {description = "Haz 3 (Nightmare)", data = 3},
            {description = "Haz 4 (Hell)", data = 4},
        },
        default = 1,
    },
    {
        name = "horde_cap",
        label = "Max Active Enemies",
        hover = "Caps concurrent horde units for performance tuning.",
        options = {
            {description = "150 (Low-End PC)", data = 150},
            {description = "250 (Balanced)", data = 250},
            {description = "350 (Chaos)", data = 350},
        },
        default = 250,
    },
    {
        name = "card_seconds",
        label = "Level-Up Card Time",
        hover = "Seconds to pick one of three cards before a random one is chosen.",
        options = {
            {description = "10 seconds", data = 10},
            {description = "15 seconds", data = 15},
            {description = "20 seconds", data = 20},
            {description = "30 seconds", data = 30},
        },
        default = 15,
    },
    {
        name = "floating_damage_numbers",
        label = "Floating Damage Numbers",
        hover = "Experimental: test whether floating Overcrit numbers feel cool or cluttered.",
        options = {
            {description = "Off (Clean View)", data = "off"},
            {description = "Overcrits Only (Experimental)", data = "overcrits"},
            {description = "All Hits (Experimental)", data = "all"},
        },
        default = "off",
    },
}
