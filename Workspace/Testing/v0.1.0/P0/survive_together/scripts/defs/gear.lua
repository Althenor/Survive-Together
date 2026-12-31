-- scripts/defs/gear.lua
-- Everything the Forge can make. This replaces DST's own recipes.
-- costs[n] is the price of level n. Supplies have one price and can be made again and again.

local GEAR = {
    log_suit = {
        name = "Log Suit", icon = "armorwood", group = "Armour", armor_per_level = 25,
        costs = { { log = 4, cutgrass = 4 }, { log = 8, rocks = 6 }, { log = 10, rocks = 14 } },
    },
    stone_helmet = {
        name = "Stone Helmet", icon = "cookiecutterhat", group = "Armour", max_health_per_level = 25,
        costs = { { rocks = 4, twigs = 2 }, { rocks = 8, twigs = 4 }, { rocks = 14, flint = 4 } },
    },
    honed_edge = {
        name = "Honed Edge", icon = "spear", group = "Weapon upgrade", might_per_level = 0.10,
        costs = { { flint = 2, rocks = 2 }, { flint = 5, rocks = 5 }, { flint = 8, rocks = 10 } },
    },
    quickdraw_rig = {
        name = "Quickdraw Rig", icon = "rope", group = "Weapon upgrade", attack_speed_per_level = 0.10,
        costs = { { twigs = 4, cutgrass = 4 }, { twigs = 8, cutgrass = 8 }, { twigs = 12, cutgrass = 12 } },
    },
    healing_salve = { name = "Healing Salve", icon = "healingsalve", group = "Supply", heal = 40, costs = { { cutgrass = 3 } } },
    axe = { name = "Axe", icon = "axe", group = "Tool", gives = "axe", gathers = "Chops trees for logs.", costs = { { twigs = 1, flint = 1 } } },
    pickaxe = { name = "Pickaxe", icon = "pickaxe", group = "Tool", gives = "pickaxe", gathers = "Mines boulders for rocks and flint.", costs = { { twigs = 2, flint = 2 } } },
}

for id, d in pairs(GEAR) do
    d.id = id
    d.levels = not (d.heal or d.gives) and #d.costs or nil -- nil means it never runs out
end

return {
    GEAR = GEAR,
    ORDER = { "log_suit", "stone_helmet", "honed_edge", "quickdraw_rig", "healing_salve", "axe", "pickaxe" },
}
