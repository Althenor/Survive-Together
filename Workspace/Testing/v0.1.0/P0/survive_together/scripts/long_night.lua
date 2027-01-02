-- scripts/long_night.lua
-- Dawn waits while a wave boss is alive: DST's clock stops two seconds before the end of the night. Server only.
-- Clients wait at the end of a part of the day for the server anyway.

local DEFS = require("defs/enemies")
local Bosses = require("wave_bosses")

local LAST = 2 -- seconds of the night that are left while it waits

local M = {}

-- How much time passes for the clock. left: seconds until dawn
function M.Step(dt, left, is_night, bosses)
    if not is_night or bosses == 0 then return dt, false end
    local most = math.max(0, left - LAST)
    return math.min(dt, most), dt >= most
end

function M.Patch(clock)
    if not (TheWorld and TheWorld.ismastersim) then return end
    local OnUpdate = clock.OnUpdate
    local waiting = false
    function clock:OnUpdate(dt)
        local bosses = TheWorld.state.isnight and Bosses.Living() or {}
        local step, waits = M.Step(dt, self:GetTimeUntilPhase("day"), TheWorld.state.isnight, #bosses)
        if waits and not waiting then
            TheNet:Announce(string.format("Dawn waits until the %s falls!", DEFS.ENEMIES[bosses[1].components.horde_unit.id].name))
        end
        waiting = waits
        return OnUpdate(self, step)
    end
    clock.LongUpdate = clock.OnUpdate
end

return M
