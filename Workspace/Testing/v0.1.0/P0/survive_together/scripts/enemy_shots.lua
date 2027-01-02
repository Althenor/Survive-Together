-- scripts/enemy_shots.lua
-- What monsters spit: the Spitter's acid and the Spider Queen's webs. Server only. Shots fly slowly enough to step aside, and
-- over walls. Clients draw the same flight by themselves (attack_fx.lua).

local STEP = 0.05
local WIDTH = 0.9 -- how close to its path a shot catches a player

local M = {}
local shots, task = {}, nil

-- shot: fx (its id in attack_fx.lua), x, z, ux, uz (direction, length 1), speed, range,
-- Catches(player), OnHit(player): for the first one in its way. OnEnd(): when it caught nobody
function M.Fire(shot)
    shot.gone = 0
    shots[#shots + 1] = shot
    TheWorld:QueueBastionAttack(shot.fx, shot.x, shot.z, shot.x + shot.ux * shot.range, shot.z + shot.uz * shot.range, true)
    if task == nil then task = TheWorld:DoPeriodicTask(STEP, function() M.Update(STEP) end) end
end

local function Caught(shot, x, z)
    for _, player in ipairs(AllPlayers) do
        local health = player:IsValid() and player.components.health
        if health and not health:IsDead() and (shot.Catches == nil or shot.Catches(player)) then
            local px, _, pz = player.Transform:GetWorldPosition()
            if (px - x) ^ 2 + (pz - z) ^ 2 <= WIDTH ^ 2 then return player end
        end
    end
end

function M.Update(dt)
    for i = #shots, 1, -1 do
        local shot = shots[i]
        shot.gone = math.min(shot.range, shot.gone + shot.speed * dt)
        local player = Caught(shot, shot.x + shot.ux * shot.gone, shot.z + shot.uz * shot.gone)
        if player or shot.gone >= shot.range then
            table.remove(shots, i)
            if player then shot.OnHit(player) elseif shot.OnEnd then shot.OnEnd() end
        end
    end
    if #shots == 0 and task then
        task:Cancel()
        task = nil
    end
end

return M
