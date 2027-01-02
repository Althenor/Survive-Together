-- scripts/components/bastion_state.lua
-- Replicated world-level run state attached to forest_network (synced to all clients for HUDs).

local function OnStateDirty(inst)
    inst:PushEvent("bastion_state_updated")
end

local BastionState = Class(function(self, inst)
    self.inst = inst

    self._gold        = net_ushortint(inst.GUID, "bastion.gold", "bastionstatedirty")
    self._xp          = net_uint(inst.GUID,      "bastion.xp", "bastionstatedirty")
    self._xp_next     = net_uint(inst.GUID,      "bastion.xp_next", "bastionstatedirty")
    self._level       = net_byte(inst.GUID,      "bastion.level", "bastionstatedirty")
    self._citadel_hp  = net_ushortint(inst.GUID, "bastion.citadel_hp", "bastionstatedirty")
    self._citadel_max = net_ushortint(inst.GUID, "bastion.citadel_max", "bastionstatedirty")
    self._wave        = net_byte(inst.GUID,      "bastion.wave", "bastionstatedirty")

    self._boss        = net_smallbyte(inst.GUID, "bastion.boss", "bastionstatedirty") -- a place in Waves.BOSSES, or 0
    self._boss_health = net_byte(inst.GUID,      "bastion.boss_health", "bastionstatedirty") -- 0 to 200

    self._stage       = net_tinybyte(inst.GUID,  "bastion.stage", "bastionstatedirty") -- game_over.lua

    if TheWorld.ismastersim then
        self._stage:set(0)
        self._boss:set(0)
        self._boss_health:set(0)
        self._gold:set(require("defs/player").ECONOMY.start_gold)
        self._xp:set(0)
        self._xp_next:set(43)
        self._level:set(1)
        self._citadel_hp:set(require("defs/fortress").STRUCTURES.CITADEL.hp[1])
        self._citadel_max:set(require("defs/fortress").STRUCTURES.CITADEL.hp[1])
        self._wave:set(1)
    else
        inst:ListenForEvent("bastionstatedirty", OnStateDirty)
    end
end)

function BastionState:GetGold()       return self._gold:value() end
function BastionState:GetXP()         return self._xp:value() end
function BastionState:GetXPNext()     return self._xp_next:value() end
function BastionState:GetLevel()      return self._level:value() end
function BastionState:GetCitadelHP()  return self._citadel_hp:value(), self._citadel_max:value() end
function BastionState:GetWave()       return self._wave:value() end

function BastionState:GetBoss()       return self._boss:value(), self._boss_health:value() / 200 end

function BastionState:SetBoss(index, share)
    if not TheWorld.ismastersim then return end
    self._boss:set(index)
    self._boss_health:set(math.ceil(200 * math.max(0, math.min(1, share))))
end

function BastionState:GetStage()      return self._stage:value() end

function BastionState:SetStage(stage)
    if TheWorld.ismastersim then self._stage:set(stage) end
end

function BastionState:SetGold(v)
    if TheWorld.ismastersim then self._gold:set(math.max(0, math.min(65535, math.floor(v)))) end
end

function BastionState:SetXP(xp, xp_next, level)
    if not TheWorld.ismastersim then return end
    self._xp:set(math.max(0, math.floor(xp)))
    self._xp_next:set(math.max(1, math.floor(xp_next)))
    self._level:set(math.max(1, math.min(255, math.floor(level))))
end

function BastionState:SetCitadelHP(hp, max_hp)
    if not TheWorld.ismastersim then return end
    self._citadel_hp:set(math.max(0, math.min(65535, math.floor(hp))))
    if max_hp ~= nil then
        self._citadel_max:set(math.max(1, math.min(65535, math.floor(max_hp))))
    end
end

function BastionState:SetWave(w)
    if TheWorld.ismastersim then self._wave:set(math.max(1, math.min(255, math.floor(w)))) end
end

return BastionState
