-- scripts/wall_fire.lua
-- The bite of a Crawling Horror sets hay and wood on fire, and the Horror disappears. The bitten wall, gate or tower burns down.
-- While pieces burn, the fire jumps to their neighbours: far along hay, only to the next piece along wood, never past stone.
-- A piece that caught fire this way loses a large part of its health, then its fire goes out. On the Keep the fire is weaker
-- and does not spread. Rain halves all of it: speed, distance and damage. The numbers are in defs/enemies.lua.

local F = require("defs/enemies").WALL_FIRE
local BLOCKS = require("walls").BLOCKS
local Damage = require("damage")
local TICK, NEXT = 0.5, 6.5 -- NEXT: the middles of two neighbours are at most this far apart

local M = { STARTS = { crawling_horror = true } }

local HAY = { burn = F.hay_burn, loses = F.hay_spread, reach = F.hay_reach, jump = F.hay_jump }
local WOOD = { burn = F.wood_burn, loses = F.wood_spread, reach = F.wood_reach, jump = F.wood_jump }

-- burn: the share of its full health a piece loses each second. loses: the share it loses in all when the fire jumped to it.
-- reach: how many pieces further the fire gets, on each side. jump: seconds until then. nil: it does not burn.
function M.Material(pad)
    if BLOCKS[pad.pad_type] then return ({ HAY, WOOD })[pad.tier] end
    if pad.pad_type == "CITADEL" then -- hay, hay and wood, wood
        local burn = ({ F.hay_burn, (F.hay_burn + F.wood_burn) / 2, F.wood_burn })[pad.tier]
        return burn and { burn = burn * F.keep_burn, reach = 0 }
    end
end

function M.Stop(pad)
    if pad.fire == nil then return end
    pad.fire:Cancel()
    pad.fire = nil
    pad:SetOnFire(false)
end

-- seen: the pieces this one fire has been to. left: how many pieces further it may still go
local function Burn(pad, seen, left, caught)
    local made_of, rain = M.Material(pad), Damage.Rain()
    seen[pad] = true
    pad.fire_left = pad.pad_type == "CITADEL" and F.keep_seconds or nil
    local to_lose, jump = caught and made_of.loses * rain or nil, made_of.jump and made_of.jump / rain

    local function Jump()
        jump = nil
        if left <= 0 then return end
        local x, _, z = pad.inst.Transform:GetWorldPosition()
        for _, other in ipairs(TheWorld.bastion_pads) do
            local bp = other:IsValid() and other.components.bastion_pad
            if bp and not seen[bp] and not bp.fire and BLOCKS[bp.pad_type] and not bp.is_destroyed then
                local ox, _, oz = other.Transform:GetWorldPosition()
                local next_to = M.Material(bp)
                if next_to and (ox - x) ^ 2 + (oz - z) ^ 2 <= NEXT ^ 2 then Burn(bp, seen, math.min(left, next_to.reach) - 1, true) end
            end
        end
    end

    pad:SetOnFire(true)
    pad.fire = pad.inst:DoPeriodicTask(TICK, function()
        local now = M.Material(pad)
        if now == nil or pad.is_destroyed then return M.Stop(pad) end
        local share = now.burn * TICK * Damage.Rain()
        if to_lose then
            share = math.min(share, to_lose)
            to_lose = to_lose - share
        end
        pad:TakeDamage(pad.max_hp * share)
        if jump then
            jump = jump - TICK
            if jump <= 0 or pad.is_destroyed then Jump() end
        end
        if pad.fire_left then pad.fire_left = pad.fire_left - TICK end
        if pad.is_destroyed or to_lose and to_lose < 1e-6 or pad.fire_left and pad.fire_left <= 0 then M.Stop(pad) end
    end)
end

-- Returns whether this is what set it on fire
function M.Ignite(pad)
    local made_of = M.Material(pad)
    if pad.is_destroyed or made_of == nil then return false end
    if pad.fire then
        if pad.fire_left then pad.fire_left = F.keep_seconds end -- another bite only starts the time over
        return false
    end
    Burn(pad, {}, math.floor(made_of.reach * Damage.Rain()), false)
    return true
end

-- Flames on both sides of the piece, light, sound and dark smoke, which only exist on this computer. x runs along it.
local AT = { WALL = { 1.8, 0.75, 1.5 }, GATE = { 1.3, 0.6, 1.5 }, TOWER = { 0.9, 1.3, 1.7 }, CITADEL = { 1.9, 2.6, 2.6 } } -- x, z, size
local HAY_FLAMES, SMOKE_EVERY, SMOKE_TIME = 1.4, 0.35, 1.2 -- hay burns higher

local function Child(pad)
    local fx = CreateEntity()
    fx.entity:AddTransform()
    fx.entity:AddAnimState()
    fx:AddTag("FX")
    fx:AddTag("NOCLICK")
    fx.persists = false
    fx.entity:SetParent(pad.inst.entity)
    return fx
end

local function Smoke(pad, x, size)
    local puff, elapsed, at = Child(pad), 0, (math.random() * 2 - 1) * x
    puff.AnimState:SetBank("small_puff")
    puff.AnimState:SetBuild("smoke_puff_small")
    puff.AnimState:PlayAnimation("puff")
    puff.AnimState:SetDeltaTimeMultiplier(0.6)
    puff.AnimState:SetFinalOffset(3)
    local function Place()
        local t = elapsed / SMOKE_TIME
        local s = size * (0.9 + 0.9 * t)
        puff.Transform:SetPosition(at, 1.8 + 3 * t, 0)
        puff.Transform:SetScale(s, s, s)
        puff.AnimState:SetMultColour(0.17, 0.15, 0.14, 0.75 * (1 - t))
    end
    Place()
    puff:DoPeriodicTask(0, function()
        elapsed = elapsed + FRAMES
        if elapsed < SMOKE_TIME then Place() else puff:Remove() end
    end)
end

function M.Draw(pad, kind, burning)
    if burning and pad.flames == nil then
        pad.flames = {}
        local x, z, size = unpack(AT[kind] or AT.WALL)
        if kind ~= "CITADEL" and pad._net_tier:value() == 1 then size = size * HAY_FLAMES end
        for i, at in ipairs({ { -x, z }, { 0, z }, { x, z }, { -x, -z }, { 0, -z }, { x, -z } }) do
            local flame = Child(pad)
            flame.Transform:SetPosition(at[1], 0.2, at[2])
            flame.Transform:SetScale(size, size, size)
            flame.AnimState:SetBank("campfire_fire")
            flame.AnimState:SetBuild("campfire_fire")
            flame.AnimState:PlayAnimation("level" .. (2 + i % 3), true)
            flame.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
            flame.AnimState:SetLightOverride(1)
            flame.AnimState:SetFinalOffset(2)
            pad.flames[i] = flame
        end
        local glow = pad.flames[1]
        glow.entity:AddLight()
        glow.entity:AddSoundEmitter()
        glow.Light:SetRadius(3 * size)
        glow.Light:SetFalloff(0.5)
        glow.Light:SetIntensity(0.8)
        glow.Light:SetColour(1.0, 0.55, 0.2)
        glow.Light:Enable(true)
        glow.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
        glow.SoundEmitter:PlaySound("dontstarve/common/treefire", "fire", 0.5)
        glow:DoPeriodicTask(SMOKE_EVERY, function() Smoke(pad, x, size) end, math.random() * SMOKE_EVERY)
    elseif not burning and pad.flames then
        for _, flame in ipairs(pad.flames) do if flame:IsValid() then flame:Remove() end end
        pad.flames = nil
    end
end
return M
