-- scripts/game_over.lua
-- How a run ends. The team wins when the Keep has stood through the last night (defs/enemies.lua, waves_to_win). Dawn puts a fallen Keep back up. Without the gold for that it is patched up for free, but only once:
-- when it falls again after that, the game is over.

local WAVES = require("defs/enemies").WAVES

local M = { FINE = 0, LAST_STAND = 1, OVER = 2, WON = 3 }

-- On the server. Clients read the same number from bastion_state.
function M.Stage() return TheWorld.st_stage or M.FINE end
function M.IsOver() return M.Stage() >= M.OVER end -- lost or won

local function Set(stage)
    TheWorld.st_stage = stage
    local state = TheWorld.net and TheWorld.net.components.bastion_state
    if state then state:SetStage(stage) end
end

function M.Resume(stage) Set(stage) end -- of a saved run

function M.LastStand() Set(M.LAST_STAND) end

local function Quiet()
    for _, mob in ipairs(TheSim:FindEntities(TheWorld.bastion_anchor_x, 0, TheWorld.bastion_anchor_z, 1000, { "horde_enemy" })) do mob:Remove() end
    for _, player in ipairs(AllPlayers) do
        player.components.health:SetInvincible(true)
        player.components.locomotor:Stop()
        if player.components.playercontroller then player.components.playercontroller:Enable(false) end
    end
end

-- The Keep has fallen. Returns true when that was the last time.
function M.OnFall()
    if M.Stage() ~= M.LAST_STAND then return false end
    Set(M.OVER)
    TheWorld:DoTaskInTime(0, Quiet) -- not now: a monster is in the middle of its bite
    return true
end

-- Dawn after this wave. Returns true when it was the last one.
function M.OnNightSurvived(wave)
    if wave < WAVES.waves_to_win or M.IsOver() then return false end
    Set(M.WON)
    TheWorld:DoTaskInTime(0, Quiet)
    return true
end

return M
