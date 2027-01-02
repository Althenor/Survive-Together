-- scripts/components/bastion_overtime.lua
-- Winona: towers near her work faster, and Ballistas shoot at what her Factory Arbalest has marked.
-- The towers ask for both in components/bastion_pad.lua. Her critical hits are harder on enemies that cannot get away.

local DEF = require("defs/characters").winona
local Bait = require("bait")

local Overtime = Class(function(self, inst) self.inst = inst end)

-- How much faster a tower at (x, z) shoots, as a factor
function Overtime.TowerSpeed(x, z)
    for _, player in ipairs(AllPlayers) do
        if player:IsValid() and player.components.bastion_overtime and not player.components.health:IsDead() then
            local px, _, pz = player.Transform:GetWorldPosition()
            if (px - x) ^ 2 + (pz - z) ^ 2 <= DEF.overtime_radius ^ 2 then return 1 + DEF.overtime_speed end
        end
    end
    return 1
end

-- def: the weapon that hit, in defs/weapons.lua. Marking again starts the time over
function Overtime.Mark(enemy, def)
    enemy.st_marked_until, enemy.st_mark_damage = GetTime() + def.mark_seconds, def.mark_damage
end

function Overtime.IsMarked(enemy) return (enemy.st_marked_until or 0) > GetTime() end

-- The marked enemy with the most health that a tower can shoot, or nil. filter: its shooting angle, or nil
function Overtime.Marked(x, z, range, filter)
    local best, most = nil, 0
    for _, enemy in ipairs(TheWorld.components.spatial_grid:QueryRadius(x, z, range, filter)) do
        if Overtime.IsMarked(enemy) and enemy.components.health.currenthealth > most then best, most = enemy, enemy.components.health.currenthealth end
    end
    return best
end

-- How much more a critical hit of hers does to this enemy. What counts most counts alone.
function Overtime.WeakSpot(enemy)
    local unit = enemy.components.horde_unit
    if unit == nil then return 0 end
    if unit.tendril then return DEF.weak_held end
    local stands = (unit.stun_timer or 0) > 0 or Bait.IsEating(unit)
    return math.max(stands and DEF.weak_other or 0, (unit.slow_mult or 1) < 1 and DEF.weak_slowed or 0)
end

return Overtime
