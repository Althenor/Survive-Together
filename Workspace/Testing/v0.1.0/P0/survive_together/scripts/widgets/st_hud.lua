-- scripts/widgets/st_hud.lua
-- The in-run HUD: team level, gold, Citadel health, everything you own, and a hint for the nearest pad.
-- Replaces DST's hunger and sanity meters and its crafting menu.

local Widget = require("widgets/widget")
local Card = require("widgets/st_card")
local CardText = require("draft_card_text")
local Materials = require("materials")
local POWERUPS = require("defs/powerups")

local BAR_W = 380
local SLOT, STEP = 44, 54
local XP_COLOUR, CITADEL_COLOUR = { 0.35, 0.62, 0.95, 1 }, { 0.85, 0.33, 0.27, 1 }
local BACK = { 0.05, 0.04, 0.03, 0.8 }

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
local HUD = Class(Widget, function(self, owner, left_root, right_root, bottom_root, on_forge)
    Widget._ctor(self, "SurviveTogetherHUD")
    self.owner = owner

    self.title = Card.Label(self, HEADERFONT, 26, "", Card.CREAM, 0, -20, 560, 30)
    self.set_xp = Bar(self, -42, 8, XP_COLOUR)
    self.set_citadel = Bar(self, -62, 14, CITADEL_COLOUR)
    self.citadel_text = Card.Label(self, CHATFONT, 16, "", Card.CREAM, 0, -62, BAR_W, 18)

    self.build = left_root:AddChild(Widget("st_build"))
    self.build:SetPosition(34, 170)
    local forge = Card.Button(self.build, 92, 34, Card.GREY, on_forge)
    forge:SetPosition(24, 58)
    Card.Label(forge.button, HEADERFONT, 20, "Forge (C)", Card.CREAM, 0, 0, 92, 30)

    self.hint = Card.Label(bottom_root, HEADERFONT, 24, "", Card.CREAM, 0, 92, 900, 30)

    self.locked = right_root:AddChild(Widget("st_locked"))
    self.locked:SetPosition(-130, 110)
    self.inst:ListenForEvent("bastion_unlocks_updated", function() self:ShowLocked() end, owner)
    self:ShowLocked()

    self.inst:ListenForEvent("bastion_build_updated", function() self:ShowBuild() end, owner)
    self:ShowBuild()
    self:StartUpdating()
end)

function HUD:ShowBuild()
    if self.slots then self.slots:Kill() end
    self.slots = self.build:AddChild(Widget("st_slots"))
    self.details = nil
    for i, entry in ipairs(self.owner._bastion_build or {}) do
        local info = CardText.Describe(entry.kind, entry.id, entry.owned, false, true)
        if info then
            local slot = Card.Button(self.slots, SLOT, SLOT, info.colour)
            slot:SetPosition(((i - 1) % 2) * STEP, -math.floor((i - 1) / 2) * STEP)
            Card.Icon(slot.button, info.icon, SLOT - 4)
            Card.Label(slot.button, HEADERFONT, 20, tostring(entry.owned), Card.GOLD, 0, -13, SLOT - 6, 20, ANCHOR_RIGHT)
            local light, dim = slot.button.ongainfocusfn, slot.button.onlosefocusfn
            slot.button:SetOnGainFocus(function() light() self:ShowDetails(info) end)
            slot.button:SetOnLoseFocus(function() dim() self:ShowDetails(nil) end)
        end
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

function HUD:ShowDetails(info)
    if self.details then
        self.details:Kill()
        self.details = nil
    end
    if info then
        self.details = Card.Card(self.slots, info)
        self.details:SetPosition(2 * STEP + Card.W / 2 + 6, -40)
        self.details:SetClickable(false)
    end
end

function HUD:NearestPad()
    local x, _, z = self.owner.Transform:GetWorldPosition()
    for _, ent in ipairs(TheSim:FindEntities(x, 0, z, 3, { "bastion_pad" })) do -- nearest first
        if ent.components.bastion_pad then return ent.components.bastion_pad end
    end
end

function HUD:OnUpdate(dt)
    self.wait = (self.wait or 0) - dt
    if self.wait > 0 then return end
    self.wait = 0.2

    local state = TheWorld and TheWorld.net and TheWorld.net.components.bastion_state
    if state == nil or not self.owner:IsValid() then return end

    self.title:SetString(string.format("Level %d      Gold %d      Wave %d", state:GetLevel(), state:GetGold(), state:GetWave()))
    self.set_xp(state:GetXP() / math.max(1, state:GetXPNext()))
    local hp, max_hp = state:GetCitadelHP()
    self.set_citadel(hp / math.max(1, max_hp))
    self.citadel_text:SetString(string.format("Citadel %d / %d", hp, max_hp))

    local pad = not self.owner._bastion_draft_open and self:NearestPad() or nil
    self.hint:SetString(pad and pad:GetHint(self.owner.replica.inventory, state:GetGold()) or "")
end

return HUD
