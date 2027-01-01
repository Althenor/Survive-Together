-- scripts/prefabs/st_hearth.lua
-- The Cosy Hearth inside the fortress, from the card of that name. Food cooked on it is smoked: smoking.lua.
-- It also heals everyone inside the walls: fort_upgrades.lua. Drawing: Tools/draw_fort.py.

local PadBody = require("pad_body")
local Smoking = require("smoking")

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    -- Round, so it looks the same from every side and one picture is enough
    inst.AnimState:SetBank("st_smoker")
    inst.AnimState:SetBuild("st_smoker")
    inst.AnimState:PlayAnimation("smoker")
    inst.Light:SetRadius(4)
    inst.Light:SetFalloff(0.6)
    inst.Light:SetIntensity(0.75)
    inst.Light:SetColour(1, 0.75, 0.45)
    inst.Light:Enable(true)

    inst:AddTag("st_hearth")
    inst:AddTag("structure")
    inst:AddTag("cooker")
    inst:SetPhysicsRadiusOverride(1.1)
    inst:DoTaskInTime(0, function() PadBody.Set(inst, "HEARTH") end)

    local flame = CreateEntity() -- only on this computer
    flame.entity:AddTransform()
    flame.entity:AddAnimState()
    flame:AddTag("FX")
    flame:AddTag("NOCLICK")
    flame.persists = false
    flame.entity:SetParent(inst.entity)
    flame.Transform:SetPosition(0, 0.55, 0)
    flame.Transform:SetScale(0.55, 0.55, 0.55)
    flame.AnimState:SetBank("campfire_fire")
    flame.AnimState:SetBuild("campfire_fire")
    flame.AnimState:PlayAnimation("level2", true)
    flame.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    flame.AnimState:SetLightOverride(1)
    flame.AnimState:SetFinalOffset(1)
    inst.st_flame = flame

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst.persists = false -- like the fortress
    inst:AddComponent("inspectable")
    inst:AddComponent("cooker")
    Smoking.Patch(inst.components.cooker)
    inst.SoundEmitter:PlaySound("dontstarve/common/campfire", "fire")
    inst.SoundEmitter:SetParameter("fire", "intensity", 0.3)
    return inst
end

return Prefab("st_hearth", fn, { Asset("ANIM", "anim/st_smoker.zip"), Asset("ANIM", "anim/campfire_fire.zip") }, { "collapse_small" })
