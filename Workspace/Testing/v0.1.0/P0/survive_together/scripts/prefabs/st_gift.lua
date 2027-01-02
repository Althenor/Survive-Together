-- scripts/prefabs/st_gift.lua
-- A gift box that a monster dropped (loot.lua). The first living player to come close opens it, and everyone picks a card.

local REACH = 1.8

local function Open(inst)
    inst.opened = true
    inst.look:Cancel()
    inst.AnimState:PlayAnimation("unwrap")
    inst.SoundEmitter:PlaySound("dontstarve/common/together/packaged")
    inst:DoTaskInTime(0.67, inst.Remove) -- length of the animation
    TheNet:Announce("A gift box! Everyone picks a card.")
    TheWorld:PushEvent("bastion_bonus_cards", "gift_box")
end

local function Look(inst)
    for _, p in ipairs(AllPlayers) do
        if p:IsValid() and p.components.health and not p.components.health:IsDead() and p:GetDistanceSqToInst(inst) < REACH * REACH then
            return Open(inst)
        end
    end
    inst.wait = (inst.wait or 0) + 1
    if inst.wait % 10 == 0 then -- every two seconds
        inst.AnimState:PlayAnimation("jiggle_large2")
        inst.AnimState:PushAnimation("idle_large2", false)
    end
end

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("gift")
    inst.AnimState:SetBuild("gift")
    inst.AnimState:PlayAnimation("idle_large2")
    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.Transform:SetScale(0.7, 0.7, 0.7)
    inst.Light:SetRadius(1.6) -- to be found at night
    inst.Light:SetFalloff(0.8)
    inst.Light:SetIntensity(0.6)
    inst.Light:SetColour(1, 0.8, 0.4)
    inst.Light:Enable(true)
    inst:AddTag("NOCLICK") -- never in the way of click-to-move
    inst:AddTag("st_gift")

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end

    inst.persists = false
    inst.Open = Open
    inst.look = inst:DoPeriodicTask(0.2, Look, 0.5)
    return inst
end

return Prefab("st_gift", fn, { Asset("ANIM", "anim/gift.zip") })
