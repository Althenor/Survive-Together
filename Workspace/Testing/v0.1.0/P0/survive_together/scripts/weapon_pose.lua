-- scripts/weapon_pose.lua
-- How each weapon looks in the character's hands (prefabs/st_weapon.lua) and, on the server, its attack animation.
-- DST cannot play an attack over the run animation, so the pose only happens while standing still;
-- attack_fx.lua covers the moving case with a sweeping sword and flying shots.

local SWING = { "atk_pre", "atk" }
local SHOOT = { "dart" }

local POSES = {
    iron_broadsword    = { build = "st_knight_sword", symbol = "st_knight_sword", anims = SWING, sound = "dontstarve/wilson/attack_weapon" }, -- our own drawing: art/README.md
    halberd            = { build = "st_halberd", symbol = "st_halberd", anims = SWING, sound = "dontstarve/wilson/attack_weapon" }, -- our own drawing: art/README.md
    battle_spear       = { build = "swap_spear_wathgrithr", symbol = "swap_spear_wathgrithr", anims = SWING, sound = "dontstarve/wilson/attack_weapon" },
    ham_bat            = { build = "swap_ham_bat", symbol = "swap_ham_bat", anims = SWING, sound = "dontstarve/wilson/attack_weapon" },
    morning_star       = { build = "swap_nightstick", symbol = "swap_nightstick", anims = SWING, sound = "dontstarve/wilson/attack_weapon" },
    ember_staff        = { build = "swap_staffs", symbol = "swap_redstaff", anims = SWING, sound = "dontstarve/wilson/attack_firestaff" },
    hunters_longbow    = { build = "swap_blowdart_pipe", symbol = "swap_blowdart_pipe", anims = SHOOT, sound = "dontstarve/wilson/blowdart_shoot" },
    flintlock_repeater = { build = "swap_houndstooth_blowpipe", symbol = "swap_blowdart_pipe", anims = SHOOT, sound = "dontstarve/wilson/blowdart_shoot" },
    -- DST's own items, which already show themselves in the hand
    axe     = { anims = SWING, sound = "dontstarve/wilson/attack_whoosh" },
    pickaxe = { anims = SWING, sound = "dontstarve/wilson/attack_whoosh" },
}

local M = {
    POSES = POSES,
    STATE = "bastion_attack",
}

function M.Attack(player, id, tx, tz)
    local pose = POSES[id]
    if pose == nil then return end
    if player.SoundEmitter then player.SoundEmitter:PlaySound(pose.sound) end

    local sg = player.sg
    if sg == nil or not sg:HasStateTag("idle") then return end
    if sg:HasStateTag("bastion_attack") then return end
    if player.components.locomotor:WantsToMoveForward() then return end
    if player.components.rider and player.components.rider:IsRiding() then return end
    player:ForceFacePoint(tx, 0, tz)
    sg:GoToState(M.STATE, pose.anims)
end

-- Tagged "idle" so that walking, chopping or any other action interrupts it at once
function M.MakeState()
    return State({
        name = M.STATE,
        tags = { "idle", "canrotate", "bastion_attack" },
        onenter = function(inst, anims)
            inst.components.locomotor:StopMoving()
            anims = anims or SWING
            inst.AnimState:PlayAnimation(anims[1])
            for i = 2, #anims do inst.AnimState:PushAnimation(anims[i], false) end
        end,
        events = {
            EventHandler("animqueueover", function(inst)
                if inst.AnimState:AnimDone() then inst.sg:GoToState("idle") end
            end),
        },
    })
end

return M
