-- scripts/weapon_work.lua
-- Weapons that also work like a tool: the Halberd chops trees, the Sledgehammer mines rocks. With the matching tool in
-- the free hand, both work together. The server knows the held weapon from auto_attacker; a client from the build state it was sent.

local WEAPONS = require("defs/weapons").WEAPONS

local JOBS = {
    { action = "CHOP", target = "CHOP_workable", tool = "CHOP_tool", power = "chop_power", bonus = "axe_bonus" },
    { action = "MINE", target = "MINE_workable", tool = "MINE_tool", power = "mine_power", bonus = "pickaxe_bonus" },
}
local M = { JOBS = JOBS }

local function HeldWeapon(player)
    local attacker = player.components.auto_attacker
    if attacker then return not attacker.form and WEAPONS[attacker.held] or nil end -- claws are no tool
    for _, entry in ipairs(player._bastion_build or {}) do
        if entry.kind == "weapon" and not entry.inactive then return WEAPONS[entry.id] end
    end
end

local function HasTool(player, job)
    local inventory = player.components.inventory or (player.replica and player.replica.inventory)
    local item = inventory and inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
    return item ~= nil and item:HasTag(job.tool)
end

-- The job the weapon itself has to do, because there is no tool for it in the free hand
function M.Job(player)
    local def = HeldWeapon(player)
    for _, job in ipairs(JOBS) do
        if def and def[job.power] and not HasTool(player, job) then return job end
    end
end

-- How many strokes of the tool one stroke is worth
function M.Power(player, job)
    local def = HeldWeapon(player)
    if def == nil or def[job.power] == nil then return 1 end
    return HasTool(player, job) and 1 + def[job.bonus] or def[job.power]
end

-- Clicking a tree or rock. Runs on the server and on clients.
function M.SceneAction(inst, doer, actions, right)
    local job = not right and M.Job(doer)
    if job and inst:HasTag(job.target) then actions[#actions + 1] = ACTIONS[job.action] end
end

-- The action button (space bar): DST looks for trees and rocks only with the tool in hand, so this adds them for the weapon.
function M.PatchController(controller)
    local GetAction = controller.GetActionButtonAction
    function controller:GetActionButtonAction(force_target)
        local action, player = GetAction(self, force_target), self.inst
        local job = M.Job(player)
        if job == nil then return action end
        local enabled, hud = self:IsEnabled()
        if (not enabled and not hud) or self:IsBusy() or self:IsDoingOrWorking()
            or (not self.ismastersim and (self.remote_controls[CONTROL_ACTION] or 0) > 0) then return action end
        local target
        if force_target then
            target = action == nil and force_target:HasTag(job.target) and player:IsNear(force_target, 6) and force_target or nil
        else
            local x, y, z = player.Transform:GetWorldPosition()
            target = TheSim:FindEntities(x, y, z, self.directwalking and 3 or 6, { job.target }, { "INLIMBO", "NOCLICK", "fire", "smolder" })[1]
        end
        if target == nil then return action end
        if action and action.target and player:GetDistanceSqToInst(action.target) <= player:GetDistanceSqToInst(target) then return action end
        return BufferedAction(player, target, ACTIONS[job.action])
    end
end

return M
