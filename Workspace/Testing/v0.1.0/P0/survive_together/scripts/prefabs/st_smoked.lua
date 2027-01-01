-- scripts/prefabs/st_smoked.lua
-- Smoked food: DST's cooked food, a little darker, which keeps much longer. Which ones there are: smoking.lua

local Smoking = require("smoking")
local KEEPS = require("defs/player").SURVIVAL.smoked_keeps

local prefabs = {}
for raw, cooked in pairs(Smoking.FOODS) do
    prefabs[#prefabs + 1] = Prefab(Smoking.Name(raw), function()
        local inst = Prefabs[cooked].fn()
        inst.AnimState:SetMultColour(0.70, 0.55, 0.45, 1)
        if not TheWorld.ismastersim then return inst end
        inst.components.inventoryitem:ChangeImageName(cooked)
        local perishable = inst.components.perishable
        if perishable then
            perishable:SetPerishTime(perishable.perishtime * KEEPS)
            perishable:StartPerishing()
        end
        return inst
    end, {}, { cooked })
end
return unpack(prefabs)
