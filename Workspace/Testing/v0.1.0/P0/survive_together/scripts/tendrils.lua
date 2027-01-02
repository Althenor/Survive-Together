-- scripts/tendrils.lua
-- The Other Side, Winona's unique skill: an attack sometimes makes tendrils grow around its target. They hold monsters and players
-- until they are destroyed. One tendril: components/bastion_tendril.lua, its looks: prefabs/st_tendril.lua. Server only.

local POWERUPS = require("defs/powerups")
local DEF = POWERUPS.the_other_side

local KEEP_CLEAR = 3.6 -- none grows in the Keep
local STAGGER = 0.06   -- seconds from one to the next
local SHAPES = { { "line", 3, 9 }, { "square", 4, 4 }, { "square", 9, 9 }, { "rectangle", 6, 6 }, { "rectangle", 8, 8 } }

local M = {}

function M.Chance(procs)
    return DEF.tendril_chance + procs:GetPower("green_thumbscrew") * POWERUPS.green_thumbscrew.tendril_chance_per_stack
end

function M.Health(procs)
    return DEF.tendril_health * (1 + procs:GetPower("miracle_grudge") * POWERUPS.miracle_grudge.tendril_health_per_stack)
end

-- Where n tendrils stand: { { along, across }, ... } around the middle, in steps. A line lies across the attack.
function M.Places(shape, n)
    local columns = shape == "line" and n or shape == "square" and math.ceil(math.sqrt(n)) or math.ceil(n / 2)
    local rows, out = math.ceil(n / columns), {}
    for i = 0, n - 1 do
        local row = math.floor(i / columns)
        local wide = row == rows - 1 and n - row * columns or columns -- the last row may be shorter
        out[#out + 1] = { row - (rows - 1) / 2, i % columns - (wide - 1) / 2 }
    end
    return out
end

-- The shape of one patch and how many tendrils it has. random: 0 to 1, math.random unless given
function M.Roll(procs, random)
    random = random or math.random
    local shape = SHAPES[math.min(#SHAPES, 1 + math.floor(random() * #SHAPES))]
    local n = math.min(shape[3], shape[2] + math.floor(random() * (shape[3] - shape[2] + 1)))
    return shape[1], n + procs:GetPower("invasive_species") * POWERUPS.invasive_species.tendrils_per_stack
end

-- The patches of this player that still stand
local function Standing(player)
    local out = {}
    for _, patch in ipairs(player.st_patches or {}) do
        for _, t in ipairs(patch) do
            if t:IsValid() and t.components.bastion_tendril:Alive() then out[#out + 1] = patch break end
        end
    end
    player.st_patches = out
    return out
end

-- Around (x, z), for an attack that came along (ux, uz)
function M.Grow(player, x, z, ux, uz, shape, n)
    local patch, health = {}, M.Health(player.components.proc_engine)
    for i, at in ipairs(M.Places(shape, n)) do
        local along, across = at[1] * DEF.tendril_gap, at[2] * DEF.tendril_gap
        local px, pz = x + ux * along - uz * across, z + uz * along + ux * across
        local cx, cz = TheWorld.bastion_anchor_x or 1e6, TheWorld.bastion_anchor_z or 1e6
        if TheWorld.Map:IsPassableAtPoint(px, 0, pz) and (px - cx) ^ 2 + (pz - cz) ^ 2 > KEEP_CLEAR ^ 2 then
            local t = SpawnPrefab("st_tendril")
            t.Transform:SetPosition(px, 0, pz)
            t.components.bastion_tendril:Grow(health, i * STAGGER)
            patch[#patch + 1] = t
        end
    end
    local patches = Standing(player)
    patches[#patches + 1] = patch
    return patch
end

-- After every attack of hers, whatever the weapon
function M.Try(player, px, pz, tx, tz, random)
    random = random or math.random
    local procs = player.components.proc_engine
    if procs:GetPower("the_other_side") <= 0 or random() >= M.Chance(procs) or #Standing(player) >= DEF.tendril_patches then return end
    local dx, dz = tx - px, tz - pz
    local len = math.sqrt(dx * dx + dz * dz)
    if len < 0.001 then dx, dz, len = 1, 0, 1 end
    return M.Grow(player, tx, tz, dx / len, dz / len, M.Roll(procs, random))
end

-- Fire struck here. Nothing from the other side likes it.
function M.FireAt(x, z, reach)
    for _, t in ipairs(TheWorld.st_tendrils or {}) do
        if t:IsValid() then
            local px, _, pz = t.Transform:GetWorldPosition()
            if (px - x) ^ 2 + (pz - z) ^ 2 <= reach ^ 2 then t.components.bastion_tendril:TakeDamage(DEF.tendril_fire) end
        end
    end
end

-- The tendril that holds this player, or nil
function M.Holding(player)
    local t = player.st_tendril
    return t and t:Alive() and t or nil
end

return M
