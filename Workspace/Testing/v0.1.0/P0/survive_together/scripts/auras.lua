-- scripts/auras.lua
-- What a paladin does for everyone close by: less damage, and for a moment none at all (components/bastion_paladin.lua).

local M = {}

-- The share of damage this player still takes. The best aura counts; two paladins do not add up.
function M.DamageShare(player)
    local x, _, z = player.Transform:GetWorldPosition()
    local own, share = player.components.bastion_paladin, 1
    local function Look(paladin)
        if paladin:IsShielding() then share = 0 else share = math.min(share, 1 - paladin:GetAura()) end
    end
    if own then Look(own) end
    for _, other in ipairs(AllPlayers) do
        local paladin = other ~= player and other:IsValid() and other.components.bastion_paladin
        if paladin and paladin:IsNear(x, z) then Look(paladin) end
    end
    return own and share * (1 - own:GetCrowdGuard()) or share
end

return M
