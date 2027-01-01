-- scripts/prefabs/horde_enemies.lua
-- Lightweight Brain-free horde enemies with NOCLICK so clicking never hijacks movement.
-- One prefab for each entry of defs/enemies.lua, called horde_<id>. Their looks are here, their numbers there.

local ENEMIES = require("defs/enemies").ENEMIES
local Loot = require("loot")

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
    RemovePhysicsColliders(inst) -- the body must not block the living
    if inst.components.horde_unit then
        inst.components.horde_unit:PlayDeath()
    end
    inst:DoTaskInTime(0.90, inst.Remove) -- length of the death animation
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
        if look.burrows then inst.Physics:SetCollisionMask(COLLISION.WORLD) end -- digs under everything except water
        inst.Transform:SetFourFaced()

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
