-- scripts/prefabs/st_poison.lua
-- A puddle of the Spider Queen's poison. Drawing: Tools/art/queen.py. What it does to a player: components/bastion_hexed.lua.

local Lookout = require("lookout")
local CHECK = 0.25
local DRAWN = 0.92 -- units from the middle to the edge at scale 1

-- def: the Queen's entry in defs/enemies.lua
local function Spread(inst, def)
    local size = def.poison_radius / DRAWN
    inst.Transform:SetScale(size, size, size)
    inst:DoPeriodicTask(CHECK, function()
        local x, _, z = inst.Transform:GetWorldPosition()
        for _, player in ipairs(AllPlayers) do
            if player:IsValid() and player.components.bastion_hexed and not Lookout.IsUp(player) then
                local px, _, pz = player.Transform:GetWorldPosition()
                if (px - x) ^ 2 + (pz - z) ^ 2 <= def.poison_radius ^ 2 then player.components.bastion_hexed:Poison(def) end
            end
        end
    end)
    inst:DoTaskInTime(def.poison_puddle_seconds, inst.Remove)
end

return Prefab("st_poison", function()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("st_queen")
    inst.AnimState:SetBuild("st_queen")
    inst.AnimState:PlayAnimation("puddle", true)
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
    inst.AnimState:SetLayer(LAYER_BACKGROUND)
    inst.AnimState:SetSortOrder(3)
    inst.AnimState:SetLightOverride(0.25) -- it can be seen at night
    inst:AddTag("NOCLICK")
    inst:AddTag("FX")

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then return inst end

    inst.persists = false
    inst.Spread = Spread
    return inst
end, { Asset("ANIM", "anim/st_queen.zip") })
