-- scripts/prefabs/xp_gem.lua
-- Passive networked XP gem managed centrally by TheWorld.components.xp_manager (zero per-gem timers).

local function ApplyTierVisuals(inst, xp)
    if xp >= 100 then
        inst.AnimState:SetMultColour(1.0, 0.85, 0.20, 1) -- Tier 4 Solar Gold
        inst.Transform:SetScale(1.15, 1.15, 1.15)
    elseif xp >= 25 then
        inst.AnimState:SetMultColour(1.0, 0.25, 0.35, 1) -- Tier 3 Crimson Ruby
        inst.Transform:SetScale(0.95, 0.95, 0.95)
    elseif xp >= 5 then
        inst.AnimState:SetMultColour(0.75, 0.35, 1.0, 1) -- Tier 2 Violet
        inst.Transform:SetScale(0.80, 0.80, 0.80)
    else
        inst.AnimState:SetMultColour(0.25, 0.9, 1.0, 1)  -- Tier 1 Cyan
        inst.Transform:SetScale(0.65, 0.65, 0.65)
    end
end

local function OnXPDirty(inst)
    ApplyTierVisuals(inst, inst._net_xp:value())
end

local function SetXPValue(inst, val)
    inst.xp_value = val
    if TheWorld.ismastersim then
        inst._net_xp:set(math.min(65535, math.max(1, math.floor(val))))
    end
    ApplyTierVisuals(inst, val)
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("goldnugget")
    inst.AnimState:SetBuild("gold_nugget")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("xp_gem")
    inst:AddTag("NOCLICK") -- Never hijack click-to-move!

    inst._net_xp = net_ushortint(inst.GUID, "xp_gem.val", "xpgemdirty")
    if not TheWorld.ismastersim then
        inst:ListenForEvent("xpgemdirty", OnXPDirty)
    end

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst.xp_value = 3
    inst.SetXPValue = SetXPValue
    inst:SetXPValue(3)
    inst.persists = false
    return inst
end

return Prefab("xp_gem", fn)
