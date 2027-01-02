-- scripts/widgets/st_hud.lua
-- The in-run HUD: team level, gold, Fortress health, everything you own, and a hint for the nearest pad.
-- Replaces DST's sanity meter and its crafting menu; hunger and health stay where DST puts them.

local Widget = require("widgets/widget")
local Card = require("widgets/st_card")
local CardText = require("draft_card_text")
local Materials = require("materials")
local POWERUPS = require("defs/powerups")
local Waves = require("waves")
local Damage = require("damage")
local SeeThrough = require("see_through")
local FortView = require("fort_view")
local Market = require("market")
local Lookout = require("lookout")
local GameOver = require("game_over")
local WEAPONS = require("defs/weapons").WEAPONS
local PadReach = require("pad_reach")
local Sites = require("building_sites")
local ENEMIES = require("defs/enemies").ENEMIES
local WAVES_TO_WIN = require("defs/enemies").WAVES.waves_to_win
local SMOKED_KEEPS = require("defs/player").SURVIVAL.smoked_keeps

local BAR_W = 380
local SLOT, STEP = 44, 54
local XP_COLOUR, CITADEL_COLOUR = { 0.35, 0.62, 0.95, 1 }, { 0.85, 0.33, 0.27, 1 }
local BOSS_COLOUR = { 0.55, 0.16, 0.45, 1 }
local GREY_EDGE, GREY_WASH = { 0.31, 0.30, 0.27, 1 }, { 0.32, 0.31, 0.30, 0.69 }
local HORROR = { 0.86, 0.16, 0.13, 1 }
local WARNING_TIME = 9 -- seconds the warning of a boss night stays
local BACK = { 0.05, 0.04, 0.03, 0.8 }
local MATERIAL_COLUMNS = 9
local BACKPACK_ROWS = 6

local function Bar(parent, y, h, colour)
    Card.Box(parent, BAR_W + 4, h + 4, BACK, 0, y)
    local fill = Card.Box(parent, BAR_W, h, colour, 0, y)
    return function(fraction)
        local w = math.max(1, BAR_W * math.max(0, math.min(1, fraction)))
        fill:SetSize(w, h)
        fill:SetPosition((w - BAR_W) / 2, y)
    end
end

-- Lives on controls.top_root, which scales with the HUD size setting
local HUD = Class(Widget, function(self, owner, left_root, right_root, bottom_root, on_forge, middle_root)
    Widget._ctor(self, "SurviveTogetherHUD")
    self.owner = owner

    self.title = Card.Label(self, HEADERFONT, 26, "", Card.CREAM, 0, -20, 860, 30)
    self.set_xp = Bar(self, -42, 8, XP_COLOUR)
    self.set_citadel = Bar(self, -62, 14, CITADEL_COLOUR)
    self.citadel_text = Card.Label(self, CHATFONT, 16, "", Card.CREAM, 0, -62, BAR_W, 18)

    self.boss = self:AddChild(Widget("st_boss"))
    self.set_boss = Bar(self.boss, -86, 18, BOSS_COLOUR)
    self.boss_text = Card.Label(self.boss, HEADERFONT, 20, "", Card.CREAM, 0, -86, BAR_W, 22)
    self.boss:Hide()

    self.horror = (middle_root or self):AddChild(Widget("st_horror")) -- in the middle of the screen
    Card.Box(self.horror, 760, 128, { 0.05, 0.01, 0.02, 0.82 })
    Card.Box(self.horror, 760, 4, HORROR, 0, 64)
    Card.Box(self.horror, 760, 4, HORROR, 0, -64)
    Card.Label(self.horror, HEADERFONT, 64, "HORROR NIGHT", HORROR, 0, 22, 740, 70)
    self.horror_text = Card.Label(self.horror, HEADERFONT, 26, "", Card.CREAM, 0, -34, 740, 40)
    self.horror:Hide()

    self.materials = self:AddChild(Widget("st_materials"))
    self.materials:SetPosition(0, -98)
    self.inst:ListenForEvent("bastion_storage_updated", function() self:ShowMaterials() end, owner)
    self:ShowMaterials()

    self.build = left_root:AddChild(Widget("st_build"))
    self.build:SetPosition(34, 192) -- between DST's notifications and the minimap
    local forge = Card.Button(self.build, 92, 34, Card.GREY, on_forge)
    forge:SetPosition(24, 58)
    Card.Label(forge.button, HEADERFONT, 20, "Forge (C)", Card.CREAM, 0, 0, 92, 30)

    self.hint = Card.Label(bottom_root, HEADERFONT, 24, "", Card.CREAM, 0, 104, 900, 54)

    self.locked = right_root:AddChild(Widget("st_locked"))
    self.locked:SetPosition(-215, 110) -- left of the backpack
    self.backpack = right_root:AddChild(Widget("st_backpack"))
    self.backpack:SetPosition(-46, 100)
    self.inst:ListenForEvent("bastion_backpack_updated", function() self:ShowBackpack() end, owner)
    self.inst:ListenForEvent("hungerdelta", function()
        if Materials.WellFed(owner) ~= self.well_fed then self:ShowBackpack() end -- Wolfgang
    end, owner)
    self:ShowBackpack()
    self.inst:ListenForEvent("bastion_unlocks_updated", function() self:ShowLocked() end, owner)
    self:ShowLocked()

    self.inst:ListenForEvent("bastion_build_updated", function() self:ShowBuild() end, owner)
    self:ShowBuild()
    self:StartUpdating()
end)

function HUD:ShowBuild()
    -- After a change of weapon the icons stay, so that a card that is open stays open
    local build, same = self.owner._bastion_build or {}, self.icons ~= nil
    for i = 1, same and math.max(#build, #self.icons) or 0 do
        local old, new = self.icons[i] and self.icons[i].entry, build[i]
        same = same and old ~= nil and new ~= nil and old.kind == new.kind and old.id == new.id and old.owned == new.owned
    end
    if same then
        for i, slot in ipairs(self.icons) do slot.entry = build[i] end
        return self:ShowActive()
    end

    if self.slots then self.slots:Kill() end
    self.slots = self.build:AddChild(Widget("st_slots"))
    self.details, self.hovered, self.icons = nil, nil, {}
    self.columns = #build > 24 and 4 or 3 -- more rows would reach the minimap
    for i, entry in ipairs(build) do
        local info = CardText.Describe(entry.kind, entry.id, entry.owned, false, true)
        if info then
            local edge = { unpack(info.colour) }
            -- A click on a weapon makes it the one in use
            local slot = Card.Button(self.slots, SLOT, SLOT, edge, entry.kind == "weapon" and function()
                SendModRPCToServer(GetModRPC("SurviveTogether", "HoldWeapon"), entry.id)
            end or nil)
            slot:SetPosition(((i - 1) % self.columns) * STEP, -math.floor((i - 1) / self.columns) * STEP)
            slot.icon = Card.Icon(slot.button, info.icon, SLOT - 4)
            slot.wash = Card.Box(slot.button, SLOT, SLOT, GREY_WASH)
            Card.Label(slot.button, HEADERFONT, 20, tostring(entry.owned), Card.GOLD, 0, -13, SLOT - 6, 20, ANCHOR_RIGHT)
            local light, dim = slot.button.ongainfocusfn, slot.button.onlosefocusfn
            slot.button:SetOnGainFocus(function() light() self.hovered = slot self:ShowDetails(info, slot.why) end)
            slot.button:SetOnLoseFocus(function() dim() self.hovered = nil self:ShowDetails(nil) end)
            slot.entry, slot.info, slot.colour, slot.edge_colour = entry, info, info.colour, edge
            self.icons[#self.icons + 1] = slot
        end
    end
    self:ShowActive()
end

function HUD:GetHeldId()
    for _, entry in ipairs(self.owner._bastion_build or {}) do
        if entry.kind == "weapon" and not entry.inactive then return entry.id end
    end
end

-- In colour while it works, grey while it does nothing, for example because another weapon is in use.
-- DST has no greyscale effect for icons, so a grey wash covers them.
function HUD:ShowActive()
    self.held = self:GetHeldId()
    for _, slot in ipairs(self.icons) do
        slot.why = CardText.WhyInactive(slot.entry, self.held)
        local colour, tint = slot.why and GREY_EDGE or slot.colour, slot.why and 0.8 or 1
        for i = 1, 4 do slot.edge_colour[i] = colour[i] end
        slot.edge:SetTint(unpack(colour))
        slot.icon:SetTint(tint, tint, tint, 1)
        if slot.why then slot.wash:Show() else slot.wash:Hide() end
    end
    if self.hovered then self:ShowDetails(self.hovered.info, self.hovered.why) end -- its card is open
end

-- Everything in the team's storage box: the basic materials always, other finds once the player has some
function HUD:ShowMaterials()
    if self.material_row then self.material_row:Kill() end
    self.material_row = self.materials:AddChild(Widget("st_material_row"))
    local stash, shown, extra = Materials.GetStorage(self.owner), {}, {}
    for _, item in ipairs(Materials.ORDER) do
        if Materials.STASHED[item] then shown[#shown + 1] = item end
    end
    for item, n in pairs(stash) do
        if n > 0 and not Materials.STASHED[item] and GetInventoryItemAtlas(item .. ".tex", true) then extra[#extra + 1] = item end
    end
    table.sort(extra)
    for _, item in ipairs(extra) do shown[#shown + 1] = item end

    local columns = math.min(#shown, MATERIAL_COLUMNS)
    for i, item in ipairs(shown) do
        local x = ((i - 1) % MATERIAL_COLUMNS - (columns - 1) / 2) * 62
        local y = -math.floor((i - 1) / MATERIAL_COLUMNS) * 38
        Card.Box(self.material_row, 58, 34, BACK, x, y)
        Card.Icon(self.material_row, item, 30, x - 13, y)
        Card.Label(self.material_row, HEADERFONT, 18, tostring(stash[item] or 0), Card.CREAM, x + 14, y, 28, 22)
    end
end

-- What this player carries, one row for each kind, down the right side of the screen
function HUD:ShowBackpack()
    if self.backpack_rows then self.backpack_rows:Kill() end
    self.backpack_rows = self.backpack:AddChild(Widget("st_backpack_rows"))
    local counts, kinds, total = Materials.GetBackpack(self.owner), {}, 0
    for item, n in pairs(counts) do
        if n > 0 then
            kinds[#kinds + 1] = item
            total = total + n
        end
    end
    table.sort(kinds, function(a, b) return counts[a] == counts[b] and a < b or counts[a] > counts[b] end)

    local size, slower, stronger = Materials.BackpackSize(self.owner), Materials.Slowdown(counts, self.owner)
    local more = stronger > 0 and 16 or 0 -- room for Wolfgang's extra line
    self.backpack_full = total >= size
    self.well_fed = Materials.WellFed(self.owner)
    Card.Box(self.backpack_rows, 84, 58 + more, BACK, 0, -9 - more / 2)
    Card.Label(self.backpack_rows, CHATFONT, 16, "Backpack", Card.CREAM, 0, 10, 84, 18)
    Card.Label(self.backpack_rows, HEADERFONT, 20, string.format("%d / %d", total, size), self.backpack_full and Card.RED or Card.GOLD, 0, -8, 84, 20)
    slower, stronger = math.floor(slower * 100 + 0.5), math.floor(stronger * 100 + 0.5)
    if stronger > 0 then self.backpack_stronger = Card.Label(self.backpack_rows, CHATFONT, 16, string.format(self.well_fed < 1 and "+%d%% (hungry)" or "+%d%% damage", stronger), self.well_fed < 1 and Card.RED or Card.GOLD, 0, -42, 90, 18) end
    self.backpack_slower = Card.Label(self.backpack_rows, CHATFONT, 16, slower > 0 and string.format("%d%% slower", slower) or "", Card.RED, 0, -26, 84, 18)
    for i = 1, math.min(#kinds, BACKPACK_ROWS) do
        local y = -20 - more - i * 40
        Card.Box(self.backpack_rows, 84, 36, BACK, 0, y)
        if GetInventoryItemAtlas(kinds[i] .. ".tex", true) then Card.Icon(self.backpack_rows, kinds[i], 32, -20, y) end
        Card.Label(self.backpack_rows, HEADERFONT, 22, tostring(counts[kinds[i]]), Card.CREAM, 20, y, 40, 24)
    end
    if #kinds > BACKPACK_ROWS then
        Card.Label(self.backpack_rows, CHATFONT, 16, string.format("and %d more", #kinds - BACKPACK_ROWS), Card.CREAM, 0, -46 - more - BACKPACK_ROWS * 40, 90, 18)
    end
end

-- Powerups still to be unlocked by gathering, with progress
function HUD:ShowLocked()
    if self.locked_rows then self.locked_rows:Kill() end
    self.locked_rows = self.locked:AddChild(Widget("st_locked_rows"))
    local have, y = self.owner._bastion_gathered or {}, 0
    for _, id in ipairs(CardText.LOCKED_ORDER) do
        local def = POWERUPS[id]
        if CardText.IsLocked(id, have) then
            if y == 0 then
                Card.Label(self.locked_rows, HEADERFONT, 20, "Gather to unlock", Card.CREAM, 0, 32, 230, 24, ANCHOR_RIGHT)
            end
            Card.Box(self.locked_rows, 236, 44, BACK, 0, y)
            Card.Icon(self.locked_rows, def.icon, 36, 96, y)
            Card.Label(self.locked_rows, CHATFONT, 16, def.name, Card.GOLD, -20, y + 10, 184, 18, ANCHOR_RIGHT)
            Card.Label(self.locked_rows, CHATFONT, 16, Materials.Progress(def.unlock, have), Card.CREAM, -20, y - 9, 184, 18, ANCHOR_RIGHT)
            y = y - 50
        end
    end
end

function HUD:ShowDetails(info, why)
    if self.details then
        self.details:Kill()
        self.details = nil
    end
    if info then
        self.details = Card.Card(self.slots, info)
        if why then
            self.details.status:SetString(why)
            self.details.status:SetColour(unpack(Card.RED))
        end
        self.details:SetPosition(self.columns * STEP + Card.W / 2 + 6, -40)
        self.details:SetClickable(false)
    end
end

-- The evening before a boss comes: once, in the middle of the screen
function HUD:WarnOfBoss(wave, dt)
    local boss = Waves.Boss(wave)
    if boss and TheWorld.state.isdusk and self.warned ~= wave then
        self.warned, self.horror_left = wave, WARNING_TIME
        self.horror_text:SetString(string.format("The %s comes at nightfall. There is no dawn until it falls.", ENEMIES[boss].name))
        self.horror:Show()
        TheFrontEnd:GetSound():PlaySound("dontstarve/charlie/warn")
    elseif self.horror_left then
        self.horror_left = self.horror_left - dt
        if self.horror_left > 0 then return end
        self.horror_left = nil
        self.horror:Hide()
    end
end

-- On top of the Keep
function HUD:LookoutHint()
    for _, entry in ipairs(self.owner._bastion_build or {}) do
        if entry.kind == "weapon" and not entry.inactive and WEAPONS[entry.id].school == "Sword" then
            return "Your weapon does not reach the ground from here. Bows, guns and staffs do. Walk to climb down."
        end
    end
    return "Every monster now goes for the treasure box! Walk to climb down."
end

function HUD:OnUpdate(dt)
    FortView.Update(dt)
    Lookout.Draw()
    if self.owner:IsValid() then SeeThrough.Update(self.owner, dt) end
    self.wait = (self.wait or 0) - dt
    if self.wait > 0 then return end
    self.wait = 0.2

    local state = TheWorld and TheWorld.net and TheWorld.net.components.bastion_state
    if state == nil or not self.owner:IsValid() then return end

    local stage = state:GetStage()
    if stage >= GameOver.OVER and not self.over then
        self.over = true
        local won = stage == GameOver.WON
        require("widgets/st_game_over").Open(won and state:GetWave() or state:GetWave() - 1, state:GetLevel(), won)
    end

    local progress = Waves.Progress(state:GetWave())
    self.title:SetString(string.format("Level %d     Gold %d     Wave %d of %d     Monsters: strength x%.2f, numbers x%.2f",
        state:GetLevel(), state:GetGold(), state:GetWave(), WAVES_TO_WIN, Waves.Strength(progress), Waves.Numbers(progress)))
    self.set_xp(state:GetXP() / math.max(1, state:GetXPNext()))
    local hp, max_hp = state:GetCitadelHP()
    self.set_citadel(hp / math.max(1, max_hp))
    self.citadel_text:SetString(hp > 0 and string.format(stage == GameOver.LAST_STAND and "Last stand: Fortress %d / %d" or "Fortress %d / %d", hp, max_hp) or "Fallen: less damage, slower, hungrier until dawn")

    local boss, share = state:GetBoss()
    if boss > 0 then
        self.set_boss(share)
        self.boss_text:SetString(ENEMIES[Waves.BOSSES[boss]].name .. (TheWorld.state.isnight and ": no dawn until it falls" or ""))
        self.boss:Show()
    else
        self.boss:Hide()
    end
    self:WarnOfBoss(state:GetWave(), 0.2)
    self.materials:SetPosition(0, boss > 0 and -126 or -98)

    self.hint:SetString(self:GetHint(state:GetGold(), stage, state:GetWave()))
end

function HUD:GetHint(gold, stage, wave)
    local owner = self.owner
    if owner._bastion_respawn then
        return string.format("You return at the Fortress in %d seconds.", owner._bastion_respawn)
    elseif owner._bastion_draft_open then
        return ""
    end
    local hexed = owner.components.bastion_hexed
    if hexed and hexed:IsWebbed() then return "Webbed! You move and attack slower. Fire burns it off: a torch, a campfire or Willow." end
    if hexed and hexed:IsPoisoned() then return "Poisoned! Stay out of the puddles until it wears off." end
    if hexed and hexed:IsHunted() then return "All hounds are after you! Get behind a wall or lead them past the towers." end
    if Lookout.IsUp(owner) then return self:LookoutHint() end
    if owner:HasTag("rooted") then return "Tendrils hold you! Your attacks cut them, and fire hurts them most." end
    local pad, distance = PadReach.Find(owner)
    local site = Sites.Find(owner, pad and distance)
    if site then return Sites.Hint(site, owner, gold) end
    if Market.Find(owner) then return "[B] Sales stall: buy materials and food for gold" .. (pad and "      " .. pad:GetHint(owner, gold) or "") end
    local x, _, z = owner.Transform:GetWorldPosition()
    if #TheSim:FindEntities(x, 0, z, 3, { "st_hearth" }) > 0 then return string.format("Cosy Hearth: smoke raw food here. It keeps %d times as long as cooked food.", SMOKED_KEEPS) end
    if pad then return pad:GetHint(owner, gold) end
    return self.backpack_full and "Backpack full. Empty it at the storage box in the fort." 
        or Damage.Rain() < 1 and string.format("Rain: all fire does x%.2g damage.", Damage.Rain())
        or stage == GameOver.LAST_STAND and "If the Keep falls once more, the game is over."
        or Waves.Boss(wave) and not TheWorld.state.isnight and string.format("Tonight is a Horror Night: the %s comes.", ENEMIES[Waves.Boss(wave)].name) or ""
end

return HUD
