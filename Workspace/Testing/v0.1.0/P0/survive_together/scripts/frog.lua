-- scripts/frog.lua
-- Kissing a frog heals, once a day for each player. The frog then runs off. The numbers are in defs/player.lua.

local RULES = require("defs/player").FROG

local M = {}

-- _st_frog_kissed: a netvar on every player, so that their own computer knows whether to offer the kiss
function M.CanKiss(player, target)
    return target ~= nil and target.prefab == "frog" and target:IsValid() and player._st_frog_kissed ~= nil and not player._st_frog_kissed:value()
        and not (player.replica.health and player.replica.health:IsDead()) and not (target.replica.health and target.replica.health:IsDead())
end

function M.Ready(player)
    if player._st_frog_kissed then player._st_frog_kissed:set(false) end
end

function M.SceneAction(inst, doer, actions, right)
    if not right and M.CanKiss(doer, inst) then actions[#actions + 1] = ACTIONS.ST_KISSFROG end
end

-- "Kiss" comes before everything else DST would offer for a click on a frog, such as attacking it with the axe in hand
function M.PatchPicker(picker)
    local GetLeftClickActions = picker.GetLeftClickActions
    function picker:GetLeftClickActions(position, target)
        local player = self.inst
        local controller = player.components.playercontroller
        if M.CanKiss(player, target) and player.replica.inventory:GetActiveItem() == nil
            and not controller:IsControlPressed(CONTROL_FORCE_ATTACK) and not controller:IsControlPressed(CONTROL_FORCE_INSPECT) then
            return self:SortActionList({ ACTIONS.ST_KISSFROG }, target)
        end
        return GetLeftClickActions(self, position, target)
    end
end

-- In this mode frogs never attack first, or nobody could get close enough
function M.Calm(frog)
    frog:RemoveTag("hostile")
    if frog.components.combat then frog.components.combat:SetRetargetFunction(nil, nil) end
end

-- Hops away in a random direction, over land if there is any
function M.Flee(frog)
    local x, _, z = frog.Transform:GetWorldPosition()
    local angle
    for _ = 1, 24 do -- a direction with land all the way
        angle = math.random() * 360
        local rad, free = math.rad(angle), true
        for far = 3, 18, 3 do free = free and TheWorld.Map:IsPassableAtPoint(x + math.cos(rad) * far, 0, z - math.sin(rad) * far) end
        if free then break end
    end
    if frog.components.sleeper and frog.components.sleeper:IsAsleep() then frog.components.sleeper:WakeUp() end
    frog.components.combat:SetTarget(nil)
    frog:StopBrain("st_kissed")
    frog.components.locomotor:SetExternalSpeedMultiplier(frog, "st_kissed", RULES.frog_run_speed)
    local run = frog:DoPeriodicTask(0.1, function()
        if not frog.components.health:IsDead() then frog.components.locomotor:RunInDirection(angle) end
    end, 0)
    frog:DoTaskInTime(RULES.frog_run_seconds, function()
        run:Cancel()
        frog.components.locomotor:RemoveExternalSpeedMultiplier(frog, "st_kissed")
        frog.components.locomotor:Stop()
        frog:RestartBrain("st_kissed")
    end)
end

local function Say(player, text)
    if player.components.talker then player.components.talker:Say(text) end
end

-- What the action does, on the server
function M.Kiss(player, frog)
    if not M.CanKiss(player, frog) then return false end
    local health = player.components.health
    if health:GetPercent() >= 1 then
        Say(player, "I feel fine. I'll save that kiss for later.")
        return true
    end
    player._st_frog_kissed:set(true)
    health:DoDelta(health.maxhealth * RULES.frog_heal, false, "frog_kiss")
    local x, _, z = player.Transform:GetWorldPosition()
    if TheWorld.QueueBastionAttack then TheWorld:QueueBastionAttack("frog_kiss", x, z, x, z) end
    if player.components.colouradder then
        player.components.colouradder:PushColour("st_frog_kiss", 0.35, 0.22, 0.12, 0)
        player:DoTaskInTime(1.2, function() player.components.colouradder:PopColour("st_frog_kiss") end)
    end
    Say(player, "Mwah! Not a prince, but I feel better.")
    -- Once the bending down is over
    player:DoTaskInTime(0.5, function() player:PushEvent("emote", { anim = "emoteXL_kiss", fx = false }) end)
    M.Flee(frog)
    return true
end

return M
