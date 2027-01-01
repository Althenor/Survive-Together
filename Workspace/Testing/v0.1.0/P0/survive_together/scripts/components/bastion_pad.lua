-- scripts/components/bastion_pad.lua
-- Thronefall / Castle Story-inspired socketed build pad:
-- Supports pre-built starter defenses (Gates, Walls, Watchtowers), Night build lockout,
-- Dawn free rebuilds, Economy payouts, Illegal Gate Spikes thorns, & Unionized Wrench RoF.

local Damage = require("damage")
local FortUpgrades = require("fort_upgrades")
local FortView = require("fort_view")
local PadArt = require("defs/pad_art")
local Materials = require("materials")
local PadBody = require("pad_body")

local FORT = require("defs/fortress")
local TOWER_BRANCHES, STRUCTURES, RULES = FORT.TOWERS, FORT.STRUCTURES, FORT.RULES
local REPAIRED = { WALL = true, GATE = true, TOWER = true } -- at dawn, when damaged but still standing
local GATE_CHECK = 0.15 -- seconds between looks for players
local HURT_BELOW = 0.5   -- share of its health at which a piece starts to look damaged

local function OnTierDirty(inst)
    local bp = inst.components.bastion_pad
    if bp then
        bp:RefreshVisuals()
    end
end

local function SetFallen(fallen)
    TheWorld.bastion_fallen = fallen
    TheWorld:PushEvent("bastion_fallen_changed")
end

local BastionPad = Class(function(self, inst)
    self.inst = inst
    self.pad_id = 0
    self.pad_type = "TOWER" -- CITADEL (the Keep) | TREASURY | GATE | WALL | TOWER | ECONOMY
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
    self._net_open      = net_bool(inst.GUID,     "bastion_pad.open", "bastionpaddirty")
    self._net_hurt      = net_bool(inst.GUID,     "bastion_pad.hurt", "bastionpaddirty")

    if not TheWorld.ismastersim then
        inst:ListenForEvent("bastionpaddirty", OnTierDirty)
    end
end)

function BastionPad:ComputeMaxHP(tier)
    if tier <= 0 then return 0 end
    local def = STRUCTURES[self.pad_type]
    return (def.hp + def.hp_per_level * (tier - 1)) * (REPAIRED[self.pad_type] and FortUpgrades.HealthMult() or 1)
end

-- Once a second (fort_upgrades.lua). repair: share of the full health that comes back
function BastionPad:Maintain(repair)
    if not REPAIRED[self.pad_type] or self.tier == 0 then return end
    local max_hp, hp = self:ComputeMaxHP(self.tier), self.hp
    if not self.is_destroyed then
        hp = math.max(1, hp + max_hp - self.max_hp)
        hp = math.min(max_hp, hp + max_hp * repair)
    end
    if max_hp == self.max_hp and hp == self.hp then return end
    self.max_hp, self.hp = max_hp, hp
    self:SyncNetVars()
    self:RefreshVisuals()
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
    if TheWorld.ismastersim and (pad_type == "TOWER" or pad_type == "GATE" or pad_type == "CITADEL") then
        self.inst:StartUpdatingComponent(self)
    end
end

function BastionPad:SyncNetVars()
    if not TheWorld.ismastersim then return end
    self._net_tier:set(self.tier)
    self._net_destroyed:set(self.is_destroyed)
    self._net_hurt:set(self:IsHurt())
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

function BastionPad:IsHurt()
    if not TheWorld.ismastersim then return self._net_hurt:value() end
    return self.tier > 0 and not self.is_destroyed and self.hp < self.max_hp * HURT_BELOW
end

function BastionPad:GetUpgradeCost()
    local tier, _, pad_type = self:GetState()
    return STRUCTURES[pad_type].costs[tier + 1]
end

-- level: by default the present one. Walls and gates are named after their material: hay, wood, stone.
function BastionPad:GetName(level)
    local tier, _, pad_type, branch = self:GetState()
    local names = STRUCTURES[pad_type].level_names
    if names then return names[math.max(1, level or tier)] end
    return pad_type == "TOWER" and TOWER_BRANCHES[branch] and TOWER_BRANCHES[branch].name or STRUCTURES[pad_type].name
end

-- One line for the HUD, e.g. "[E] Repair wall: 2 logs"
function BastionPad:GetHint(player, gold)
    local tier, destroyed, pad_type = self:GetState()
    local name, cost = self:GetName(), self:GetUpgradeCost()
    if destroyed then return name .. " was destroyed. It is rebuilt at dawn." end
    if cost == nil then return name .. " is fully upgraded." end
    if TheWorld.state.isnight then return "No building during the night siege." end
    local names = STRUCTURES[pad_type].level_names
    if names and tier > 0 then name = "to " .. names[tier + 1] end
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
    if self.pad_type == "TOWER" and chosen_branch ~= "keep" and TOWER_BRANCHES[chosen_branch or ""] then
        self.branch_id = chosen_branch
    end
    self.is_destroyed = false
    self.max_hp = self:ComputeMaxHP(self.tier)
    self.hp = self.max_hp

    self:SyncNetVars()
    self:RefreshVisuals()
    return true
end

-- id: what it comes from, for its damage type
function BastionPad:TakeDamage(dmg, attacker, id)
    if not TheWorld.ismastersim or self.tier == 0 or self.is_destroyed then return end
    self.hp = math.max(0, self.hp - dmg * Damage.FortFactor(self.pad_type, self.tier, id))

    -- Illegal Gate Spikes: Reflect thorns damage onto attackers hitting Gates/Walls
    if attacker ~= nil and attacker:IsValid() and attacker.components.health and not attacker.components.health:IsDead() then
        if self.pad_type == "GATE" or self.pad_type == "WALL" then
            local thorns = (self.tier >= RULES.thorns_from_level and RULES.thorns or 0) + FortUpgrades.Thorns()
            if thorns > 0 then
                Damage.HitEnemy(attacker, thorns, "GATE", self.inst, "gate_thorns")
            end
            FortUpgrades.Kick(attacker)
        end
    end

    if self.hp <= 0 then
        self.is_destroyed = true
        if self.pad_type == "CITADEL" then
            SetFallen(true)
            TheNet:Announce("The fortress has fallen! Everyone is weaker, slower and hungrier until dawn.")
        elseif self.pad_type == "TREASURY" then
            TheNet:Announce(string.format("The treasure box is broken! The team loses %d gold.", TheWorld.bastion_gold))
            TheWorld:AddBastionGold(-TheWorld.bastion_gold)
        elseif REPAIRED[self.pad_type] then
            FortUpgrades.OnBreak(self.inst)
        end
    end
    self:SyncNetVars()
    self:RefreshVisuals()
end

-- What restoring the Keep costs at the dawn after this night, when it has lost everything
function BastionPad.RestorePrice(night) return RULES.restore_gold + RULES.restore_gold_per_wave * (night - 1) end

-- The Keep gets its health back for gold, as far as the treasury allows. Returns the gold and the share of its health.
function BastionPad:Restore(night)
    local missing, paid = 1 - self.hp / self.max_hp, 0
    if missing > 0 then
        local price = math.ceil(BastionPad.RestorePrice(night) * missing - 1e-6)
        paid = math.min(price, TheWorld.bastion_gold)
        if paid > 0 then TheWorld:AddBastionGold(-paid) end
        self.hp = self.max_hp * (1 - missing * (1 - (price > 0 and paid / price or 1)))
    end
    if self.is_destroyed then
        self.hp = math.max(self.hp, self.max_hp * RULES.restore_least)
        self.is_destroyed = false
        SetFallen(false)
    end
    self:SyncNetVars()
    self:RefreshVisuals()
    return paid, self.hp / self.max_hp
end

-- Thronefall Dawn Rule: Free rebuild of destroyed pads; surviving Economy pads pay Gold! The Keep: Restore
function BastionPad:OnDawn()
    if not TheWorld.ismastersim or self.tier == 0 or self.pad_type == "CITADEL" then return end
    if self.is_destroyed then
        self.is_destroyed = false
        self.hp = self.max_hp
        self:SyncNetVars()
        self:RefreshVisuals()
    elseif REPAIRED[self.pad_type] or self.pad_type == "TREASURY" then
        -- Free for now. Later this costs half of what building the piece from scratch costs (TODO-14).
        self.hp = self.hp + (self.max_hp - self.hp) * RULES.dawn_repair
        self:SyncNetVars()
        self:RefreshVisuals()
    elseif self.pad_type == "ECONOMY" then
        local yield = STRUCTURES.ECONOMY.gold_per_dawn[self.tier]
        if TheWorld.AddBastionGold then
            TheWorld:AddBastionGold(yield)
        end
    end
end

-- A standing gate opens for living players. Enemies never use it: horde_unit stops them at the line either way.
function BastionPad:UpdateGate(dt)
    self.attack_timer = self.attack_timer - dt
    if self.attack_timer > 0 then return end
    self.attack_timer = GATE_CHECK
    local open = false
    if self.tier > 0 and not self.is_destroyed then
        local x, _, z = self.inst.Transform:GetWorldPosition()
        for _, p in ipairs(AllPlayers) do
            if p:IsValid() and not p.components.health:IsDead() then
                local px, _, pz = p.Transform:GetWorldPosition()
                open = open or (px - x) ^ 2 + (pz - z) ^ 2 < RULES.gate_opens_at ^ 2
            end
        end
    end
    if open ~= (self.is_open or false) then
        self.is_open = open
        self._net_open:set(open)
        self:RefreshVisuals()
    end
end

function BastionPad:OnUpdate(dt)
    if self.pad_type == "GATE" then return self:UpdateGate(dt) end
    if self.pad_type ~= "TOWER" and self.pad_type ~= "CITADEL" or self.tier == 0 or self.is_destroyed then return end
    local grid = TheWorld and TheWorld.components.spatial_grid
    if grid == nil then return end

    local attack = self.pad_type == "CITADEL" and "keep" or TOWER_BRANCHES[self.branch_id] and self.branch_id or "ballista"
    local spec = TOWER_BRANCHES[attack]
    self.attack_timer = self.attack_timer - dt
    if self.attack_timer <= 0 then
        local px, _, pz = self.inst.Transform:GetWorldPosition()
        local target = grid:FindNearest(px, pz, spec.range * FortUpgrades.TowerRange())
        if target ~= nil then
            local rof_mult = 1.0 + RULES.tower_speed_per_level * (self.tier - 1) + FortUpgrades.TowerSpeed()
            self.attack_timer = spec.base_cd / rof_mult
            local dmg = spec.base_damage * (1.0 + RULES.tower_damage_per_level * (self.tier - 1)) * FortUpgrades.TowerDamage()

            local tx, _, tz = target.Transform:GetWorldPosition()
            if spec.aoe then
                local hits = grid:QueryRadius(tx, tz, spec.aoe)
                for i = 1, #hits do
                    if hits[i].components.health and not hits[i].components.health:IsDead() then
                        FortUpgrades.OnTowerHit(hits[i])
                        Damage.HitEnemy(hits[i], dmg, attack, self.inst, "bastion_tower", true)
                    end
                end
            else
                if target.components.health and not target.components.health:IsDead() then
                    FortUpgrades.OnTowerHit(target)
                    Damage.HitEnemy(target, dmg, attack, self.inst, "bastion_tower", true)
                end
            end
            if TheWorld.QueueBastionAttack then
                TheWorld:QueueBastionAttack(attack, px, pz, tx, tz)
            end
        else
            self.attack_timer = 0.25
        end
    end
end

function BastionPad:IsOpen()
    if TheWorld.ismastersim then return self.is_open end
    return self._net_open:value()
end

-- Everything but treasure chests is made of pieces, which are local children of this entity: see defs/pad_art.lua
function BastionPad:RefreshPieces(tier, destroyed, kind, branch, hurt, open)
    if self.pieces == nil then
        self.pieces = {}
        for i, def in ipairs(PadArt.PIECES[kind]) do
            local piece = CreateEntity()
            piece.entity:AddTransform()
            piece.entity:AddAnimState()
            piece:AddTag("FX")
            piece:AddTag("NOCLICK")
            piece.persists = false
            piece.entity:SetParent(self.inst.entity)
            piece.Transform:SetPosition(def.x, 0, def.z or 0)
            piece.st_def, piece.st_turn = def, def.turn or 0
            self.pieces[i] = piece
        end
        FortView.Register(self)
    end
    for _, piece in ipairs(self.pieces) do
        local build, anim, views, tint = PadArt.GetPiece(kind, piece.st_def, branch, tier, destroyed, hurt, open)
        piece.AnimState:SetBank(build)
        piece.AnimState:SetBuild(build)
        piece.AnimState:SetMultColour(unpack(tint or { 1, 1, 1, 1 }))
        if piece.st_def.tower then -- grows a little with its level; walls and gates show theirs by their material
            local s = 1 + 0.08 * math.max(0, tier - 1)
            piece.Transform:SetScale(s, s, s)
        end
        piece.st_anim, piece.st_views, piece.st_shown = anim, views, nil
    end
    FortView.ShowPad(self)
end

-- fn(entity, kind) for everything that stands upright and could hide a player
function BastionPad:ForEachPiece(fn)
    for _, piece in ipairs(self.pieces or {}) do
        fn(piece, piece.st_def.stands or piece.st_def.tower and "TOWER" or piece.st_def.door and "GATE" or "WALL")
    end
end

function BastionPad:RefreshVisuals()
    local tier, destroyed, ptype, branch = self:GetState()
    local hurt, open = self:IsHurt(), self:IsOpen()
    -- A piece under attack is refreshed with every bite, but most bites change nothing you can see
    local look = table.concat({ tier, ptype, branch or "", tostring(destroyed), tostring(hurt), tostring(open) }, " ")
    if look == self.look then return end
    self.look = look

    PadBody.Set(self.inst, tier > 0 and not destroyed and ptype or nil)
    if PadArt.PIECES[ptype] then self:RefreshPieces(tier, destroyed, ptype, branch, hurt, open) end
    if PadArt.PIECES[ptype] and ptype ~= "CITADEL" then return end -- the Keep also has its ring of cobbles

    local art, anim = PadArt.Get(ptype, tier, destroyed), self.inst.AnimState
    anim:SetBank(art.bank)
    anim:SetBuild(art.build)
    anim:PlayAnimation(art.anim, true)
    anim:SetOrientation(art.ground and ANIM_ORIENTATION.OnGround or ANIM_ORIENTATION.Default)
    anim:SetLayer(art.ground and LAYER_BACKGROUND or LAYER_WORLD)
    anim:SetSortOrder(art.ground and 1 or 0)
    anim:SetMultColour(unpack(art.tint or { 1, 1, 1, 1 }))
    local s = (art.scale or 1) * (ptype == "ECONOMY" and 1 + 0.08 * math.max(0, tier - 1) or 1)
    self.inst.Transform:SetScale(s, s, s)
end

return BastionPad
