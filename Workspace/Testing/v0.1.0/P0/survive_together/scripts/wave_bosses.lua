-- scripts/wave_bosses.lua
-- The boss of every tenth wave: when he comes, where, and who is alive. Server only, apart from the names in waves.lua.
-- What he does is in components/bastion_boss.lua, his numbers are in defs/enemies.lua.

local DEFS = require("defs/enemies")
local ENEMIES, RULES, SPAWNING = DEFS.ENEMIES, DEFS.BOSSES, DEFS.SPAWNING
local Waves = require("waves")
local Fires = require("fires")
local Lookout = require("lookout")

local M = {}

-- The bosses that are alive. The list lives on the world, so that it ends with it.
function M.Living()
    local out = {}
    for _, boss in ipairs(TheWorld.st_bosses or {}) do
        if boss:IsValid() and not boss.components.health:IsDead() and not boss.components.horde_unit.vanishing then out[#out + 1] = boss end
    end
    TheWorld.st_bosses = out
    return out
end

-- The part of the usual monsters that come while he lives
function M.Others() return #M.Living() > 0 and RULES.boss_others or 1 end

-- One monster of this wave. index: every second spider is a besieger. role: instead of the usual one
function M.Mob(id, x, z, index, role)
    local mob = SpawnPrefab("horde_" .. id)
    if mob == nil then return end
    mob.Transform:SetPosition(x, 0, z)
    local unit = mob.components.horde_unit
    unit.role = role or Waves.Role(id, index or 1)
    unit:SetStrength(Waves.Strength(Waves.Progress(TheWorld.bastion_wave)))
    unit.goes_for_fires = math.random() < Fires.Chance(TheWorld.bastion_wave)
    return mob
end

-- A point around the fortress from which he can walk to it: of a few tries, the one with the least water in the way
local function Place()
    local cx, cz, map = TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z, TheWorld.Map
    local best_x, best_z, most = nil, nil, -1
    for _ = 1, 16 do
        local angle = math.random() * 2 * math.pi
        local land = 0
        for step = 0, 10 do
            local r = SPAWNING.max_distance * (1 - step / 20)
            if map:IsPassableAtPoint(cx + math.cos(angle) * r, 0, cz + math.sin(angle) * r) then land = land + 1 elseif step == 0 then break end
        end
        if land > most then best_x, best_z, most = cx + math.cos(angle) * SPAWNING.max_distance, cz + math.sin(angle) * SPAWNING.max_distance, land end
    end
    return best_x, best_z
end

function M.Is(id) return ENEMIES[id] ~= nil and ENEMIES[id].wave_boss == true end

function M.Health(id, players) return ENEMIES[id].health * (1 + RULES.boss_health_more * math.max(0, players - 1)) end

-- health: how much he has in all, for the players there are unless given
function M.Spawn(id, x, z, health)
    local boss = SpawnPrefab("horde_" .. id)
    boss.Transform:SetPosition(x, 0, z)
    boss.components.health:SetMaxHealth(math.floor((health or M.Health(id, #AllPlayers)) + 0.5))
    boss.components.horde_unit.role = "SIEGER"
    local list = M.Living()
    list[#list + 1] = boss
    return boss
end

-- At nightfall. Returns the boss of this wave, or nil
function M.Come(wave)
    local id = Waves.Boss(wave)
    if id == nil then return end
    local x, z = Place()
    if x == nil then return end
    TheNet:Announce(string.format("The %s is coming for the Keep!", ENEMIES[id].name))
    return M.Spawn(id, x, z)
end

-- For the bar at the top: which boss, and the share of his health. 0 when there is none
function M.Shown()
    local living = M.Living()
    local boss = living[#living]
    if boss == nil then return 0, 0 end
    for i, id in ipairs(Waves.BOSSES) do
        if id == boss.components.horde_unit.id then return i, boss.components.health:GetPercent() end
    end
end

-- The player all hounds are after while a Varg hunts, or nil
function M.Prey()
    local hunt = TheWorld.st_hunt
    if hunt == nil then return end
    local p = hunt.player
    if GetTime() >= hunt.ends or not p:IsValid() or p.components.health:IsDead() or Lookout.IsUp(p) then
        TheWorld.st_hunt = nil
        if p:IsValid() and p.components.bastion_hexed then p.components.bastion_hexed:SetHunted(false) end
        return
    end
    return p
end

function M.Hunt(player, seconds)
    TheWorld.st_hunt = { player = player, ends = GetTime() + seconds }
    if player.components.bastion_hexed then player.components.bastion_hexed:SetHunted(true) end
    if player.components.talker then player.components.talker:Say("The hounds are after me!") end
end

return M
