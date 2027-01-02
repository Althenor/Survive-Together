-- scripts/friendly_fire.lua
-- Attacks that also hurt teammates and the fortress: the werewolf's claws and the wall of fire.

local Damage = require("damage")
local Lookout = require("lookout")

local M = {}

-- Inside(x, z): true for the places that are hit. source is never hurt by it. cause: its id, which also gives the damage type
-- reach: function(player), false for those it cannot get at
function M.Hit(source, Inside, player_damage, fort_damage, cause, reach)
    for _, player in ipairs(AllPlayers) do
        local health = player:IsValid() and player.components.health
        if player ~= source and health and not health:IsDead() and not Lookout.IsUp(player) then
            local x, _, z = player.Transform:GetWorldPosition()
            if Inside(x, z) and (reach == nil or reach(player)) then
                local procs = player.components.proc_engine
                local damage = procs and procs:DamageTaken(player_damage, cause) or player_damage
                health:DoDelta(-damage, nil, cause, false, source, true)
                player:PushEvent("bastion_hurt")
                Damage.TryBurn(player, cause, 0, source)
            end
        end
    end
    for _, pad in ipairs(TheWorld.bastion_pads or {}) do
        local bp = pad:IsValid() and pad.components.bastion_pad
        if bp and bp.tier > 0 and not bp.is_destroyed and bp.pad_type ~= "ECONOMY" then
            local x, _, z = pad.Transform:GetWorldPosition()
            local hit = Inside(x, z)
            bp:ForEachPiece(function(piece) -- a wall is several steps long
                if hit then return end
                x, _, z = piece.Transform:GetWorldPosition()
                hit = Inside(x, z)
            end)
            if hit then bp:TakeDamage(fort_damage, nil, cause) end
        end
    end
end

return M
