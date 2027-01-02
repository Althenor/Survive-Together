-- scripts/prefabs/st_iron.lua
-- Iron, a material of ours: clockworks leave it behind, and the Forge needs it. It goes into the backpack like any other.

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("st_iron_bar")
    inst.AnimState:SetBuild("st_iron_bar")
    inst.AnimState:PlayAnimation("idle")

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_LARGEITEM
    return inst
end

return Prefab("st_iron", fn, { Asset("ANIM", "anim/st_iron_bar.zip") })
