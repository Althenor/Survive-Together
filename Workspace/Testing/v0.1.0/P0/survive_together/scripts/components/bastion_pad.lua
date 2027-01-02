-- scripts/components/bastion_pad.lua
-- Thronefall / Castle Story-inspired socketed build pad:
-- Supports pre-built starter defenses (Gates, Walls, Watchtowers), Night build lockout,
-- Dawn free rebuilds, rebuilding by hand, Illegal Gate Spikes thorns, & Unionized Wrench RoF.

local Damage = require("damage")
local FortUpgrades = require("fort_upgrades")
local FortView = require("fort_view")
local PadArt = require("defs/pad_art")
local Materials = require("materials")
local PadBody = require("pad_body")
local TowerPlans = require("tower_plans")
local Overtime = require("components/bastion_overtime")
local Lookout = require("lookout")
local POWERUPS = require("defs/powerups")
local WallFire = require("wall_fire")
local GameOver = require("game_over")

local FORT = require("defs/fortress")
local TOWER_BRANCHES, STRUCTURES, RULES = FORT.TOWERS, FORT.STRUCTURES, FORT.RULES
local REPAIRED = { WALL = true, GATE = true, TOWER = true } -- at dawn, when damaged; a destroyed one can also be rebuilt by hand
local BOXES = { TREASURY = true, STORAGE = true } -- what they hold is lost when they break
local GATE_CHECK = 0.15 -- seconds between looks for players
local HURT_BELOW = 0.5   -- share of its health at which a piece starts to look damaged

local function Cap(text) return text:sub(1, 1):upper() .. text:sub(2) end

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
    self.pad_type = "TOWER" -- CITADEL (the Keep) | TREASURY | STORAGE | GATE | WALL | TOWER
    self.branch_id = "ballista"
    self.tier = 0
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

    self._net_fire      = net_bool(inst.GUID,     "bastion_pad.fire", "bastionpadfire")

    if not TheNet:IsDedicated() then
        inst:ListenForEvent("bastionpadfire", function() WallFire.Draw(self, self._net_padtype:value(), self._net_fire:value()) end)
    end
    if not TheWorld.ismastersim then
        inst:ListenForEvent("bastionpaddirty", OnTierDirty)
    end
end)

-- Server only: wall_fire.lua
function BastionPad:SetOnFire(burning)
    self._net_fire:set(burning)
    if not TheNet:IsDedicated() then WallFire.Draw(self, self.pad_type, burning) end
end

function BastionPad:ComputeMaxHP(tier)
    if tier <= 0 then return 0 end
    local def = STRUCTURES[self.pad_type]
    return def.hp[math.min(tier, #def.hp)] * FortUpgrades.HealthMult()
end

-- Once a second (fort_upgrades.lua). repair: share of the full health that comes back, for walls, gates and towers
function BastionPad:Maintain(repair)
    if self.tier == 0 then return end
    if not REPAIRED[self.pad_type] then repair = 0 end
    local max_hp, hp = self:ComputeMaxHP(self.tier), self.hp
    if not self.is_destroyed then
        if self.max_hp > 0 then hp = hp / self.max_hp * max_hp end -- just as damaged as before, whoever comes or leaves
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

    if pad_type == "TREASURY" then TheWorld.bastion_treasury = self.inst end
    if pad_type == "STORAGE" then TheWorld.bastion_box = self.inst end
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

-- Whether the dawn after this night brings destroyed pieces back for free
function BastionPad.FreeDawn(night) return night <= RULES.free_dawns end

local function Wave()
    return TheWorld.bastion_wave or TheWorld.net and TheWorld.net.components.bastion_state and TheWorld.net.components.bastion_state:GetWave() or 1
end

-- What putting a destroyed piece back up by hand costs: the materials of its last step, or this much gold instead.
-- A box only once dawn is no longer free. nil for everything else, and for what always comes back for free (rebuild_gold 0).
function BastionPad:GetRebuildCost()
    local tier, destroyed, pad_type, branch = self:GetState()
    if not destroyed or tier == 0 or not (REPAIRED[pad_type] or BOXES[pad_type] and not BastionPad.FreeDawn(Wave())) then return end
    local materials = {}
    for item, n in pairs(pad_type == "TOWER" and branch ~= "ballista" and TOWER_BRANCHES[branch].plan_cost or STRUCTURES[pad_type].costs[tier]) do
        if item ~= "gold" then materials[item] = n end
    end
    local or_gold = STRUCTURES[pad_type].rebuild_gold[tier]
    if or_gold > 0 then return materials, or_gold end
end

-- level: by default the present one. Walls and gates are named after their material: hay, wood, stone.
function BastionPad:GetName(level)
    local tier, _, pad_type, branch = self:GetState()
    local def = pad_type == "TOWER" and TOWER_BRANCHES[branch] or STRUCTURES[pad_type]
    return def.level_names and def.level_names[math.max(1, level or tier)] or def.name
end

-- One line for the HUD, e.g. "[U] Repair wall: 2 logs"
function BastionPad:GetHint(player, gold)
    local tier, destroyed, pad_type = self:GetState()
    local name, cost = self:GetName(), self:GetUpgradeCost()
    local function Price(price)
        local missing = Materials.Missing(price, player, gold)
        return Materials.Text(price) .. (missing and " (missing " .. missing .. ")" or "")
    end
    if destroyed then
        local again, or_gold = self:GetRebuildCost()
        if again == nil then return Cap(name) .. " was destroyed. It is rebuilt at dawn." end
        return string.format("[U] Rebuild %s: %s, or %d gold. %s", name, Materials.Text(again), or_gold,
            Materials.Missing(again, player, 0) and gold < or_gold and "You have too little of both." or BastionPad.FreeDawn(Wave()) and "Free at dawn." or "Dawn does it for the gold.")
    end
    local climb = pad_type == "CITADEL" and " Click it to climb." or ""
    if cost == nil and pad_type ~= "TOWER" then return Cap(name) .. " is fully upgraded." .. climb end
    if TheWorld.state.isnight then return "No building during the night siege." .. climb end
    if pad_type == "TOWER" and tier > 0 then return string.format(cost and "[U] %s: upgrade it" or "[U] %s: build another type", name) end
    local names = STRUCTURES[pad_type].level_names
    if names and tier > 0 then name = "to " .. names[tier + 1] end
    local verb = tier > 0 and "Upgrade" or ((pad_type == "WALL" or pad_type == "GATE") and "Repair" or "Build")
    return string.format("[U] %s %s: %s", verb, name, Price(cost)) .. (climb ~= "" and "." .. climb or "")
end

-- choice: an id from tower_plans.lua
function BastionPad:UpgradeTower(player, choice)
    if not TheWorld.ismastersim or self.pad_type ~= "TOWER" or self.tier == 0 or self.is_destroyed then return false end
    if TheWorld.state.isnight then return false, "I cannot build during the night siege!" end
    for _, option in ipairs(TowerPlans.Options(self, player)) do
        if option.id == choice then
            if option.needs then return false, string.format("We need the card %s first.", POWERUPS[option.needs].name) end
            local paid, msg = Materials.Pay(option.cost, player)
            if not paid then return false, msg end
            self.tier, self.branch_id = option.level, option.branch
            self.max_hp = self:ComputeMaxHP(self.tier)
            self.hp = self.max_hp
            self:SyncNetVars()
            self:RefreshVisuals()
            return true
        end
    end
    return false
end

-- Also at night: a hole in the wall cannot wait until dawn
function BastionPad:Rebuild(player)
    local materials, or_gold = self:GetRebuildCost()
    local missing = Materials.Missing(materials, player, 0)
    if missing == nil then
        Materials.Pay(materials, player)
    elseif TheWorld.bastion_gold >= or_gold then
        TheWorld:AddBastionGold(-or_gold)
    else
        return false, string.format("We still need %s, or %d gold in all.", missing, or_gold)
    end
    WallFire.Stop(self)
    self.is_destroyed = false
    self.max_hp = self:ComputeMaxHP(self.tier)
    self.hp = self.max_hp
    self:SyncNetVars()
    self:RefreshVisuals()
    return true, "Good as new!"
end

function BastionPad:TryBuildOrUpgrade(player)
    if not TheWorld.ismastersim then return false end
    if self:GetRebuildCost() then return self:Rebuild(player) end
    if self.pad_type == "TOWER" and self.tier > 0 then return self:UpgradeTower(player, "level") end
    if TheWorld.state.isnight then
        return false, "I cannot build during the night siege!"
    end
    if self.pad_type == "CITADEL" and self.is_destroyed then return false, "It has fallen. We can put it back up at dawn." end
    local cost = self:GetUpgradeCost()
    if cost == nil then return false, "That is fully upgraded." end
    local paid, msg = Materials.Pay(cost, player)
    if not paid then return false, msg end

    self.tier = self.tier + 1
    self.is_destroyed = false
    self.max_hp = self:ComputeMaxHP(self.tier)
    self.hp = self.max_hp

    self:SyncNetVars()
    self:RefreshVisuals()
    return true
end

-- id: what it comes from, for its damage type
-- For saving, and the other way round after Setup (components/bastion_run.lua). Health is kept as a share: what it can have at most
-- depends on the players who are there.
function BastionPad:Record()
    return { id = self.pad_id, type = self.pad_type, branch = self.branch_id, tier = self.tier, destroyed = self.is_destroyed or nil, share = self.max_hp > 0 and self.hp / self.max_hp or 0 }
end

function BastionPad:Resume(record)
    self.hp, self.is_destroyed = self.max_hp * record.share, record.destroyed == true
    if self.is_destroyed and self.pad_type == "CITADEL" then SetFallen(true) end
    self:SyncNetVars()
    self:RefreshVisuals()
end

function BastionPad:TakeDamage(dmg, attacker, id)
    if not TheWorld.ismastersim or self.tier == 0 or self.is_destroyed then return end
    local bite = dmg * Damage.FortFactor(self.pad_type, self.tier, id)
    self.hp = math.max(0, self.hp - bite)

    -- Illegal Gate Spikes: Reflect thorns damage onto attackers hitting Gates/Walls
    if attacker ~= nil and attacker:IsValid() and attacker.components.health and not attacker.components.health:IsDead() then
        if self.pad_type == "GATE" or self.pad_type == "WALL" then
            local thorns = (self.tier >= RULES.thorns_from_level and RULES.thorns or 0) + FortUpgrades.Thorns()
            if thorns > 0 then
                Damage.HitEnemy(attacker, thorns, "GATE", self.inst, "gate_thorns")
                if attacker.components.health:IsDead() then self.hp = math.max(0, self.hp - bite * RULES.dying_bite) end -- its last bite
            end
            FortUpgrades.Kick(attacker)
        end
    end

    if self.hp <= 0 then
        self.is_destroyed = true
        if self.pad_type == "CITADEL" then
            SetFallen(true)
            TheNet:Announce(GameOver.OnFall() and "The fortress has fallen for good. Game over!" or "The fortress has fallen! Everyone is weaker, slower and hungrier until dawn.")
        elseif self.pad_type == "TREASURY" then
            TheNet:Announce(string.format("The treasure box is broken! The team loses %d gold.", TheWorld.bastion_gold))
            TheWorld:AddBastionGold(-TheWorld.bastion_gold)
        elseif self.pad_type == "STORAGE" then
            TheNet:Announce(string.format("The storage box is broken! The team loses %d materials.", TheWorld.components.bastion_storage:Clear()))
        elseif REPAIRED[self.pad_type] then
            FortUpgrades.OnBreak(self.inst)
        end
    end
    self:SyncNetVars()
    self:RefreshVisuals()
end

-- What restoring the Keep costs at the dawn after this night, when it has lost everything
function BastionPad.RestorePrice(night) return RULES.restore_gold + RULES.restore_gold_per_wave * (night - 1) end

-- The Keep gets its health back for gold, as far as the treasury allows. A fallen one gets restore_least for free, but only once.
-- Returns the gold, the share of its health, and whether that one free repair was needed.
function BastionPad:Restore(night)
    local missing, paid, free = 1 - self.hp / self.max_hp, 0, false
    if missing > 0 then
        local price = math.ceil(BastionPad.RestorePrice(night) * missing - 1e-6)
        paid = math.min(price, TheWorld.bastion_gold)
        if paid > 0 then TheWorld:AddBastionGold(-paid) end
        self.hp = self.max_hp * (1 - missing * (1 - (price > 0 and paid / price or 1)))
    end
    if self.is_destroyed then
        if self.hp < self.max_hp * RULES.restore_least then
            self.hp, free = self.max_hp * RULES.restore_least, true
            GameOver.LastStand()
        end
        self.is_destroyed = false
        SetFallen(false)
    end
    self:SyncNetVars()
    self:RefreshVisuals()
    return paid, self.hp / self.max_hp, free
end

-- Brings a destroyed piece back: for free after the first nights, later for the team's gold. Without enough it stays a ruin.
-- Also repairs what is only damaged. The Keep: Restore. Returns the gold paid, and whether it stays a ruin.
function BastionPad:OnDawn()
    if not TheWorld.ismastersim then return 0, false end
    WallFire.Stop(self)
    if self.tier == 0 or self.pad_type == "CITADEL" then return 0, false end
    local price = 0
    if self.is_destroyed then
        price = BastionPad.FreeDawn((TheWorld.bastion_wave or 1) - 1) and 0 or STRUCTURES[self.pad_type].rebuild_gold[self.tier]
        if price > 0 and TheWorld.bastion_gold < price then return 0, true end
        if price > 0 then TheWorld:AddBastionGold(-price) end
        self.is_destroyed = false
        self.hp = self.max_hp
        self:SyncNetVars()
        self:RefreshVisuals()
    elseif REPAIRED[self.pad_type] or BOXES[self.pad_type] then
        -- Free for now. Later this costs half of what building the piece from scratch costs (TODO-14).
        self.hp = self.hp + (self.max_hp - self.hp) * RULES.dawn_repair
        self:SyncNetVars()
        self:RefreshVisuals()
    end
    return price, false
end

-- All of them, the most important first, as long as the gold lasts. Returns the gold paid, how many came back for it, and how many stay ruins.
local DAWN_ORDER = { "TREASURY", "STORAGE", "GATE", "WALL", "TOWER" }
function BastionPad.DawnForAll(pads)
    local gold, back, ruins = 0, 0, 0
    for _, kind in ipairs(DAWN_ORDER) do
        for _, pad in ipairs(pads) do
            local bp = pad:IsValid() and pad.components.bastion_pad
            if bp and bp.pad_type == kind then
                local paid, ruin = bp:OnDawn()
                gold, back, ruins = gold + paid, back + (paid > 0 and 1 or 0), ruins + (ruin and 1 or 0)
            end
        end
    end
    return gold, back, ruins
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

-- The Arcane Moon Pylon: from enemy to enemy, never the same one twice
function BastionPad:Jump(spec, attack, damage, first, x, z)
    local seen = { [first] = true }
    for _ = 2, spec.jump_hits do
        local nearest = TheWorld.components.spatial_grid:FindNearest(x, z, spec.jump_range, function(e) return not seen[e] end)
        if nearest == nil then return end
        seen[nearest] = true
        local nx, _, nz = nearest.Transform:GetWorldPosition()
        FortUpgrades.OnTowerHit(nearest)
        Damage.HitEnemy(nearest, damage, attack, self.inst, "bastion_tower", true)
        if TheWorld.QueueBastionAttack then TheWorld:QueueBastionAttack(attack, x, z, nx, nz) end
        x, z = nx, nz
    end
end

-- A tower with a limited shooting angle does not shoot back into the fortress. Returns a filter for its targets. Its picture never moves.
function BastionPad:InArc(spec, px, pz)
    local cx, cz = TheWorld.bastion_anchor_x, TheWorld.bastion_anchor_z
    if spec.fire_arc == nil or spec.fire_arc >= 360 or cx == nil then return end
    local inward, blind = math.atan2(cz - pz, cx - px), math.rad(360 - spec.fire_arc) / 2
    return function(enemy)
        local x, _, z = enemy.Transform:GetWorldPosition()
        local off = math.atan2(z - pz, x - px) - inward
        return math.abs(math.atan2(math.sin(off), math.cos(off))) >= blind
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
        local more_range, more_damage = 1, 1
        if attack == "keep" then more_range, more_damage = Lookout.KeepBonus() end
        local range, filter = spec.range * FortUpgrades.TowerRange() * more_range, self:InArc(spec, px, pz)
        local marked = attack == "ballista" and Overtime.Marked(px, pz, range, filter) or nil -- by Winona
        if marked then more_damage = more_damage * (1 + marked.st_mark_damage) end
        local target = marked or grid:FindNearest(px, pz, range, filter)
        if target ~= nil then
            local rof_mult = 1.0 + RULES.tower_speed_per_level * (self.tier - 1) + FortUpgrades.TowerSpeed()
            self.attack_timer = spec.base_cd / (rof_mult * Overtime.TowerSpeed(px, pz))
            local dmg = spec.base_damage * (1.0 + RULES.tower_damage_per_level * (self.tier - 1)) * FortUpgrades.TowerDamage() * more_damage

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
                FortUpgrades.OnTowerHit(target)
                Damage.HitEnemy(target, dmg, attack, self.inst, "bastion_tower", true)
            end
            if TheWorld.QueueBastionAttack then
                TheWorld:QueueBastionAttack(attack, px, pz, tx, tz)
            end
            if spec.jump_hits then self:Jump(spec, attack, dmg, target, tx, tz) end
        else
            self.attack_timer = 0.25
        end
    end
end

function BastionPad:IsOpen()
    if TheWorld.ismastersim then return self.is_open end
    return self._net_open:value()
end

-- Everything is made of pieces, which are local children of this entity: see defs/pad_art.lua
function BastionPad:RefreshPieces(tier, destroyed, kind, branch, hurt, open)
    if self.pieces == nil then
        self.pieces = {}
        for i, def in ipairs(PadArt.PIECES[kind]) do
            local piece = CreateEntity()
            piece.entity:AddTransform()
            piece.entity:AddAnimState()
            if kind == "CITADEL" then
                piece.client_forward_target = self.inst -- a click on the picture is a click on the Keep
            else
                piece:AddTag("FX")
                piece:AddTag("NOCLICK")
            end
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
        if piece.st_def.tower and kind == "TOWER" then -- grows a little with its level; the others show theirs by their material
            local s = 1 + 0.08 * math.max(0, tier - 1)
            piece.Transform:SetScale(s, s, s)
        end
        piece.st_anim, piece.st_views, piece.st_shown = anim, views, nil
    end
    FortView.ShowPad(self)
end

-- fn(entity, kind) for everything that stands upright and could hide a player
function BastionPad:ForEachPiece(fn)
    local tier, _, ptype = self:GetState()
    local hut = BOXES[ptype] and tier > 1 and "HUT"
    for _, piece in ipairs(self.pieces or {}) do
        fn(piece, hut or piece.st_def.stands or piece.st_def.tower and "TOWER" or piece.st_def.door and "GATE" or "WALL")
    end
end

-- The Keep's cobbles turn with the camera just like the Keep, so that the two never shift against each other.
-- An entity of their own: a click on the ground does not climb the Keep.
function BastionPad:ShowRing(destroyed)
    if self.ring == nil then
        self.ring = FortView.Attach(self.inst, "st_keep_ring", "keep_ring", PadArt.TOWER_VIEWS)
        self.ring.AnimState:SetLayer(LAYER_BACKGROUND)
        self.ring.AnimState:SetSortOrder(1)
    end
    self.ring.AnimState:SetMultColour(unpack(destroyed and PadArt.FALLEN_TINT or { 1, 1, 1, 1 }))
end

function BastionPad:RefreshVisuals()
    local tier, destroyed, ptype, branch = self:GetState()
    local hurt, open = self:IsHurt(), self:IsOpen()
    -- A piece under attack is refreshed with every bite, but most bites change nothing you can see
    local look = table.concat({ tier, ptype, branch or "", tostring(destroyed), tostring(hurt), tostring(open) }, " ")
    if look == self.look then return end
    self.look = look

    PadBody.Set(self.inst, tier > 0 and not destroyed and (BOXES[ptype] and tier > 1 and "HUT" or ptype) or nil)
    if BOXES[ptype] and self.inst.MiniMapEntity then
        self.inst.MiniMapEntity:SetIcon(ptype == "STORAGE" and "dragonflychest.png" or "treasurechest.png")
        self.inst.MiniMapEntity:SetEnabled(true)
    end
    self:RefreshPieces(tier, destroyed, ptype, branch, hurt, open)
    if ptype == "CITADEL" then self:ShowRing(destroyed) end
end

return BastionPad
