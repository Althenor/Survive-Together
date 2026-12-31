-- scripts/components/bastion_paladin.lua
-- Wurt: a knight's helmet from the start, and kills that heal the paladin and the teammates nearby.
-- Enemy bites skip DST's armour, so the helmet's protection is added to proc_engine while it is worn.

local DEF = require("defs/characters").wurt

local BastionPaladin = Class(function(self, inst)
    self.inst = inst
    self.kills = 0
    self.worn = false
    inst:ListenForEvent("bastion_kill", function() self:OnKill() end)
    inst:ListenForEvent("equip", function(_, data) self:OnHelmet(data, true) end)
    inst:ListenForEvent("unequip", function(_, data) self:OnHelmet(data, false) end)
    inst:DoTaskInTime(0, function() self:GiveHelmet() end)
end)

function BastionPaladin:GiveHelmet()
    local inventory = self.inst.components.inventory
    local function IsHelmet(item) return item.prefab == DEF.helmet end
    local head = inventory:GetEquippedItem(EQUIPSLOTS.HEAD)
    if (head and IsHelmet(head)) or inventory:FindItem(IsHelmet) then return end
    local helmet = SpawnPrefab(DEF.helmet)
    helmet.persists = false -- handed out again when the player joins, like the weapons
    helmet.components.inventoryitem.keepondeath = true
    if helmet.components.armor then
        -- Against DST's own creatures: the same protection, and it never breaks
        helmet.components.armor:InitIndestructible(1 - 100 / (100 + DEF.helmet_armor))
    end
    inventory:Equip(helmet)
end

function BastionPaladin:OnHelmet(data, worn)
    if data == nil or data.item == nil or data.item.prefab ~= DEF.helmet or worn == self.worn then return end
    self.worn = worn
    local procs = self.inst.components.proc_engine
    procs.armor = procs.armor + (worn and DEF.helmet_armor or -DEF.helmet_armor)
end

function BastionPaladin:OnKill()
    self.kills = self.kills + 1
    if self.kills < DEF.kills_per_heal then return end
    self.kills = 0
    self:Heal(self.inst)
    local x, _, z = self.inst.Transform:GetWorldPosition()
    for _, p in ipairs(AllPlayers) do
        if p ~= self.inst and p:IsValid() then
            local px, _, pz = p.Transform:GetWorldPosition()
            if (px - x) ^ 2 + (pz - z) ^ 2 < DEF.oath_radius ^ 2 then self:Heal(p) end
        end
    end
end

function BastionPaladin:Heal(player)
    if player.components.health:IsDead() then return end
    player.components.health:DoDelta(DEF.oath_heal, false, "paladins_oath")
    if player.components.combat then
        local fx = SpawnPrefab("wortox_soul_heal_fx")
        fx.entity:AddFollower():FollowSymbol(player.GUID, player.components.combat.hiteffectsymbol, 0, -50, 0)
        fx:Setup(player)
    end
end

return BastionPaladin
