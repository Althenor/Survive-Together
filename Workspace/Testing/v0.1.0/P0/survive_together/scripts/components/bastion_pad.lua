-- scripts/components/bastion_pad.lua
-- Thronefall / Castle Story-inspired socketed build pad:
-- Supports pre-built starter defenses (Gates, Walls, Watchtowers), Night build lockout,
-- Dawn free rebuilds, Economy payouts, Illegal Gate Spikes thorns, & Unionized Wrench RoF.

local POWERUPS = require("defs/powerups")
local PadArt = require("defs/pad_art")
local PAD_DATA = require("defs/pads")
local Materials = require("materials")

local TOWER_BRANCHES = {
    ballista = { name = "Ballista Spire",      school = "Bow",   range = 18, base_cd = 1.6, base_damage = 55, knockback = 4, color = { 0.45, 0.95, 0.55 } },
    bombard  = { name = "Bombard Cannon",      school = "Gun",   range = 13, base_cd = 2.0, base_damage = 42, aoe = 3.2, knockback = 9, color = { 1.0, 0.70, 0.25 } },
    pylon    = { name = "Arcane Moon Pylon",   school = "Magic", range = 12, base_cd = 1.4, base_damage = 28, chains = 3, knockback = 1, color = { 0.55, 0.75, 1.0 } },
    sawkeep  = { name = "Blade-Whirl Bastion", school = "Sword", range = 6,  base_cd = 0.9, base_damage = 30, aoe = 5.5, knockback = 7, color = { 0.90, 0.90, 0.95 } },
}

local function OnTierDirty(inst)
    local bp = inst.components.bastion_pad
    if bp then
        bp:RefreshVisuals()
    end
end

local function GetTeamPowerupStacks(powerup_id)
    local total = 0
    for _, p in ipairs(AllPlayers) do
        if p:IsValid() and p.components.proc_engine then
            total = total + p.components.proc_engine:GetStacks(powerup_id)
        end
    end
    return total
end

local function SetFallen(fallen)
    TheWorld.bastion_fallen = fallen
    TheWorld:PushEvent("bastion_fallen_changed")
end

local BastionPad = Class(function(self, inst)
    self.inst = inst
    self.pad_id = 0
    self.pad_type = "TOWER" -- CITADEL | GATE | WALL | TOWER | ECONOMY
    self.branch_id = "ballista"
    self.tier = 0
    self.max_tier = 3
    self.is_destroyed = false
    self.hp = 0
    self.max_hp = 0
    self.attack_timer = 0

    self._net_tier      = net_tinybyte(inst.GUID, "bastion_pad.tier", "bastionpaddirty")
    self._net_destroyed = net_bool(inst.GUID,     "bastion_pad.destroyed", "bastionpaddirty")
    self._net_branch    = net_string(inst.GUID,   "bastion_pad.branch", "bastionpaddirty")
    self._net_padtype   = net_string(inst.GUID,   "bastion_pad.padtype", "bastionpaddirty")

    if not TheWorld.ismastersim then
        inst:ListenForEvent("bastionpaddirty", OnTierDirty)
    end
end)

function BastionPad:ComputeMaxHP(tier)
    if tier <= 0 then return 0 end
    if self.pad_type == "CITADEL" then
        return 1500 + (tier - 1) * 750
    elseif self.pad_type == "GATE" or self.pad_type == "WALL" then
        return 450 * tier
    else
        return 300 * tier
    end
end

function BastionPad:Setup(pad_id, pad_type, default_branch, start_tier)
    self.pad_id = pad_id
    self.pad_type = pad_type
    self.branch_id = default_branch or "ballista"
    self.tier = start_tier or (pad_type == "CITADEL" and 1 or 0)
    self.max_hp = self:ComputeMaxHP(self.tier)
    self.hp = self.max_hp

    self:SyncNetVars()
    self:RefreshVisuals()
    if TheWorld.ismastersim and pad_type == "TOWER" then
        self.inst:StartUpdatingComponent(self)
    end
end

function BastionPad:SyncNetVars()
    if not TheWorld.ismastersim then return end
    self._net_tier:set(self.tier)
    self._net_destroyed:set(self.is_destroyed)
    self._net_branch:set(self.branch_id or "")
    self._net_padtype:set(self.pad_type or "TOWER")

    if self.pad_type == "CITADEL" and TheWorld.net and TheWorld.net.components.bastion_state then
        TheWorld.net.components.bastion_state:SetCitadelHP(self.hp, self.max_hp)
    end
end

-- Works on server and client: the server has the real values, clients have the netvars
function BastionPad:GetState()
    if TheWorld.ismastersim then
        return self.tier, self.is_destroyed, self.pad_type, self.branch_id
    end
    return self._net_tier:value(), self._net_destroyed:value(), self._net_padtype:value(), self._net_branch:value()
end

function BastionPad:GetUpgradeCost()
    local tier, _, pad_type = self:GetState()
    return PAD_DATA.COSTS[pad_type][tier + 1]
end

function BastionPad:GetName()
    local _, _, pad_type, branch = self:GetState()
    return pad_type == "TOWER" and TOWER_BRANCHES[branch] and TOWER_BRANCHES[branch].name or PAD_DATA.NAMES[pad_type]
end

-- One line for the HUD, e.g. "[E] Repair wall: 2 logs"
function BastionPad:GetHint(player, gold)
    local tier, destroyed, pad_type = self:GetState()
    local name, cost = self:GetName(), self:GetUpgradeCost()
    if destroyed then return name .. " was destroyed. It is rebuilt at dawn." end
    if cost == nil then return name .. " is fully upgraded." end
    if TheWorld.state.isnight then return "No building during the night siege." end
    local verb = tier > 0 and "Upgrade" or ((pad_type == "WALL" or pad_type == "GATE") and "Repair" or "Build")
    local missing = Materials.Missing(cost, player, gold)
    return string.format("[E] %s %s: %s%s", verb, name, Materials.Text(cost), missing and (" (missing " .. missing .. ")") or "")
end

function BastionPad:TryBuildOrUpgrade(player, chosen_branch)
    if not TheWorld.ismastersim then return false end
    if TheWorld.state.isnight then
        return false, "I cannot build during the night siege!"
    end
    local cost = self:GetUpgradeCost()
    if cost == nil then return false, "That is fully upgraded." end
    local paid, msg = Materials.Pay(cost, player)
    if not paid then return false, msg end

    self.tier = self.tier + 1
    if chosen_branch and TOWER_BRANCHES[chosen_branch] then
        self.branch_id = chosen_branch
    end
    self.is_destroyed = false
    self.max_hp = self:ComputeMaxHP(self.tier)
    self.hp = self.max_hp

    self:SyncNetVars()
    self:RefreshVisuals()
    return true
end

function BastionPad:TakeDamage(dmg, attacker)
    if not TheWorld.ismastersim or self.tier == 0 or self.is_destroyed then return end
    self.hp = math.max(0, self.hp - dmg)

    -- Illegal Gate Spikes: Reflect thorns damage onto attackers hitting Gates/Walls
    if attacker ~= nil and attacker:IsValid() and attacker.components.health and not attacker.components.health:IsDead() then
        if self.pad_type == "GATE" or self.pad_type == "WALL" then
            local spike_stacks = GetTeamPowerupStacks("illegal_gate_spikes")
            local thorns = (self.tier >= 2 and 15 or 0) + spike_stacks * POWERUPS.illegal_gate_spikes.gate_thorns_per_stack
            if thorns > 0 then
                attacker.components.health:DoDelta(-thorns, nil, "gate_thorns", false, self.inst, true)
            end
        end
    end

    if self.hp <= 0 then
        self.is_destroyed = true
        if self.pad_type == "CITADEL" then
            SetFallen(true)
            TheNet:Announce("The fortress has fallen! Everyone is weaker, slower and hungrier until dawn.")
        end
    end
    self:SyncNetVars()
    self:RefreshVisuals()
end

-- Thronefall Dawn Rule: Free rebuild of destroyed pads; surviving Economy pads pay Gold!
function BastionPad:OnDawn()
    if not TheWorld.ismastersim or self.tier == 0 then return end
    if self.is_destroyed then
        self.is_destroyed = false
        self.hp = self.max_hp
        if self.pad_type == "CITADEL" then SetFallen(false) end
        self:SyncNetVars()
        self:RefreshVisuals()
    elseif self.pad_type == "ECONOMY" then
        local yield = ({ 2, 4, 7 })[self.tier] or 2
        if TheWorld.AddBastionGold then
            TheWorld:AddBastionGold(yield)
        end
    end
end

function BastionPad:OnUpdate(dt)
    if self.pad_type ~= "TOWER" or self.tier == 0 or self.is_destroyed then return end
    local grid = TheWorld and TheWorld.components.spatial_grid
    if grid == nil then return end

    local spec = TOWER_BRANCHES[self.branch_id] or TOWER_BRANCHES.ballista
    self.attack_timer = self.attack_timer - dt
    if self.attack_timer <= 0 then
        local px, _, pz = self.inst.Transform:GetWorldPosition()
        local target = grid:FindNearest(px, pz, spec.range)
        if target ~= nil then
            local wrench_stacks = GetTeamPowerupStacks("unionized_wrench")
            local rof_mult = 1.0 + 0.25 * (self.tier - 1) + wrench_stacks * POWERUPS.unionized_wrench.turret_rof_per_stack
            self.attack_timer = spec.base_cd / rof_mult
            local dmg = spec.base_damage * (1.0 + 0.35 * (self.tier - 1))

            local tx, _, tz = target.Transform:GetWorldPosition()
            if spec.aoe then
                local hits = grid:QueryRadius(tx, tz, spec.aoe)
                for i = 1, #hits do
                    if hits[i].components.health and not hits[i].components.health:IsDead() then
                        hits[i].components.health:DoDelta(-dmg, nil, "bastion_tower", false, self.inst, true)
                    end
                end
            else
                if target.components.health and not target.components.health:IsDead() then
                    target.components.health:DoDelta(-dmg, nil, "bastion_tower", false, self.inst, true)
                end
            end
            if TheWorld.QueueBastionAttack then
                local fx_id = TOWER_BRANCHES[self.branch_id] and self.branch_id or "ballista"
                TheWorld:QueueBastionAttack(fx_id, px, pz, tx, tz)
            end
        else
            self.attack_timer = 0.25
        end
    end
end

-- Walls and gates are three pieces wide: this entity in the middle and one local child on each side
function BastionPad:RefreshSides(art, anim_name, tint)
    if art.side == nil then return end
    if self.sides == nil then
        self.sides = {}
        for i, dx in ipairs({ -1, 1 }) do
            local piece = CreateEntity()
            piece.entity:AddTransform()
            piece.entity:AddAnimState()
            piece:AddTag("FX")
            piece:AddTag("NOCLICK")
            piece.persists = false
            piece.Transform:SetEightFaced()
            piece.entity:SetParent(self.inst.entity)
            piece.Transform:SetPosition(dx, 0, 0)
            self.sides[i] = piece
        end
    end
    for _, piece in ipairs(self.sides) do
        piece.AnimState:SetBank(art.bank)
        piece.AnimState:SetBuild(art.build)
        piece.AnimState:PlayAnimation(anim_name)
        piece.AnimState:SetMultColour(unpack(tint))
    end
end

function BastionPad:RefreshVisuals()
    local tier, destroyed, ptype, branch = self:GetState()
    local art = PadArt.Get(ptype, branch, tier)
    local anim = self.inst.AnimState
    if art.side then self.inst.Transform:SetEightFaced() end
    self:RefreshSides(art, destroyed and art.broken or art.side, destroyed and { 0.35, 0.20, 0.20, 0.9 } or { 1, 1, 1, 1 })

    anim:SetBank(art.bank)
    anim:SetBuild(art.build)
    anim:PlayAnimation(destroyed and art.broken or art.anim, true)
    anim:SetOrientation(art.ground and ANIM_ORIENTATION.OnGround or ANIM_ORIENTATION.Default)
    anim:SetLayer(art.ground and LAYER_BACKGROUND or LAYER_WORLD)
    anim:SetSortOrder(art.ground and 1 or 0)
    local s = art.scale * (1 + 0.08 * math.max(0, tier - 1))
    self.inst.Transform:SetScale(s, s, s)

    if destroyed then
        anim:SetMultColour(0.35, 0.20, 0.20, 0.9)
    elseif art.ground then
        -- Only flat ground markers are tinted by type; buildings keep their own colours
        local c = PadArt.MARKER_COLOUR[ptype] or PadArt.MARKER_COLOUR.TOWER
        anim:SetMultColour(c[1], c[2], c[3], 0.8)
    else
        anim:SetMultColour(1, 1, 1, 1)
    end
end

return BastionPad
