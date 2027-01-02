-- scripts/dread.lua
-- Server only, once a second: players close to a monster with "dread" in defs/enemies.lua, such as the Crawling Horror, walk slower.
-- Several of them do not add up.

local ENEMIES = require("defs/enemies").ENEMIES

local FURTHEST = 0
for _, stats in pairs(ENEMIES) do FURTHEST = math.max(FURTHEST, stats.dread_radius or 0) end

local M = {}

function M.Slow(x, z, grid)
    local slow = 0
    for _, e in ipairs(grid:QueryRadius(x, z, FURTHEST)) do
        local stats = e.components.horde_unit and e.components.horde_unit.stats -- none: a wild creature
        if stats and stats.dread_slow then
            local ex, _, ez = e.Transform:GetWorldPosition()
            if (ex - x) ^ 2 + (ez - z) ^ 2 <= stats.dread_radius ^ 2 then slow = math.max(slow, stats.dread_slow) end
        end
    end
    return slow
end

function M.Tick(world)
    for _, p in ipairs(AllPlayers) do
        if p:IsValid() and p.components.locomotor then
            local x, _, z = p.Transform:GetWorldPosition()
            local slow = M.Slow(x, z, world.components.spatial_grid)
            if slow ~= (p._st_dread or 0) then
                p._st_dread = slow
                p.components.locomotor:SetExternalSpeedMultiplier(p, "bastion_dread", 1 - slow)
            end
        end
    end
end

return M
