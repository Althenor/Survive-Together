-- scripts/smoking.lua
-- The Cosy Hearth smokes food instead of cooking it: each of these raw foods has a smoked version, which heals like the
-- cooked one and keeps much longer. Anything else is cooked as usual.

local M = {
    -- raw food and DST's cooked version of it
    FOODS = {
        berries = "berries_cooked", berries_juicy = "berries_juicy_cooked", carrot = "carrot_cooked", corn = "corn_cooked", pumpkin = "pumpkin_cooked",
        eggplant = "eggplant_cooked", durian = "durian_cooked", pomegranate = "pomegranate_cooked", dragonfruit = "dragonfruit_cooked",
        cave_banana = "cave_banana_cooked", watermelon = "watermelon_cooked", fig = "fig_cooked", tomato = "tomato_cooked", potato = "potato_cooked",
        onion = "onion_cooked", garlic = "garlic_cooked", pepper = "pepper_cooked", asparagus = "asparagus_cooked", cactus_meat = "cactus_meat_cooked",
        red_cap = "red_cap_cooked", green_cap = "green_cap_cooked", blue_cap = "blue_cap_cooked", moon_cap = "moon_cap_cooked",
        meat = "cookedmeat", smallmeat = "cookedsmallmeat", monstermeat = "cookedmonstermeat", drumstick = "drumstick_cooked",
        froglegs = "froglegs_cooked", batwing = "batwing_cooked", eel = "eel_cooked", plantmeat = "plantmeat_cooked",
        fishmeat = "fishmeat_cooked", fishmeat_small = "fishmeat_small_cooked", bird_egg = "bird_egg_cooked",
    },
}

function M.Name(raw) return "st_smoked_" .. raw end

-- Whether food heals more than raw food. DST calls everything cooked over a fire "..cooked.."
function M.IsWarm(prefab) return string.find(prefab, "cooked", 1, true) ~= nil or string.find(prefab, "st_smoked_", 1, true) ~= nil end

-- Makes a "cooker" component smoke
function M.Patch(cooker)
    local Cook = cooker.CookItem
    function cooker:CookItem(item, chef)
        local cookable = item and M.FOODS[item.prefab] and item.components.cookable
        if not cookable then return Cook(self, item, chef) end
        local product = cookable.product
        cookable.product = M.Name(item.prefab)
        local food = Cook(self, item, chef)
        if food == nil then cookable.product = product end
        return food
    end
end

return M
