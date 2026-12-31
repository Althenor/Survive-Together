-- scripts/prefabs/bastion_box.lua
-- The team's storage box inside the fortress. components/bastion_backpack.lua empties backpacks into it.

local assets = { Asset("ANIM", "anim/dragonfly_chest.zip") }

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()

    inst.MiniMapEntity:SetIcon("dragonflychest.png")
    inst.AnimState:SetBank("dragonfly_chest")
    inst.AnimState:SetBuild("dragonfly_chest")
    inst.AnimState:PlayAnimation("closed")
    inst:AddTag("NOCLICK")
    inst:AddTag("structure")

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end
    inst.persists = false -- placed again whenever the world loads
    return inst
end

return Prefab("bastion_box", fn, assets)
