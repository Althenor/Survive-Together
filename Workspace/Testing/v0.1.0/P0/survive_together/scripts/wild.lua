-- scripts/wild.lua
-- DST's own creatures that attack a player, such as bees, a Treeguard or an angry beefalo: for as long as they do, weapons, skills and
-- towers hit them like any monster. Creatures that leave the players alone are never hit. They keep DST's own loot and give no experience or gold.

local RANGE = 25   -- around every player
local FORGET = 4   -- seconds after it last went for a player

local angry = {} -- [creature] = when it was last seen going for a player
local M = { angry = angry }

function M.IsAngry(creature)
    local combat, health = creature.components.combat, creature.components.health
    return combat ~= nil and health ~= nil and not health:IsDead() and creature.components.horde_unit == nil
        and combat.target ~= nil and combat.target:IsValid() and combat.target:HasTag("player")
end

-- Server, twice a second
function M.Tick(world)
    local grid, now = world.components.spatial_grid, GetTime()
    for _, p in ipairs(AllPlayers) do
        if p:IsValid() then
            local x, _, z = p.Transform:GetWorldPosition()
            for _, creature in ipairs(TheSim:FindEntities(x, 0, z, RANGE, { "_combat" }, { "INLIMBO", "player" })) do
                if M.IsAngry(creature) then
                    if angry[creature] == nil then
                        creature.st_wild = true
                        grid:Register(creature)
                    end
                    angry[creature] = now
                end
            end
        end
    end
    for creature, seen in pairs(angry) do
        if now - seen > FORGET or not creature:IsValid() or creature:IsInLimbo() or creature.components.health:IsDead() then
            angry[creature] = nil
            grid:Unregister(creature)
        end
    end
end

return M
