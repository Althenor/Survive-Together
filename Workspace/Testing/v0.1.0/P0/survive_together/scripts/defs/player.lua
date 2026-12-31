-- scripts/defs/player.lua
return {
    -- Multipliers for every player while the Citadel is destroyed; it is rebuilt at dawn
    FALLEN = { damage = 0.75, speed = 0.85, hunger = 1.5 },
    HEAL_PER_HUNGER = 0.5,  -- eating heals this much for each point of hunger the food restores
    RESPAWN_SECONDS = 60,   -- a dead player returns at the Citadel after this long (placeholder rule)
    RESPAWN_HUNGER = 0.5,   -- and with at least this share of hunger, so starving once does not repeat forever
}
