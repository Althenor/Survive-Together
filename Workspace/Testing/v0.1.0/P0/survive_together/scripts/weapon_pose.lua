-- scripts/weapon_pose.lua
-- Server side: shows the auto-attacking weapon in the character's hands and plays the matching attack animation.
-- DST cannot play an attack over the run animation, so the pose only happens while standing still;
-- attack_fx.lua covers the moving case with a sweeping sword and flying shots.

local SWING = { "atk_pre", "atk" }
local SHOOT = { "dart" }

local POSES = {
    iron_broadsword    = { build = "swap_nightmaresword", symbol = "swap_nightmaresword", anims = SWING, melee = true, sound = "dontstarve/wilson/attack_weapon" },
    ember_staff        = { build = "swap_staffs", symbol = "swap_redstaff", anims = SWING, sound = "dontstarve/wilson/attack_firestaff" },
    hunters_longbow    = { build = "swap_blowdart_pipe", symbol = "swap_blowdart_pipe", anims = SHOOT, sound = "dontstarve/wilson/blowdart_shoot" },
    flintlock_repeater = { build = "swap_houndstooth_blowpipe", symbol = "swap_blowdart_pipe", anims = SHOOT, sound = "dontstarve/wilson/blowdart_shoot" },
}

local M = {
    POSES = POSES,
    ANIM_FILES = { "swap_nightmaresword", "swap_staffs", "swap_blowdart_pipe", "swap_houndstooth_blowpipe" },
    STATE = "bastion_attack",
}

local function HandsTool(player)
    return player.components.inventory and player.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
end

-- A tool the player equipped (an axe, for example) stays visible instead
function M.Hold(player, id)
    local pose = POSES[id]
    if pose == nil or HandsTool(player) then return end
    player.AnimState:OverrideSymbol("swap_object", pose.build, pose.symbol)
    player.AnimState:Show("ARM_carry")
    player.AnimState:Hide("ARM_normal")
end

function M.Attack(player, id, tx, tz)
    local pose = POSES[id]
    if pose == nil then return end
    M.Hold(player, id)
    if player.SoundEmitter then player.SoundEmitter:PlaySound(pose.sound) end

    local sg = player.sg
    if sg == nil or not sg:HasStateTag("idle") then return end
    -- One attack at a time, except that a sword swing may cut off a shot: it means enemies are close
    if sg:HasStateTag("bastion_attack") and (not pose.melee or sg.statemem.melee) then return end
    if player.components.locomotor:WantsToMoveForward() then return end
    if player.components.rider and player.components.rider:IsRiding() then return end
    player:ForceFacePoint(tx, 0, tz)
    sg:GoToState(M.STATE, { anims = HandsTool(player) and SWING or pose.anims, melee = pose.melee })
end

-- Tagged "idle" so that walking, chopping or any other action interrupts it at once
function M.MakeState()
    return State({
        name = M.STATE,
        tags = { "idle", "canrotate", "bastion_attack" },
        onenter = function(inst, data)
            inst.components.locomotor:StopMoving()
            local anims = data and data.anims or SWING
            inst.sg.statemem.melee = data and data.melee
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
