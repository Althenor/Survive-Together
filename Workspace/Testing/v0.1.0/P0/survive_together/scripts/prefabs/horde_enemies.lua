-- scripts/prefabs/horde_enemies.lua
-- Lightweight Brain-free horde enemies with NOCLICK so clicking never hijacks movement.
-- One prefab for each entry of defs/enemies.lua, called horde_<id>. Their looks are here, their numbers there.

local ENEMIES = require("defs/enemies").ENEMIES
local Loot = require("loot")
local Embers = require("embers")

local SPIDER = { idle = "idle", walk = "walk_loop", bite = { "atk" }, bite_length = 1.43 }
local LOOKS = {
    swarmer          = { bank = "spider", build = "spider_build", files = { "ds_spider_basic", "spider_build" }, shadow = { 1.3, 0.6 }, anims = SPIDER },
    spider_warrior   = { bank = "spider", build = "spider_warrior_build", files = { "ds_spider_basic", "spider_warrior_build" }, shadow = { 1.5, 0.7 }, scale = 1.15, anims = SPIDER },
    hound            = { bank = "hound", build = "hound_ocean", files = { "hound_basic", "hound_ocean" }, shadow = { 2.5, 1.5 },
                         anims = { idle = "idle", walk = "run_loop", bite = { "atk_pre", "atk" }, bite_length = 0.77 } },
    clockwork_knight = { bank = "knight", build = "knight_build", files = { "knight", "knight_build" }, shadow = { 1.5, 0.75 },
                         anims = { idle = "idle_loop", walk = "walk_loop", bite = { "atk" }, bite_length = 1.0 } },
    crawling_horror  = { bank = "shadowcreature1", build = "shadow_insanity1_basic", files = { "shadow_insanity1_basic" }, tint = { 1, 1, 1, 0.6 },
                         anims = { idle = "idle_loop", walk = "walk_loop", bite = { "atk_pre", "atk" }, bite_length = 0.87, death = "disappear" } },
    spider_spitter   = { bank = "spider_spitter", build = "DS_spider2_caves", files = { "ds_spider2_caves" }, shadow = { 1.5, 0.5 },
                         anims = { idle = "idle", walk = "walk_loop", bite = { "spit" }, bite_length = 1.1 } },
    spider_hider     = { bank = "spider_hider", build = "DS_spider_caves", files = { "ds_spider_caves" }, shadow = { 1.5, 0.5 }, anims = SPIDER },
    firehound        = { bank = "hound", build = "hound_red_ocean", files = { "hound_basic", "hound_red_ocean" }, shadow = { 2.5, 1.5 },
                         anims = { idle = "idle", walk = "run_loop", bite = { "atk_pre", "atk" }, bite_length = 0.77 } },
    spiderqueen      = { bank = "spider_queen", build = "spider_queen_build", files = { "spider_queen_build", "spider_queen", "spider_queen_2" }, shadow = { 7, 3 }, sound = "spider",
                         anims = { idle = "idle", walk = "walk_loop", bite = { "atk" }, bite_length = 1.33 }, dies_in = 1.13,
                         sounds = { warn = "dontstarve/creatures/spiderqueen/scream", spit = "dontstarve/creatures/spiderqueen/attack", brood = "dontstarve/creatures/spiderqueen/givebirth_voice",
                                    bite = "dontstarve/creatures/spiderqueen/swipe", death = "dontstarve/creatures/spiderqueen/die" } },
    warg             = { bank = "warg", build = "warg_build", files = { "warg_actions", "warg_build" }, six_faced = true, shadow = { 2.5, 1.5 }, sound = "vargr",
                         anims = { idle = "idle_loop", walk = "run_loop", bite = { "atk" }, bite_length = 1.13 }, dies_in = 1.13,
                         sounds = { howl = "dontstarve_DLC001/creatures/vargr/howl", bite = "dontstarve_DLC001/creatures/vargr/attack", death = "dontstarve_DLC001/creatures/vargr/death" } },
    rook             = { bank = "rook", build = "rook_build", files = { "rook", "rook_build" }, shadow = { 2, 0.85 }, scale = 0.65, sound = "chess",
                         anims = { idle = "idle", walk = "walk_loop", bite = { "gore" }, bite_length = 0.6 }, dies_in = 0.6,
                         sounds = { paw = "dontstarve/creatures/rook/pawground", run = "dontstarve/creatures/rook/steam", crash = "dontstarve/creatures/rook/explo",
                                    bite = "dontstarve/creatures/rook/steam", death = "dontstarve/creatures/rook/liedown" } },
    -- Driven by bastion_burrower
    butcher_mole     = { bank = "mole", build = "mole_build", files = { "mole_basic", "mole_build" }, sound = "mole", scale = 1.9, tint = { 1, 0.62, 0.62, 1 }, burrows = true,
                         anims = { idle = "idle_under", walk = "walk_loop", bite = { "action" }, bite_length = 0.9 } },
}

local function OnDeath(inst)
    if TheWorld and TheWorld.components.spatial_grid then
        TheWorld.components.spatial_grid:Unregister(inst)
    end
    local x, _, z = inst.Transform:GetWorldPosition()
    local xp_val = inst.components.horde_unit.xp_value
    if TheWorld and TheWorld.components.xp_manager then
        TheWorld.components.xp_manager:SpawnGem(x, z, xp_val)
    end
    -- Small chance to award Gold directly to shared Bastion Treasury
    local gold_chance = inst.components.horde_unit.gold_chance
    if TheWorld and TheWorld.AddBastionGold and math.random() < gold_chance then
        TheWorld:AddBastionGold(1)
    end
    Loot.OnDeath(inst)
    local unit = inst.components.horde_unit
    if unit.stats.embers_seconds then Embers.Leave(unit.id, unit.stats, x, z) end
    RemovePhysicsColliders(inst) -- the body must not block the living
    unit:PlayDeath()
    inst:DoTaskInTime(unit.dies_in, inst.Remove)
end

local function MakeEnemy(id)
    local look, stats, assets = LOOKS[id], ENEMIES[id], {}
    for _, file in ipairs(look.files) do assets[#assets + 1] = Asset("ANIM", "anim/" .. file .. ".zip") end
    if look.sound then assets[#assets + 1] = Asset("SOUND", "sound/" .. look.sound .. ".fsb") end

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        if look.shadow then inst.entity:AddDynamicShadow() end
        if look.sound then inst.entity:AddSoundEmitter() end
        inst.entity:AddNetwork()

        MakeCharacterPhysics(inst, 10, 0.4)
        inst.Physics:ClearCollidesWith(COLLISION.SMALLOBSTACLES) -- fortress bodies are for the players; horde_unit stops enemies itself
        if look.shadow then inst.DynamicShadow:SetSize(unpack(look.shadow)) end
        if look.burrows or stats.wave_boss or stats.charge_speed then inst.Physics:SetCollisionMask(COLLISION.WORLD) end -- digs under everything except water, walks over it, or runs it over
        if look.six_faced then inst.Transform:SetSixFaced() else inst.Transform:SetFourFaced() end -- as its art is drawn: otherwise it is missing from some sides

        inst.AnimState:SetBank(look.bank)
        inst.AnimState:SetBuild(look.build)
        inst.AnimState:PlayAnimation(look.anims.idle, true)
        if look.tint then inst.AnimState:SetMultColour(unpack(look.tint)) end
        if look.scale then inst.Transform:SetScale(look.scale, look.scale, look.scale) end

        inst:AddTag("horde_enemy")
        inst:AddTag("monster")
        inst:AddTag("NOCLICK") -- Never intercept click-to-move!

        inst:AddComponent("bastion_burning") -- clients draw the flames

        inst.entity:SetPristine()
        if not TheWorld.ismastersim then
            return inst
        end

        inst:AddComponent("health")
        inst.components.health:SetMaxHealth(stats.health)

        inst:AddComponent("horde_unit")
        inst.components.horde_unit:Setup(stats, look.anims, id)
        inst.components.horde_unit.sounds = look.sounds
        inst.components.horde_unit.dies_in = look.dies_in or 0.9 -- length of the death animation
        if stats.shell_seconds then inst:ListenForEvent("healthdelta", function(_, data) if data.newpercent < data.oldpercent then inst.components.horde_unit:Hide() end end) end
        if stats.wave_boss then inst:AddComponent("bastion_boss") end
        if stats.charge_speed then inst:AddComponent("bastion_charger") end
        inst:ListenForEvent("death", OnDeath)

        if look.burrows then
            inst:AddComponent("bastion_burrower") -- registers itself while it is above ground
        elseif TheWorld.components.spatial_grid then
            TheWorld.components.spatial_grid:Register(inst)
        end

        inst.persists = false
        return inst
    end
    return Prefab("horde_" .. id, fn, assets)
end

local prefabs = {}
for id in pairs(ENEMIES) do prefabs[#prefabs + 1] = MakeEnemy(id) end
return unpack(prefabs)
