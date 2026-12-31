-- scripts/prefabs/st_weapon.lua
-- One equippable item per weapon in defs/weapons.lua. Holding it is what makes that weapon attack
-- (components/auto_attacker.lua); the item itself deals no damage.

local WEAPONS = require("defs/weapons").WEAPONS
local POSES = require("weapon_pose").POSES

local GROUND = { -- how it looks lying on the ground
    iron_broadsword    = { bank = "nightmaresword", build = "nightmaresword", anim = "idle" },
    halberd            = { bank = "spear_gungnir", build = "spear_gungnir", anim = "idle" },
    battle_spear       = { bank = "spear_wathgrithr", build = "swap_spear_wathgrithr", anim = "idle" },
    ham_bat            = { bank = "ham_bat", build = "ham_bat", anim = "idle" },
    morning_star       = { bank = "nightstick", build = "nightstick", anim = "idle" },
    ember_staff        = { bank = "staffs", build = "staffs", anim = "redstaff" },
    hunters_longbow    = { bank = "blow_dart", build = "blow_dart", anim = "idle_pipe" },
    flintlock_repeater = { bank = "blow_dart", build = "blow_dart", anim = "idle_houndstooth" },
}

local function OnEquip(inst, owner)
    local pose = POSES[inst.st_weapon_id]
    owner.AnimState:OverrideSymbol("swap_object", pose.build, pose.symbol)
    owner.AnimState:Show("ARM_carry")
    owner.AnimState:Hide("ARM_normal")
end

local function OnUnequip(inst, owner)
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
end

-- A weapon belongs to its player's build, so a dropped one comes straight back
local function OnDropped(inst)
    inst:DoTaskInTime(0, function()
        local owner = inst.st_owner
        if owner and owner:IsValid() and inst.components.inventoryitem.owner == nil and not owner.components.inventory:IsFull() then
            owner.components.inventory:GiveItem(inst)
        end
    end)
end

local function MakeWeapon(id)
    local pose, ground = POSES[id], GROUND[id]
    local assets = {
        Asset("ANIM", "anim/" .. ground.build .. ".zip"),
        Asset("ANIM", "anim/" .. pose.build .. ".zip"),
    }
    return Prefab("st_weapon_" .. id, function()
        local inst = CreateEntity()
        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()
        MakeInventoryPhysics(inst)
        inst.AnimState:SetBank(ground.bank)
        inst.AnimState:SetBuild(ground.build)
        inst.AnimState:PlayAnimation(ground.anim)
        inst:AddTag("st_weapon")
        inst.st_weapon_id = id
        local chop_power = WEAPONS[id].chop_power
        if chop_power then
            inst:AddTag("tool")
            inst:AddTag("CHOP_tool")
        end

        inst.entity:SetPristine()
        if not TheWorld.ismastersim then return inst end

        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem:ChangeImageName(WEAPONS[id].icon)
        inst.components.inventoryitem.keepondeath = true
        inst.components.inventoryitem:SetOnDroppedFn(OnDropped)
        inst:AddComponent("equippable")
        inst.components.equippable:SetOnEquip(OnEquip)
        inst.components.equippable:SetOnUnequip(OnUnequip)
        if chop_power then
            inst:AddComponent("tool")
            inst.components.tool:SetAction(ACTIONS.CHOP, chop_power)
        end
        inst.persists = false -- handed out again when the player joins
        return inst
    end, assets)
end

local prefabs = {}
for id in pairs(WEAPONS) do prefabs[#prefabs + 1] = MakeWeapon(id) end
return unpack(prefabs)
