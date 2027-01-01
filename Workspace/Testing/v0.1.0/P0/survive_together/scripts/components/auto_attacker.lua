-- scripts/components/auto_attacker.lua
-- The weapons a player owns. One of them is held and attacks by itself, whatever is in the free hand
-- (DST's hand slot, for an axe or pickaxe). Weapons are not items, so they take no inventory space.
-- BUGFIX #4: Queues attack visuals into TheWorld's 10 Hz proximity-filtered batch buffer.

local WEAPON_DATA = require("defs/weapons")
local WEAPON_DEFS = WEAPON_DATA.WEAPONS
local CardText = require("draft_card_text")
local WeaponPose = require("weapon_pose")
local Chopping = require("chopping")

local AutoAttacker = Class(function(self, inst)
    self.inst = inst
    self.max_slots = WEAPON_DATA.MAX_SLOTS
    self.slots = {} -- array of { id, level, cooldown }
    self.held = nil -- id of the weapon in use
    self.inst:StartUpdatingComponent(self)
    local function Refresh() self:RefreshHeld() end
    self.inst:ListenForEvent("equip", Refresh)
    self.inst:ListenForEvent("unequip", Refresh)
    self.inst:ListenForEvent("newstate", function() WeaponPose.Show(self.inst, self.held) end) -- the tool while it works, else the weapon
end)

function AutoAttacker:AddWeapon(weapon_id)
    local def = WEAPON_DEFS[weapon_id]
    if def == nil then return false end

    for i = 1, #self.slots do
        if self.slots[i].id == weapon_id then
            if self.slots[i].level >= WEAPON_DATA.MAX_LEVEL then return false end
            self.slots[i].level = self.slots[i].level + 1
            return true
        end
    end

    if #self.slots >= self.max_slots then
        return false
    end

    self.slots[#self.slots + 1] = {
        id = weapon_id,
        level = 1,
        cooldown = 0.25,
    }
    if self.held == nil then
        self.held = weapon_id -- the starting weapon; later ones wait until the player picks them
        self:RefreshHeld()
    end
    return true
end

-- Switches to another of the player's own weapons
function AutoAttacker:HoldWeapon(weapon_id)
    if self.inst.components.health and self.inst.components.health:IsDead() then return false end
    if self:GetLevel(weapon_id) == 0 or self.held == weapon_id then return false end
    self.held = weapon_id
    self:RefreshHeld()
    return true
end

-- What the character shows in the hand, and how well it chops
function AutoAttacker:RefreshHeld()
    WeaponPose.Show(self.inst, self.held)
    local work = self.inst.components.workmultiplier
    if work then work:AddMultiplier(ACTIONS.CHOP, Chopping.Power(self.inst), "st_weapon") end
end

function AutoAttacker:GetActiveSlot()
    for _, slot in ipairs(self.slots) do
        if slot.id == self.held then return slot end
    end
end

function AutoAttacker:GetLevel(weapon_id)
    for _, slot in ipairs(self.slots) do
        if slot.id == weapon_id then return slot.level end
    end
    return 0
end

function AutoAttacker:GetWeapons()
    return self.slots
end

local function QueueAttack(player, id, sx, sz, tx, tz)
    WeaponPose.Attack(player, id, tx, tz)
    if TheWorld and TheWorld.QueueBastionAttack then
        TheWorld:QueueBastionAttack(id, sx, sz, tx, tz)
    end
end

function AutoAttacker:FireWeapon(slot)
    local def = WEAPON_DEFS[slot.id]
    local grid = TheWorld and TheWorld.components.spatial_grid
    local proc = self.inst.components.proc_engine
    if def == nil or grid == nil or proc == nil then return false end

    local px, _, pz = self.inst.Transform:GetWorldPosition()
    local nearest = grid:FindNearest(px, pz, def.range)
    if nearest == nil then
        return false
    end

    local tx, _, tz = nearest.Transform:GetWorldPosition()
    local dmg = CardText.WeaponDamage(def, slot.level)

    if def.pattern == "cleave" then
        local aim_angle = math.atan2(tz - pz, tx - px)
        local half_arc = math.rad((def.arc_deg or 140) * 0.5)
        local targets = grid:QueryRadius(px, pz, def.range)
        for i = 1, #targets do
            local e = targets[i]
            local ex, _, ez = e.Transform:GetWorldPosition()
            local ang = math.atan2(ez - pz, ex - px)
            local diff = math.abs(math.atan2(math.sin(ang - aim_angle), math.cos(ang - aim_angle)))
            if diff <= half_arc then
                proc:DealDamage(e, {
                    base_damage = dmg,
                    school = def.school,
                    proc_coeff = def.proc_coeff,
                    knockback = def.knockback,
                    weapon_id = def.id,
                })
            end
        end
        QueueAttack(self.inst, def.id, px, pz, tx, tz)

    elseif def.pattern == "pierce_line" or def.pattern == "bullet" then
        local dx, dz = tx - px, tz - pz
        local len = math.sqrt(dx * dx + dz * dz)
        if len < 0.001 then dx, dz, len = 1, 0, 1 end
        local ux, uz = dx / len, dz / len
        local candidates = grid:QueryRadius(px + ux * (def.range * 0.5), pz + uz * (def.range * 0.5), def.range * 0.55)
        local hits = {}
        for i = 1, #candidates do
            local e = candidates[i]
            local ex, _, ez = e.Transform:GetWorldPosition()
            local relx, relz = ex - px, ez - pz
            local proj = relx * ux + relz * uz
            if proj >= 0 and proj <= def.range then
                local perp = math.abs(relx * (-uz) + relz * ux)
                if perp <= 1.25 then
                    hits[#hits + 1] = { ent = e, dist = proj }
                end
            end
        end
        table.sort(hits, function(a, b) return a.dist < b.dist end)
        local max_pierce = def.pierce or 1
        local end_x, end_z = px + ux * def.range, pz + uz * def.range
        for i = 1, math.min(max_pierce, #hits) do
            local hit_ent = hits[i].ent
            if i == math.min(max_pierce, #hits) and hit_ent:IsValid() then
                end_x, _, end_z = hit_ent.Transform:GetWorldPosition()
            end
            proc:DealDamage(hit_ent, {
                base_damage = dmg,
                school = def.school,
                proc_coeff = def.proc_coeff,
                bonus_crit_chance = def.bonus_crit_chance,
                knockback = def.knockback,
                weapon_id = def.id,
            })
        end
        QueueAttack(self.inst, def.id, px, pz, end_x, end_z)

    elseif def.pattern == "fireburst" then
        local targets = grid:QueryRadius(tx, tz, def.aoe_radius or 2.5)
        for i = 1, #targets do
            proc:DealDamage(targets[i], {
                base_damage = dmg,
                school = def.school,
                proc_coeff = def.proc_coeff,
                knockback = def.knockback,
                origin_ent = nearest,
                weapon_id = def.id,
            })
        end
        QueueAttack(self.inst, def.id, px, pz, tx, tz)
    end

    return true
end

function AutoAttacker:OnUpdate(dt)
    if self.inst.components.health and self.inst.components.health:IsDead() then
        return
    end
    for _, slot in ipairs(self.slots) do slot.cooldown = math.max(0, slot.cooldown - dt) end

    local slot = self:GetActiveSlot()
    if slot == nil or slot.cooldown > 0 then return end
    if self:FireWeapon(slot) then
        local proc = self.inst.components.proc_engine
        slot.cooldown = CardText.WeaponTime(WEAPON_DEFS[slot.id], slot.level, proc and proc:GetAttackSpeedBonus())
    else
        slot.cooldown = 0.15 -- nothing in range, look again soon
    end
end

return AutoAttacker
