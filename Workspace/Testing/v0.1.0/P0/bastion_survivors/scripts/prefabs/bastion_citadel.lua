-- scripts/prefabs/bastion_citadel.lua
local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("winona_battery_placement")
    inst.AnimState:SetBuild("winona_battery_placement")
    inst.AnimState:PlayAnimation("idle_small", true)
    inst.AnimState:SetMultColour(1.0, 0.88, 0.45, 1)
    inst.Transform:SetScale(1.75, 1.75, 1.75)

    inst.Light:Enable(true)
    inst.Light:SetRadius(12)
    inst.Light:SetFalloff(0.7)
    inst.Light:SetIntensity(0.85)
    inst.Light:SetColour(1.0, 0.85, 0.45)

    inst:AddTag("bastion_pad")
    inst:AddTag("bastion_citadel")
    inst:AddComponent("bastion_pad")

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst.components.bastion_pad:Setup(0, "CITADEL", "ballista")
    inst.persists = false
    return inst
end

return Prefab("bastion_citadel", fn)
