name = "Survive Together (Dev)"
description = [[Gather by day, defend the Fortress by night, together.

Your weapons attack on their own. Level up to pick new weapons, skills and fortress upgrades, build walls and towers, and beat the bosses.

Host a new world with the game mode "Survive Together", without caves.]]
author = "SurviveTogether"
version = "0.1.0-dev"

forumthread = ""
api_version = 10

icon_atlas = "modicon.xml"
icon = "modicon.tex"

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
}
