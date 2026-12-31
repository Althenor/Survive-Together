-- scripts/defs/characters.lua
-- Character passives. These three come first; the other characters follow once these are balanced (TODO-11).
-- "component" is added to the player and runs the passive.
return {
    wilson = {
        component = "bastion_beard",
        name = "Beard of Preparation",
        icon = "beardhair",
        colour = { 0.72, 0.56, 0.38, 1 },
        levels = 3,         -- one per night survived; DST has three beard sizes
        armor_per_level = 5,
        max_health_per_level = 15,
    },
    willow = {
        component = "bastion_firestarter",
        name = "Firestarter",
        icon = "lighter",
        colour = { 1.0, 0.45, 0.15, 1 },
        blast_share = 0.35, -- of the hit that killed the enemy
        blast_radius = 2.6,
    },
    wolfgang = {
        component = "bastion_berserk",
        name = "Berserk",
        icon = "dumbbell",
        colour = { 0.85, 0.30, 0.25, 1 },
        -- Strength runs from 0 to 100. He rests at 50, and DST draws him bigger from 75.
        rest = 50,
        gain_per_kill = 4,
        calm_after = 4,     -- seconds without a kill before strength fades
        fade_per_second = 5,
        -- Both grow evenly with strength, from nothing at rest to this at 100
        damage_at_full = 0.60, -- multiplies all his damage, on top of every other bonus
        slow_at_full = 0.12,   -- movement speed lost
    },
}
