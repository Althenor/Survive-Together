-- scripts/weapon_pose.lua
-- How each weapon looks in the character's hands and, on the server, its attack animation.
-- DST cannot play an attack over the run animation, so the pose only happens while standing still;
-- attack_fx.lua covers the moving case with a sweeping sword and flying shots.

local SWING = { "atk_pre", "atk" }
local SHOOT = { "dart" }
local BOW = { "slingshot", from = 2, loose = 3, rest = 11 } -- starts with the string pulled; frame 11 is after the recoil

local POSES = {
    iron_broadsword    = { build = "st_knight_sword", symbol = "st_knight_sword", anims = SWING, sound = "dontstarve/wilson/attack_weapon" }, -- our own drawing: art/README.md
    halberd            = { build = "st_halberd", symbol = "st_halberd", anims = SWING, sound = "dontstarve/wilson/attack_weapon" }, -- our own drawing: art/README.md
    battle_spear       = { build = "swap_spear_wathgrithr", symbol = "swap_spear_wathgrithr", anims = SWING, sound = "dontstarve/wilson/attack_weapon" },
    ham_bat            = { build = "swap_ham_bat", symbol = "swap_ham_bat", anims = SWING, sound = "dontstarve/wilson/attack_weapon" },
    morning_star       = { build = "st_morning_star", symbol = "st_morning_star", anims = SWING, sound = "dontstarve/wilson/attack_weapon" }, -- our own drawing
    sledgehammer       = { build = "st_sledgehammer", symbol = "st_sledgehammer", anims = SWING, sound = "dontstarve/wilson/attack_weapon" }, -- our own drawing
    factory_arbalest   = { build = "st_factory_arbalest", symbol = "st_factory_arbalest", anims = SHOOT, sound = "dontstarve/characters/walter/slingshot/shoot" }, -- our own drawing
    crossbow           = { build = "st_crossbow", symbol = "st_crossbow", anims = SHOOT, sound = "dontstarve/characters/walter/slingshot/shoot" }, -- our own drawing
    black_powder_revolver = { build = "st_black_powder_revolver", symbol = "st_black_powder_revolver", anims = SHOOT, sound = "dontstarve/common/blackpowder_explo", volume = 0.4 }, -- our own drawing
    hook_gun         = { build = "st_hook_gun", symbol = "st_hook_gun", anims = SHOOT, sound = "monkeyisland/cannon/shoot" }, -- our own drawing
    fire_brigade_whistle = { build = "st_fire_brigade_whistle", symbol = "st_fire_brigade_whistle", anims = SWING, sound = "dontstarve/wilson/attack_firestaff" }, -- our own drawing
    werewolf           = { bare = true, hands = "st_werewolf_claws", anims = { "punch" }, sound = "dontstarve/creatures/werepig/attack" }, -- our own drawing on both hands
    ember_staff        = { build = "swap_staffs", symbol = "swap_redstaff", anims = SWING, sound = "dontstarve/wilson/attack_firestaff" },
    hunters_longbow    = { build = "st_bow", symbol = "st_bow", anims = BOW, sound = "dontstarve/characters/walter/slingshot/shoot" }, -- our own drawing,
    flintlock_repeater = { build = "st_black_powder_gun", symbol = "st_black_powder_gun", anims = SHOOT, sound = "dontstarve/common/blackpowder_explo", volume = 0.55 }, -- our own drawing,
}
-- DST's own drawings of the tools, shown only while they work
local TOOL_ART = { axe = "swap_axe", pickaxe = "swap_pickaxe" }
local WORKING = { "prechop", "chopping", "premine", "mining" }

local M = {
    POSES = POSES,
    STATE = "bastion_attack",
    ANIM_FILES = {},
}
for _, pose in pairs(POSES) do if pose.build then M.ANIM_FILES[#M.ANIM_FILES + 1] = pose.build end if pose.hands then M.ANIM_FILES[#M.ANIM_FILES + 1] = pose.hands end end

-- Both hands are one drawing to DST. Putting a skin on takes the claws off, so every swipe puts them on again.
function M.Claws(player, pose) if pose.hands then player.AnimState:OverrideSymbol("hand", pose.hands, "hand") end end

-- A character has one visible hand. It shows the held weapon, except while the tool in the free hand chops or mines.
function M.Show(player, id)
    local pose, inventory = POSES[id], player.components.inventory
    if pose == nil or (inventory and inventory:IsHeavyLifting()) then return end
    if pose.bare then
        player.AnimState:ClearOverrideSymbol("swap_object")
        player.AnimState:Hide("ARM_carry")
        player.AnimState:Show("ARM_normal")
        M.Claws(player, pose)
        return
    end
    local build, symbol = pose.build, pose.symbol
    local item = inventory and inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
    if item and TOOL_ART[item.prefab] and player.sg then
        for _, tag in ipairs(WORKING) do
            if player.sg:HasStateTag(tag) then build, symbol = TOOL_ART[item.prefab], TOOL_ART[item.prefab] end
        end
    end
    player.AnimState:OverrideSymbol("swap_object", build, symbol)
    player.AnimState:Show("ARM_carry")
    player.AnimState:Hide("ARM_normal")
end

function M.Attack(player, id, tx, tz)
    local pose = POSES[id]
    if pose == nil then return end
    M.Claws(player, pose)
    if player.SoundEmitter then player.SoundEmitter:PlaySound(pose.sound, nil, pose.volume) end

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
            if anims == SHOOT then inst.AnimState:HideSymbol("cheeks") end -- DST puffs them up to blow a dart
            if anims.from then
                inst.AnimState:SetFrame(anims.from)
                inst.sg.statemem.rest = anims.rest
                inst.sg:SetTimeout(anims.loose * FRAMES)
            end
        end,
        ontimeout = function(inst) inst.AnimState:SetFrame(inst.sg.statemem.rest) end, -- the arrow is gone: string back
        onexit = function(inst) inst.AnimState:ShowSymbol("cheeks") end,
        events = {
            EventHandler("animqueueover", function(inst)
                if inst.AnimState:AnimDone() then inst.sg:GoToState("idle") end
            end),
        },
    })
end

return M
