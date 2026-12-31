-- scripts/components/auto_attacker.lua
-- Vampire Survivors-style multi-slot auto-attacking weapon manager.
-- BUGFIX #4: Queues attack visuals into TheWorld's 10 Hz proximity-filtered batch buffer.

local WEAPON_DATA = require("defs/weapons")
local WEAPON_DEFS = WEAPON_DATA.WEAPONS
local TOOL_DEFS = WEAPON_DATA.TOOLS -- keyed by DST prefab; weaker than any weapon, and they never gain levels
local ScaledWeaponDamage = require("draft_card_text").WeaponDamage
local WeaponPose = require("weapon_pose")

local AutoAttacker = Class(function(self, inst)
    self.inst = inst
    self.max_slots = WEAPON_DATA.MAX_SLOTS
    self.slots = {} -- array of { id, level, cooldown }
    self.tool_slots = {} -- the same for tools, by id; they take no weapon slot
    self.check_in = 1 -- seconds until KeepWeapons looks again
    self.inst:StartUpdatingComponent(self)
end)

function AutoAttacker:AddWeapon(weapon_id)
    local def = WEAPON_DEFS[weapon_id]
    if def == nil then return false end

    for i = 1, #self.slots do
        if self.slots[i].id == weapon_id then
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
    self:GiveWeaponItem(self.slots[#self.slots])
    return true
end

function AutoAttacker:GiveWeaponItem(slot)
    local inventory = self.inst.components.inventory
    if inventory == nil then return end
    slot.item = SpawnPrefab("st_weapon_" .. slot.id)
    slot.item.st_owner = self.inst
    if #self.slots == 1 then
        inventory:Equip(slot.item) -- the starting weapon is ready at once; later ones wait in the inventory
    else
        self:MakeRoom()
        inventory:GiveItem(slot.item)
    end
end

-- With a full inventory DST would leave the weapon on the ground, so something else goes there instead:
-- food and the like if there is any, otherwise a tool or a spare piece of armour, from the last slot backwards.
function AutoAttacker:MakeRoom()
    local inventory = self.inst.components.inventory
    if not inventory:IsFull() then return end
    local out
    for k = inventory.maxslots, 1, -1 do
        local item = inventory.itemslots[k]
        if item and item.st_weapon_id == nil then
            if item.components.equippable == nil then
                out = item
                break
            end
            out = out or item
        end
    end
    if out == nil then return end
    inventory:DropItem(out, true, true)
    if self.inst.components.talker then
        self.inst.components.talker:Say("My hands are full. I put down " .. out:GetDisplayName() .. ".")
    end
end

-- A weapon belongs to its player. One that was dropped, put into a chest or destroyed comes back.
function AutoAttacker:KeepWeapons()
    local inventory = self.inst.components.inventory
    if inventory == nil then return end
    for _, slot in ipairs(self.slots) do
        local item = slot.item
        if item == nil or not item:IsValid() then
            self:GiveWeaponItem(slot)
        elseif item.components.inventoryitem:GetGrandOwner() ~= self.inst then
            if item.components.inventoryitem.owner then item.components.inventoryitem:RemoveFromOwner(true) end
            self:MakeRoom()
            inventory:GiveItem(item)
        end
    end
end

-- Puts one of the player's own weapons in their hands; the one they held goes back into the inventory
function AutoAttacker:HoldWeapon(weapon_id)
    if self.inst.components.health and self.inst.components.health:IsDead() then return false end
    if self:GetLevel(weapon_id) == 0 or self:GetEquippedId() == weapon_id then return false end
    self:KeepWeapons()
    for _, slot in ipairs(self.slots) do
        if slot.id == weapon_id then return self.inst.components.inventory:Equip(slot.item) end
    end
end

-- Only the weapon or tool in the player's hands attacks
function AutoAttacker:GetEquippedId()
    local inventory = self.inst.components.inventory
    local item = inventory and inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
    return item and (item.st_weapon_id or (TOOL_DEFS[item.prefab] and item.prefab)) or nil
end

function AutoAttacker:GetActiveSlot()
    local id = self:GetEquippedId()
    if TOOL_DEFS[id] then
        self.tool_slots[id] = self.tool_slots[id] or { id = id, level = 1, cooldown = 0.25 }
        return self.tool_slots[id]
    end
    for _, slot in ipairs(self.slots) do
        if slot.id == id then return slot end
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
    local def = WEAPON_DEFS[slot.id] or TOOL_DEFS[slot.id]
    local grid = TheWorld and TheWorld.components.spatial_grid
    local proc = self.inst.components.proc_engine
    if def == nil or grid == nil or proc == nil then return false end

    local px, _, pz = self.inst.Transform:GetWorldPosition()
    local nearest = grid:FindNearest(px, pz, def.range)
    if nearest == nil then
        return false
    end

    local tx, _, tz = nearest.Transform:GetWorldPosition()
    local dmg = ScaledWeaponDamage(def, slot.level)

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
    self.check_in = self.check_in - dt
    if self.check_in <= 0 then
        self.check_in = 1
        self:KeepWeapons()
    end
    local atk_spd = self.inst.components.proc_engine and self.inst.components.proc_engine.attack_speed_bonus or 0

    for _, slot in ipairs(self.slots) do slot.cooldown = math.max(0, slot.cooldown - dt) end
    for _, slot in pairs(self.tool_slots) do slot.cooldown = math.max(0, slot.cooldown - dt) end

    local slot = self:GetActiveSlot()
    if slot == nil or slot.cooldown > 0 then return end
    if self:FireWeapon(slot) then
        local def = WEAPON_DEFS[slot.id] or TOOL_DEFS[slot.id]
        slot.cooldown = math.max(def.min_cd, def.base_cd / math.max(0.25, 1.0 + atk_spd))
    else
        slot.cooldown = 0.15 -- nothing in range, look again soon
    end
end

return AutoAttacker
