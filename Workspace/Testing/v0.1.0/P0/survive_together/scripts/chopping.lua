-- scripts/chopping.lua
-- A weapon with chop_power (the Halberd) chops trees without an axe. With an axe in the free hand, both work together.
-- The server knows the held weapon from auto_attacker; a client from the build state it was sent.

local WEAPONS = require("defs/weapons").WEAPONS

local M = {}

local function HeldWeapon(player)
    if player.components.auto_attacker then return WEAPONS[player.components.auto_attacker.held] end
    for _, entry in ipairs(player._bastion_build or {}) do
        if entry.kind == "weapon" and not entry.inactive then return WEAPONS[entry.id] end
    end
end

local function HasAxe(player)
    local inventory = player.components.inventory or (player.replica and player.replica.inventory)
    local item = inventory and inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
    return item ~= nil and item:HasTag("CHOP_tool")
end

-- True when the weapon itself has to do the chopping
function M.CanChop(player)
    local def = HeldWeapon(player)
    return def ~= nil and def.chop_power ~= nil and not HasAxe(player)
end

-- How many axe strokes one stroke is worth
function M.Power(player)
    local def = HeldWeapon(player)
    if def == nil or def.chop_power == nil then return 1 end
    return HasAxe(player) and 1 + def.axe_bonus or def.chop_power
end

-- Clicking a tree. Runs on the server and on clients.
function M.SceneAction(inst, doer, actions, right)
    if not right and inst:HasTag("CHOP_workable") and M.CanChop(doer) then
        actions[#actions + 1] = ACTIONS.CHOP
    end
end

-- The action button (space bar): DST looks for trees only with an axe in hand, so this adds them for the weapon.
function M.PatchController(controller)
    local GetAction = controller.GetActionButtonAction
    function controller:GetActionButtonAction(force_target)
        local action, player = GetAction(self, force_target), self.inst
        if not M.CanChop(player) then return action end
        local enabled, hud = self:IsEnabled()
        if (not enabled and not hud) or self:IsBusy() or self:IsDoingOrWorking()
            or (not self.ismastersim and (self.remote_controls[CONTROL_ACTION] or 0) > 0) then return action end
        local tree
        if force_target then
            tree = action == nil and force_target:HasTag("CHOP_workable") and player:IsNear(force_target, 6) and force_target or nil
        else
            local x, y, z = player.Transform:GetWorldPosition()
            tree = TheSim:FindEntities(x, y, z, self.directwalking and 3 or 6, { "CHOP_workable" }, { "INLIMBO", "NOCLICK", "fire", "smolder" })[1]
        end
        if tree == nil then return action end
        if action and action.target and player:GetDistanceSqToInst(action.target) <= player:GetDistanceSqToInst(tree) then return action end
        return BufferedAction(player, tree, ACTIONS.CHOP)
    end
end

return M
