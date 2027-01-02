-- scripts/components/auto_attacker.lua
-- The weapons a player owns. One of them is held and attacks by itself, whatever is in the free hand
-- (DST's hand slot, for an axe or pickaxe). Weapons are not items, so they take no inventory space.
-- BUGFIX #4: Queues attack visuals into TheWorld's 10 Hz proximity-filtered batch buffer.

local WEAPON_DATA = require("defs/weapons")
local WEAPON_DEFS = WEAPON_DATA.WEAPONS
local CardText = require("draft_card_text")
local WeaponPose = require("weapon_pose")
local WeaponWork = require("weapon_work")
local FriendlyFire = require("friendly_fire")
local Walls = require("walls")
local Lookout = require("lookout")
local Firewall = require("firewall")
local Damage = require("damage")
local Hexed = require("components/bastion_hexed")
local Tendrils = require("tendrils")
local OTHER_SIDE = require("defs/powerups").the_other_side
local CHARACTERS = require("defs/characters")
local Overtime = require("components/bastion_overtime")
local SPIN, JUMP = require("defs/powerups").unnecessary_spin, require("defs/powerups").commitment_issues

local AutoAttacker = Class(function(self, inst)
    self.inst = inst
    self.max_slots = WEAPON_DATA.MAX_SLOTS
    self.slots = {} -- array of { id, level, cooldown }
    self.held = nil -- id of the weapon in use
    self.random = math.random -- tests replace it
    self.inst:StartUpdatingComponent(self)
    local function Refresh() self:RefreshHeld() end
    self.inst:ListenForEvent("equip", Refresh)
    self.inst:ListenForEvent("unequip", Refresh)
    self.inst:ListenForEvent("newstate", function() WeaponPose.Show(self.inst, self.form and self.form.id or self.held) end) -- the tool while it works, else the weapon
end)

function AutoAttacker:AddWeapon(weapon_id)
    local def = WEAPON_DEFS[weapon_id]
    if def == nil then return false end

    for i = 1, #self.slots do
        if self.slots[i].id == weapon_id then
            if self.slots[i].level >= def.max_level then return false end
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

-- Switches to another of the player's own weapons. Not while transformed: then all of them are on hold.
function AutoAttacker:HoldWeapon(weapon_id)
    if self.inst.components.health and self.inst.components.health:IsDead() then return false end
    if self.form or self:GetLevel(weapon_id) == 0 or self.held == weapon_id then return false end
    self.held = weapon_id
    self:RefreshHeld()
    return true
end

-- What the character shows in the hand, and how well it chops and mines
function AutoAttacker:RefreshHeld()
    WeaponPose.Show(self.inst, self.form and self.form.id or self.held)
    local work = self.inst.components.workmultiplier
    for _, job in ipairs(work and WeaponWork.JOBS or {}) do work:AddMultiplier(ACTIONS[job.action], WeaponWork.Power(self.inst, job), "st_weapon") end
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

local function Length(dx, dz)
    local len = math.sqrt(dx * dx + dz * dz)
    if len < 0.001 then return 1, 0, 1 end
    return dx / len, dz / len, len
end

local function Turn(ux, uz, degrees)
    local a = math.rad(degrees)
    return ux * math.cos(a) - uz * math.sin(a), ux * math.sin(a) + uz * math.cos(a)
end

-- The share of its damage a gun keeps at this distance from the shooter. Other weapons keep all of it.
-- Counted from the gun's own range, so the longer reach on top of the Keep does not widen the weak zones.
local CLOSE = WEAPON_DATA.CLOSE_RANGE
function AutoAttacker:CloseRange(def, enemy)
    if def.school ~= "Gun" then return 1 end
    local px, _, pz = self.inst.Transform:GetWorldPosition()
    local x, _, z = enemy.Transform:GetWorldPosition()
    local far = math.sqrt((x - px) ^ 2 + (z - pz) ^ 2) / WEAPON_DEFS[def.id].range
    if far <= CLOSE.zone_1_to then return 1 - CLOSE.zone_1_less end
    if far <= CLOSE.zone_2_to then return 1 - CLOSE.zone_2_less end
    if far <= CLOSE.zone_3_to then return 1 - CLOSE.zone_3_less end
    return 1 - CLOSE.zone_3_less * math.max(0, 1 - far) / (1 - CLOSE.zone_3_to)
end

-- Everything one attack needs to know about its weapon
-- trigger: share of the chance to trigger on-hit skills, for extra bullets
function AutoAttacker:Hit(enemy, def, damage, origin, trigger)
    local extra, _, _, _, boss_less = self.inst.components.proc_engine:GetExtraShots(def.school) -- many bullets are for crowds
    if def.mark_seconds then
        Overtime.Mark(enemy, def)
        local x, _, z = enemy.Transform:GetWorldPosition()
        TheWorld:QueueBastionAttack("mark", x, z, x, z)
    end
    damage = damage * self:CloseRange(def, enemy)
    if (boss_less or def.boss_damage) and Damage.IsBoss(enemy) then damage = damage * math.max(0, 1 - extra * (boss_less or 0)) * (1 + (def.boss_damage or 0)) end
    self.inst.components.proc_engine:DealDamage(enemy, {
        base_damage = damage,
        school = def.school,
        proc_coeff = def.proc_coeff * (trigger or 1),
        bonus_crit_chance = def.bonus_crit_chance,
        knockback = def.knockback,
        origin_ent = origin,
        weapon_id = def.id,
    })
end

-- Melee weapons and claws do not reach through walls. nil for the others: arrows, shots and magic fly over them.
local function Reach(def, px, pz)
    if def.school ~= "Sword" then return end
    return function(e)
        local x, _, z = e.Transform:GetWorldPosition()
        return Walls.Between(px, pz, x, z) == nil
    end
end

-- The enemy in reach with the most health, the nearest of them if several have it
function AutoAttacker:Strongest(px, pz, range, reach)
    local best, most, best_d2 = nil, 0, 0
    for _, e in ipairs(TheWorld.components.spatial_grid:QueryRadius(px, pz, range, reach)) do
        local health, x, _, z = e.components.health.currenthealth, e.Transform:GetWorldPosition()
        local d2 = (x - px) ^ 2 + (z - pz) ^ 2
        if health > most or health == most and d2 < best_d2 then best, most, best_d2 = e, health, d2 end
    end
    return best
end

-- One shot along the direction (ux, uz). Returns where it ends, and the enemies it hit.
-- aimed: the enemy it was meant for. However many stand in front of it, the last hit is kept for that one
function AutoAttacker:Shoot(def, damage, px, pz, ux, uz, aimed, trigger)
    local hits = {}
    for _, e in ipairs(TheWorld.components.spatial_grid:QueryRadius(px + ux * (def.range * 0.5), pz + uz * (def.range * 0.5), def.range * 0.55, Reach(def, px, pz))) do
        local ex, _, ez = e.Transform:GetWorldPosition()
        local relx, relz = ex - px, ez - pz
        local proj = relx * ux + relz * uz
        if proj >= 0 and proj <= def.range and math.abs(relx * (-uz) + relz * ux) <= 1.25 then
            hits[#hits + 1] = { ent = e, dist = proj }
        end
    end
    table.sort(hits, function(a, b) return a.dist < b.dist end)
    local last = math.min(def.pierce or 1, #hits)
    for i = last + 1, #hits do if hits[i].ent == aimed then hits[last] = hits[i] end end
    local end_x, end_z, struck = px + ux * def.range, pz + uz * def.range, {}
    for i = 1, last do
        local hit_ent = hits[i].ent
        if i == last and hit_ent:IsValid() then
            local x, _, z = hit_ent.Transform:GetWorldPosition()
            end_x, end_z = x, z
        end
        self:Hit(hit_ent, def, damage, nil, trigger)
        struck[i] = hit_ent
    end
    return end_x, end_z, struck
end

-- Arrow with Commitment Issues: from the last enemy it hit on to the nearest one it has not
function AutoAttacker:Jump(def, damage, x, z, struck)
    local jumps, seen = self.inst.components.proc_engine:GetPower("commitment_issues") * JUMP.jumps_per_copy, {}
    if #struck == 0 then return end
    for _, e in ipairs(struck) do seen[e] = true end
    for _ = 1, jumps do
        local nearest, best_d2, nx, nz = nil, 1e12, nil, nil
        for _, e in ipairs(TheWorld.components.spatial_grid:QueryRadius(x, z, JUMP.jump_range)) do
            local ex, _, ez = e.Transform:GetWorldPosition()
            local d2 = (ex - x) ^ 2 + (ez - z) ^ 2
            if not seen[e] and d2 < best_d2 then nearest, best_d2, nx, nz = e, d2, ex, ez end
        end
        if nearest == nil then return end
        seen[nearest] = true
        self:Hit(nearest, def, damage * JUMP.jump_damage)
        self:Show(JUMP, x, z, nx, nz)
        x, z = nx, nz
    end
end

-- Unnecessary Spin: every few swings also hit everything around the player
function AutoAttacker:Spin(def, damage, px, pz, tx, tz)
    local copies = self.inst.components.proc_engine:GetPower("unnecessary_spin")
    if copies <= 0 then return end
    self.swings = (self.swings or 0) + 1
    if self.swings % SPIN.spin_every ~= 0 then return end
    local share = SPIN.spin_damage + SPIN.spin_per_copy * (copies - 1)
    for _, e in ipairs(TheWorld.components.spatial_grid:QueryRadius(px, pz, SPIN.spin_radius, Reach(def, px, pz))) do self:Hit(e, def, damage * share) end
    TheWorld:QueueBastionAttack("spin_" .. def.id, px, pz, tx, tz)
end

function AutoAttacker:Blast(def, damage, x, z, origin, reach, trigger)
    if Damage.IsFire(def.id) then Hexed.FireAt(x, z) end
    for _, e in ipairs(TheWorld.components.spatial_grid:QueryRadius(x, z, def.aoe_radius, reach)) do self:Hit(e, def, damage, origin, trigger) end
end

-- The first of these enemies that a fireball from (px, pz) to (x, z) would fly into, nearest first
local FIREBALL_WIDTH = 1 -- to each side: half a fireball and half a monster
local function InTheWay(enemies, px, pz, x, z)
    local ux, uz, dist = Length(x - px, z - pz)
    for _, e in ipairs(enemies) do
        local along = (e.x - px) * ux + (e.z - pz) * uz
        if along >= 0 and along < dist - 0.01 and math.abs((e.z - pz) * ux - (e.x - px) * uz) <= FIREBALL_WIDTH then return e end
    end
end

-- Where the extra shots of a gun or staff go: a gun fans them out, magic looks for other enemies first. No fireball
-- flies through an enemy: only those with a free way to them count, and on the way to nobody it explodes at the first one
function AutoAttacker:ExtraTargets(def, n, spread, px, pz, ux, uz, dist, nearest)
    local out, enemies = {}, {}
    if def.school == "Magic" then
        for _, e in ipairs(TheWorld.components.spatial_grid:QueryRadius(px, pz, def.range)) do
            local x, _, z = e.Transform:GetWorldPosition()
            enemies[#enemies + 1] = { x = x, z = z, d = (x - px) ^ 2 + (z - pz) ^ 2, ent = e }
        end
        table.sort(enemies, function(a, b) return a.d < b.d end)
        for _, e in ipairs(enemies) do
            if #out < n and e.ent ~= nearest and not InTheWay(enemies, px, pz, e.x, e.z) then out[#out + 1] = e end
        end
    end
    for i = #out + 1, n do -- to both sides in turn
        local sx, sz = Turn(ux, uz, math.ceil(i / 2) * spread * (i % 2 == 1 and 1 or -1))
        local x, z = px + sx * dist, pz + sz * dist
        local hit = InTheWay(enemies, px, pz, x, z)
        out[i] = { x = hit and hit.x or x, z = hit and hit.z or z, ux = sx, uz = sz }
    end
    return out
end

-- Cleaning oil makes it less, and so does Wilson's trait with every team level
function AutoAttacker:JamChance(def)
    local trait = CHARACTERS[self.inst.prefab]
    local trained = trait and trait.jam_less_per_team_level or 0
    local extra, _, _, per_shot = self.inst.components.proc_engine:GetExtraShots(def.school)
    return math.max(0, WEAPON_DATA.JAM_CHANCE + (def.extra_jam_chance or 0) + extra * (per_shot or 0) - (self.inst.components.proc_engine.jam_less or 0) - trained * (TheWorld.bastion_level or 1))
end

-- A gun that jams fires nothing
function AutoAttacker:Jam(px, pz)
    if TheWorld.QueueBastionAttack then TheWorld:QueueBastionAttack("gun_jam", px, pz, px, pz) end
    if self.inst.components.talker and GetTime() >= (self.next_moan or 0) then
        self.next_moan = GetTime() + 10
        self.inst.components.talker:Say("Jammed!")
    end
end

-- A staff that flares up in the hand, and casts nothing. The burn is a slow loss like hunger, not a hit: no werewolf, no holy shield. It never kills.
function AutoAttacker:Burn(def, px, pz)
    local health = self.inst.components.health
    if health == nil or health:IsDead() then return end
    if self.inst.components.bastion_burning then self.inst.components.bastion_burning:Ignite(0) end
    if TheWorld.QueueBastionAttack then TheWorld:QueueBastionAttack("staff_burn", px, pz, px, pz) end
    if self.inst.components.talker and GetTime() >= (self.next_moan or 0) then
        self.next_moan = GetTime() + 10
        self.inst.components.talker:Say("Ow! Hot!")
    end
end

-- Seconds until the next attack with this weapon
function AutoAttacker:WaitAfter(slot)
    local def, proc = WEAPON_DEFS[slot.id], self.inst.components.proc_engine
    local wait = CardText.WeaponTime(def, slot.level, proc and proc:GetAttackSpeedBonus())
    if proc then
        local extra, _, _, _, _, _, _, slow = proc:GetExtraShots(def.school)
        wait = wait * (1 + extra * (def.slow_per_extra_shot or slow or 0))
    end
    return wait
end

-- Held by a tendril: every attack cuts it as well. Fire does it more harm.
local function CutFree(tendril, def, damage)
    tendril:TakeDamage(damage * (Damage.IsFire(def.id) and OTHER_SIDE.tendril_fire_mult or 1))
end

-- form: what a transformed character fights with instead of the weapon
-- Returns whether it used its turn, and how many extra seconds a jam or a burn costs
function AutoAttacker:FireWeapon(slot, form)
    local def = form or WEAPON_DEFS[slot.id]
    local grid = TheWorld and TheWorld.components.spatial_grid
    local proc = self.inst.components.proc_engine
    if def == nil or grid == nil or proc == nil then return false end

    local power
    def, power = Lookout.Weapon(self.inst, def)
    if def == nil then return false end

    local px, _, pz = self.inst.Transform:GetWorldPosition()
    local reach = Reach(def, px, pz)
    local nearest = def.aim == "strongest" and self:Strongest(px, pz, def.range, reach) or grid:FindNearest(px, pz, def.range, reach)
    local held = Tendrils.Holding(self.inst)
    if nearest == nil then
        if held == nil then return false end
        WeaponPose.Attack(self.inst, def.id, px + 1, pz)
        CutFree(held, def, CardText.WeaponDamage(def, form and 1 or slot.level) * power)
        return true
    end

    if def.school == "Gun" and self.random() < self:JamChance(def) then
        self:Jam(px, pz)
        return true, WEAPON_DATA.JAM_SECONDS
    end
    if def.burn_chance and self.random() < def.burn_chance then -- once per attack, however many fireballs
        self:Burn(def, px, pz)
        return true, def.burn_seconds
    end

    local tx, _, tz = nearest.Transform:GetWorldPosition()
    local dmg = CardText.WeaponDamage(def, form and 1 or slot.level) * power
    local ux, uz, dist = Length(tx - px, tz - pz)
    local end_x, end_z = tx, tz

    if def.pattern == "cleave" then
        local aim_angle = math.atan2(tz - pz, tx - px)
        local half_arc = math.rad((def.arc_deg or 140) * 0.5)
        local function InArc(x, z)
            local ang = math.atan2(z - pz, x - px)
            return math.abs(math.atan2(math.sin(ang - aim_angle), math.cos(ang - aim_angle))) <= half_arc
        end
        local hits = 0
        for _, e in ipairs(grid:QueryRadius(px, pz, def.range, reach)) do
            local ex, _, ez = e.Transform:GetWorldPosition()
            if InArc(ex, ez) then
                self:Hit(e, def, dmg)
                hits = hits + 1
            end
        end
        self.inst:PushEvent("bastion_swing", { hits = hits })
        if def.player_damage then -- claws do not tell friend from foe
            FriendlyFire.Hit(self.inst, function(x, z) return (x - px) ^ 2 + (z - pz) ^ 2 <= def.range ^ 2 and InArc(x, z) end,
                def.player_damage, def.fort_damage, def.id, reach)
        end
    elseif def.pattern == "pierce_line" or def.pattern == "bullet" then
        local struck
        end_x, end_z, struck = self:Shoot(def, dmg, px, pz, ux, uz, def.aim and nearest or nil)
        if def.school == "Bow" then self:Jump(def, dmg, end_x, end_z, struck) end
    else -- "fireburst" and "slam" hit everything near the target
        self:Blast(def, dmg, tx, tz, nearest, reach)
    end
    WeaponPose.Attack(self.inst, def.id, tx, tz)
    self:Show(def, px, pz, end_x, end_z)

    local n, share, spread, _, _, miss_chance, trigger = proc:GetExtraShots(def.school)
    if n > 0 and def.pattern ~= "cleave" and def.pattern ~= "slam" then
        local missed = (miss_chance or 0) > 0 and self.random() < miss_chance and math.floor(self.random() * n) + 1 -- one extra shot, never the first
        for i, at in ipairs(self:ExtraTargets(def, n, spread, px, pz, ux, uz, dist, nearest)) do
            local x, z = at.x, at.z
            if i == missed then -- it flies past everything
                x, z = px + (at.ux or ux) * def.range, pz + (at.uz or uz) * def.range
            elseif def.aoe_radius then self:Blast(def, dmg * share, x, z, nil, nil, trigger) else x, z = self:Shoot(def, dmg * share, px, pz, at.ux, at.uz, nil, trigger) end
            self:Show(def, px, pz, x, z)
        end
    end
    if def.school == "Sword" and not form then self:Spin(def, dmg, px, pz, tx, tz) end
    if def.school == "Magic" then Firewall.Try(self.inst, px, pz, tx, tz) end
    if held then CutFree(held, def, dmg) end
    Tendrils.Try(self.inst, px, pz, tx, tz)
    return true
end

function AutoAttacker:Show(def, sx, sz, tx, tz)
    if TheWorld.QueueBastionAttack then TheWorld:QueueBastionAttack(def.id, sx, sz, tx, tz) end
end

-- def: from defs/forms.lua, or nil to go back to the weapon
function AutoAttacker:SetForm(def)
    self.form, self.form_cooldown, self.form_swipes, self.form_idle = def, 0, 0, 0
    self:RefreshHeld()
end

-- A transformed character swipes a few times in a row, then rests. Attack speed and his own skills shorten the rest.
function AutoAttacker:FightAsForm(dt)
    local def = self.form
    self.form_cooldown = self.form_cooldown - dt
    if self.form_cooldown > 0.001 then return end
    if not self:FireWeapon(nil, def) then
        self.form_cooldown, self.form_idle = 0.1, self.form_idle + 0.1
        if self.form_idle >= def.swipe_rest then self.form_swipes = 0 end -- nobody near for a while: he has rested
        return
    end
    self.form_idle, self.form_swipes = 0, self.form_swipes + 1 -- after the swipe: Paws for Applause counts the ones before it
    self.form_cooldown = def.swipe_gap
    local proc = self.inst.components.proc_engine
    if self.form_swipes >= proc:GetSwipes(def) then
        self.form_swipes = 0
        self.form_cooldown = proc:GetSwipeRest(def)
    end
end

function AutoAttacker:OnUpdate(dt)
    if self.inst.components.health and self.inst.components.health:IsDead() then
        return
    end
    if self.inst.components.bastion_hexed then dt = dt * self.inst.components.bastion_hexed:AttackShare() end -- webs
    for _, slot in ipairs(self.slots) do slot.cooldown = math.max(0, slot.cooldown - dt) end

    if self.form then
        return self:FightAsForm(dt)
    end

    local slot = self:GetActiveSlot()
    if slot == nil or slot.cooldown > 0 then return end
    local fired, lost = self:FireWeapon(slot)
    if fired then
        slot.cooldown = self:WaitAfter(slot) + (lost or 0)
    else
        slot.cooldown = 0.15 -- nothing in range, look again soon
    end
end

return AutoAttacker
