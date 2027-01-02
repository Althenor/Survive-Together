-- scripts/components/proc_engine.lua
-- Handles Overcrit math, multiplicative damage buckets, knockback impulses,
-- anti-loop proc cascades (MAX_PROC_DEPTH = 2), and the powerups.

local POWERUPS = require("defs/powerups")
local PICKLES = POWERUPS.brine_pickled_cucumbers
local CHARACTERS = require("defs/characters")
local COMBAT = require("defs/player").COMBAT
local SLOTS_FULL_MIGHT = require("defs/weapons").SLOTS_FULL_MIGHT
local Damage = require("damage")
local Rarity = require("rarity")
local Overtime = require("components/bastion_overtime")
local Auras = require("auras")
local MAX_PROC_DEPTH = 2

local SPLIT = {} -- [school] = the powerup that adds shots to its weapons
for _, def in pairs(POWERUPS) do if def.extra_shots then SPLIT[def.needs] = def end end

local ProcEngine = Class(function(self, inst)
    self.inst = inst
    self.powerups = {} -- [powerup_id] = stack_count

    -- Base offensive stats (changed by powerups and the Forge)
    self.might_bonus = 0.0
    self.fallen_mult = 1.0 -- below 1 while the fortress has fallen
    self.rage_bonus = 0.0 -- Wolfgang; its own multiplier, so it also lifts every other bonus
    self.crit_chance = COMBAT.crit_chance
    self.crit_damage_bonus = COMBAT.crit_damage -- +1.0 = 2.0x on Tier 1 crit
    self.attack_speed_bonus = 0.0
    self.jam_less = 0 -- taken off the chance that a gun jams
    self.claw_bonus, self.claw_rest_less = 0, 0 -- from the Studded Collar
    self.armor = 0 -- from the Forge; same formula as enemy armour

    self.mandrake_cd = 0
    self.frenzy, self.frenzy_until = 0, 0 -- Impatient War Horn: kills in a row, and when they stop counting

    -- Screaming Mandrake Pocket triggers on taking damage (with cooldown)
    self.inst:ListenForEvent("bastion_hurt", function()
        self:TryMandrakeShriek()
    end)
    self.inst:StartUpdatingComponent(self)
end)

function ProcEngine:OnUpdate(dt)
    if self.mandrake_cd > 0 then
        self.mandrake_cd = self.mandrake_cd - dt
    end
end

function ProcEngine:AddPowerup(powerup_id, count)
    count = count or 1
    self.powerups[powerup_id] = (self.powerups[powerup_id] or 0) + count

    -- Apply passive locomotion bonus for Coward's Running Shoes immediately
    if powerup_id == "cowards_shoes" and self.inst.components.locomotor then
        local stacks = self:GetPower("cowards_shoes")
        local mult = 1.0 + stacks * POWERUPS.cowards_shoes.move_speed_per_stack
        self.inst.components.locomotor:SetExternalSpeedMultiplier(self.inst, "bastion_cowards_shoes", mult)
    end
    if powerup_id == PICKLES.id then self:EatPickles() end
end

-- Brine-Pickled Cucumbers: more maximum health, and a full heal. The dead get the higher maximum too, but it does
-- not wake them. After a saved game is loaded, bastion_kept.lua puts the old health back.
function ProcEngine:EatPickles()
    local health, trait = self.inst.components.health, CHARACTERS[self.inst.prefab]
    self.first_health = self.first_health or trait and trait.base_health or health.maxhealth
    local extra = math.floor(self.first_health * PICKLES.health_per_stack * self:GetPower(PICKLES.id) + 0.5)
    health.maxhealth = health.maxhealth + extra - (self.pickled or 0)
    self.pickled = extra
    if not health:IsDead() then health:DoDelta(health.maxhealth * PICKLES.heal_on_pick, false, PICKLES.id) end
end

-- Cards for weapons that came when nothing was left to upgrade
function ProcEngine:AddVeteran(count)
    self.veteran = (self.veteran or 0) + count
    self.might_bonus = self.might_bonus + SLOTS_FULL_MIGHT * count
end

function ProcEngine:GetStacks(powerup_id)
    return self.powerups[powerup_id] or 0
end

-- What the copies are worth: every third counts double, and a unique one counts once
function ProcEngine:GetPower(powerup_id)
    return Rarity.Power(powerup_id, self:GetStacks(powerup_id))
end

-- Shots added to every attack with a weapon of this school, their share of its damage, the degrees between them, what each one
-- adds to the chance of a jam and takes off the damage to bosses, the chance that one misses, their share of the chance to
-- trigger on-hit skills, and how much longer each one makes the wait
function ProcEngine:GetExtraShots(school)
    local def = SPLIT[school]
    local copies = def and self:GetPower(def.id) or 0
    if copies <= 0 then return 0 end
    local extra = def.extra_shots + def.extra_per_copy * (copies - 1)
    return extra, def.extra_damage, def.spread_deg, def.extra_jam, def.extra_boss_less,
        def.miss_from_copy and copies >= def.miss_from_copy and def.miss_chance + def.extra_miss * extra or 0, def.extra_trigger, def.extra_slow
end

-- Wolfgang as a werewolf: everything he does hurts enemies more (1 while he is himself), then swipes in a row, and the
-- seconds of rest after them
function ProcEngine:GetClawMultiplier()
    local wolf = self.inst.components.bastion_werewolf
    if wolf == nil or not wolf.active then return 1 end
    return 1 + self:GetPower("overdue_manicure") * POWERUPS.overdue_manicure.claw_damage_per_stack + self.claw_bonus + wolf:GetFrenzy()
        + self:GetPower("paws_for_applause") * POWERUPS.paws_for_applause.row_damage * self.inst.components.auto_attacker.form_swipes
end

function ProcEngine:GetSwipes(def)
    return def.swipes + self:GetPower("paws_for_applause") * POWERUPS.paws_for_applause.extra_swipes
end

function ProcEngine:GetSwipeRest(def)
    local rest = def.swipe_rest - self:GetPower("off_the_leash") * POWERUPS.off_the_leash.claw_rest_less_per_stack - self.claw_rest_less
    return math.max(def.swipe_rest_min, rest / (1 + self:GetAttackSpeedBonus()))
end

function ProcEngine:CountCoopBraceletAllies()
    if self:GetPower("best_friend_bracelets") <= 0 then return 0 end
    local allies = 0
    for _, p in ipairs(AllPlayers) do
        if p ~= self.inst and p:IsValid() and p.components.proc_engine then
            if p.components.proc_engine:GetStacks("best_friend_bracelets") > 0 then
                allies = allies + 1
            end
        end
    end
    return allies
end

function ProcEngine:GetTotalCritChance(weapon_bonus)
    local stacks_mag = self:GetPower("magnifying_glass")
    local stacks_dice = self:GetPower("loaded_maxwell_dice")
    local coop_allies = self:CountCoopBraceletAllies()
    return self.crit_chance
        + (weapon_bonus or 0)
        + stacks_mag * POWERUPS.magnifying_glass.crit_chance_per_stack
        + stacks_dice * POWERUPS.loaded_maxwell_dice.crit_chance_per_stack
        + coop_allies * POWERUPS.best_friend_bracelets.coop_crit_per_ally
end

function ProcEngine:GetTotalCritDamageBonus()
    local stacks_mag = self:GetPower("magnifying_glass")
    return self.crit_damage_bonus + stacks_mag * POWERUPS.magnifying_glass.crit_damage_per_stack
end

function ProcEngine:GetAttackSpeedBonus()
    local horn = POWERUPS.impatient_war_horn
    return self.attack_speed_bonus
        + self:GetPower("overcaffeinated_jellybeans") * POWERUPS.overcaffeinated_jellybeans.attack_speed_per_stack
        + (GetTime() < self.frenzy_until and self:GetPower("impatient_war_horn") * self.frenzy * horn.frenzy_speed_per_stack or 0)
end

function ProcEngine:AddFrenzy()
    local horn = POWERUPS.impatient_war_horn
    self.frenzy = math.min(horn.frenzy_kills, (GetTime() < self.frenzy_until and self.frenzy or 0) + 1)
    self.frenzy_until = GetTime() + horn.frenzy_duration
end

function ProcEngine:GetKnockbackMultiplier()
    local stacks_boot = self:GetPower("beefalo_boot")
    return math.max(0.2, 1.0 + stacks_boot * POWERUPS.beefalo_boot.knockback_per_stack)
end

-- id: what it comes from, for its damage type. DST's ordinary fire follows DST's rules.
function ProcEngine:DamageTaken(damage, id)
    return damage * 100 / (100 + math.max(0, self.armor)) * Auras.DamageShare(self.inst) * Damage.PlayerFactor(self.inst, id)
end

-- Counts a kill. depth: above 0 when it was not a direct hit
function ProcEngine:Killed(target, school, base_damage, depth)
    self:AddFrenzy()
    self.inst:PushEvent("bastion_kill", { target = target, school = school, base_damage = base_damage, depth = depth })
end

function ProcEngine:RollOvercrit(crit_chance)
    local c = math.max(0, crit_chance)
    local tier = math.floor(c)
    local frac = c - tier
    if math.random() < frac then
        tier = tier + 1
    end
    local mult = 1.0 + tier * self:GetTotalCritDamageBonus()
    return tier, mult
end

function ProcEngine:TryMandrakeShriek()
    local stacks = self:GetPower("screaming_mandrake")
    if stacks <= 0 or self.mandrake_cd > 0 then return end
    local grid = TheWorld and TheWorld.components.spatial_grid
    if grid == nil then return end

    local def = POWERUPS.screaming_mandrake
    self.mandrake_cd = def.cooldown
    local px, _, pz = self.inst.Transform:GetWorldPosition()
    local targets = grid:QueryRadius(px, pz, POWERUPS.screaming_mandrake.shriek_radius)
    for i = 1, #targets do
        if targets[i].components.horde_unit then
            targets[i].components.horde_unit:ApplyStun(POWERUPS.screaming_mandrake.stun_duration)
        end
    end
    if self.inst.components.talker then
        self.inst.components.talker:Say("MEEP! MEEP! MEEP!")
    end
end

-- Everything that makes this player's hits stronger, whatever they hit
function ProcEngine:GetDamageFactor()
    local might = math.max(0.25, 1.0 + self.might_bonus + self:CountCoopBraceletAllies() * POWERUPS.best_friend_bracelets.coop_might_per_ally)
    return might * (1 + self.rage_bonus) * self:GetClawMultiplier() * self.fallen_mult
end

-- opts.crit: { tier, factor }, when one roll counts for several targets
function ProcEngine:DealDamage(target, opts)
    if target == nil or not target:IsValid() or target.components.health == nil or target.components.health:IsDead() then
        return 0, 0
    end

    opts = opts or {}
    local base_dmg = opts.base_damage or 10
    local school = opts.school
    local proc_coeff = opts.proc_coeff or 1.0
    local proc_depth = opts.proc_depth or 0
    local knockback = opts.knockback or 0

    local m_elem = 1.0 + (opts.elem_bonus or 0)
    local crit_tier, m_crit
    if opts.crit then crit_tier, m_crit = opts.crit[1], opts.crit[2] else crit_tier, m_crit = self:RollOvercrit(self:GetTotalCritChance(opts.bonus_crit_chance)) end
    if crit_tier > 0 and self.inst.components.bastion_overtime then m_crit = m_crit * (1 + Overtime.WeakSpot(target)) end
    local m_vuln = 1.0 + Damage.Vulnerability(target)

    local armor = target.bastion_armor or 0
    local m_armor = 100 / (100 + math.max(0, armor - (opts.armor_pierce or 0)))

    local hit = base_dmg * self:GetDamageFactor() * m_elem * m_crit * m_armor
    local final_dmg = math.max(1, math.floor(hit * m_vuln * Damage.EnemyFactor(target, opts.weapon_id) + 0.5))

    target.components.health:DoDelta(-final_dmg, nil, opts.weapon_id or "bastion_weapon", false, self.inst, true)
    if target.components.health:IsDead() then
        self:Killed(target, school, base_dmg, proc_depth)
    else
        Damage.TryBurn(target, opts.weapon_id, hit, self.inst, nil, base_dmg)
    end

    -- Visual hit-flash juice
    if target:IsValid() and target.components.horde_unit ~= nil then
        target.components.horde_unit:TriggerHitFlash()
    end

    -- Kinetic world-space Megabonk knockback impulse
    if knockback > 0 and target:IsValid() and not target.components.health:IsDead() and target.components.horde_unit ~= nil then
        local px, _, pz = (opts.origin_ent or self.inst).Transform:GetWorldPosition()
        local tx, _, tz = target.Transform:GetWorldPosition()
        local dx, dz = tx - px, tz - pz
        local len = math.sqrt(dx * dx + dz * dz)
        if len > 0.001 then
            local speed = knockback * self:GetKnockbackMultiplier()
            target.components.horde_unit:ApplyKnockback(dx / len, dz / len, speed)
        end
    end

    -- Loaded Maxwell Dice: Tier 2+ Overcrits pop Gold!
    local dice_stacks = self:GetPower("loaded_maxwell_dice")
    if dice_stacks > 0 and crit_tier >= 2 and math.random() < (POWERUPS.loaded_maxwell_dice.overcrit_gold_chance * dice_stacks) then
        if TheWorld and TheWorld.AddBastionGold then
            TheWorld:AddBastionGold(1)
        end
    end

    -- Anti-infinite-loop proc cascade guard
    if proc_depth < MAX_PROC_DEPTH and proc_coeff > 0 then
        self:TriggerOnHitProcs(target, proc_coeff, proc_depth)
    end

    return final_dmg, crit_tier
end

function ProcEngine:TriggerOnHitProcs(target, proc_coeff, proc_depth)
    -- Copies of the first three only raise the chance, not the damage
    local child_depth = proc_depth + 1
    local child_coeff = (child_depth >= MAX_PROC_DEPTH) and 0 or (0.25 * proc_coeff)

    -- 1. Volt Goat Static Socks: Chain Lightning
    local sock_stacks = self:GetPower("volt_goat_socks")
    if sock_stacks > 0 and target:IsValid() then
        local p = math.min(1.0, POWERUPS.volt_goat_socks.base_proc_chance * sock_stacks * proc_coeff)
        if math.random() < p and TheWorld and TheWorld.components.spatial_grid then
            local tx, _, tz = target.Transform:GetWorldPosition()
            local nearby = TheWorld.components.spatial_grid:QueryRadius(tx, tz, POWERUPS.volt_goat_socks.chain_range)
            local hits = 0
            for i = 1, #nearby do
                local enemy = nearby[i]
                if enemy ~= target and enemy:IsValid() then
                    self:DealDamage(enemy, {
                        base_damage = POWERUPS.volt_goat_socks.chain_damage,
                        school = "Magic",
                        proc_coeff = child_coeff,
                        proc_depth = child_depth,
                        weapon_id = "volt_goat_socks",
                    })
                    hits = hits + 1
                    if hits >= POWERUPS.volt_goat_socks.chain_count then break end
                end
            end
        end
    end

    -- 2. Spontaneous Combustion Muffin: Ember Blast
    local muffin_stacks = self:GetPower("spontaneous_muffin")
    if muffin_stacks > 0 and target:IsValid() then
        local p = math.min(1.0, POWERUPS.spontaneous_muffin.base_proc_chance * muffin_stacks * proc_coeff)
        if math.random() < p and TheWorld and TheWorld.components.spatial_grid then
            local tx, _, tz = target.Transform:GetWorldPosition()
            local nearby = TheWorld.components.spatial_grid:QueryRadius(tx, tz, POWERUPS.spontaneous_muffin.blast_radius)
            for i = 1, #nearby do
                self:DealDamage(nearby[i], {
                    base_damage = POWERUPS.spontaneous_muffin.blast_damage,
                    school = "Magic",
                    proc_coeff = child_coeff,
                    proc_depth = child_depth,
                    knockback = POWERUPS.spontaneous_muffin.blast_knockback,
                    origin_ent = target,
                    weapon_id = "spontaneous_muffin",
                })
            end
        end
    end

    -- 3. Angry Bee in a Mason Jar: Sting + Slow
    local bee_stacks = self:GetPower("angry_bee_jar")
    if bee_stacks > 0 and target:IsValid() then
        local p = math.min(1.0, POWERUPS.angry_bee_jar.base_proc_chance * bee_stacks * proc_coeff)
        if math.random() < p then
            self:DealDamage(target, {
                base_damage = POWERUPS.angry_bee_jar.sting_damage,
                proc_coeff = child_coeff,
                proc_depth = child_depth,
                weapon_id = "angry_bee_jar",
            })
            if target:IsValid() and target.components.horde_unit then
                target.components.horde_unit:ApplySlow(POWERUPS.angry_bee_jar.slow_mult, POWERUPS.angry_bee_jar.slow_duration)
            end
        end
    end

    -- 4. Weaponized Wet Goop: Armor Vulnerability + Slow
    local goop_stacks = self:GetPower("weaponized_wet_goop")
    if goop_stacks > 0 and target:IsValid() then
        local p = math.min(1.0, POWERUPS.weaponized_wet_goop.base_proc_chance * goop_stacks * proc_coeff)
        if math.random() < p then
            local goop = POWERUPS.weaponized_wet_goop
            target.bastion_vuln = math.min(goop.vuln_max, Damage.Vulnerability(target) + goop.vuln_bonus)
            target.bastion_vuln_until = GetTime() + goop.duration
            if target.components.horde_unit then
                target.components.horde_unit:ApplySlow(POWERUPS.weaponized_wet_goop.slow_mult, POWERUPS.weaponized_wet_goop.duration)
            end
        end
    end
end

return ProcEngine
