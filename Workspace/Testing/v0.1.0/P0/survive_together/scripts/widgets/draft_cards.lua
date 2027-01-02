-- scripts/widgets/draft_cards.lua
-- Level-up draft: three cards above the inventory bar. Pick with 1/2/3 or a click.
-- A right-click turns a card down for good instead: on_pick(index, true).
-- Opens and closes on the owner's "bastion_draft_updated" event; the server decides when time is up.

local Widget = require("widgets/widget")
local Image = require("widgets/image")
local Card = require("widgets/st_card")
local SkillPlan = require("skill_plan")
local CardText = require("draft_card_text")
local Draft = require("draft")

local BAR_W, BAR_H = 3 * Card.W + 2 * Card.GAP, 6
local CENTRE_Y = 190

local DraftCards = Class(Widget, function(self, owner, on_pick)
    Widget._ctor(self, "DraftCards")
    self.on_pick = on_pick
    self.plan = SkillPlan.Get(owner.prefab or "unknown")
    self.time_left, self.time_total = 0, 1
    self:SetPosition(0, CENTRE_Y)
    self:Hide()
    self.inst:ListenForEvent("bastion_draft_updated", function(_, data)
        if data.is_open then
            self:Open(data.choices, data.timeout, data.title)
        else
            self:Close()
        end
    end, owner)
end)

function DraftCards:Open(choices, timeout, title)
    self:Close()
    self.title = title or "LEVEL UP!"
    self.root = self:AddChild(Widget("draft_root"))
    self.starred = 0
    for i, c in ipairs(choices) do
        local info = CardText.Describe(c.kind, c.id, c.owned, c.slots_full)
        if info then
            local card = Card.Card(self.root, info, tostring(i), function() self.on_pick(i) end)
            card:SetPosition((i - (#choices + 1) / 2) * (Card.W + Card.GAP), 0)
            if Draft.CanReject(c) then
                local button, OnControl = card.button, card.button.OnControl
                button.OnControl = function(b, control, down)
                    if control ~= CONTROL_SECONDARY then return OnControl(b, control, down) end
                    -- A moment later, or the same click would also act on the world behind the closed card
                    if down then b.inst:DoTaskInTime(0, function() self.on_pick(i, true) end) end
                    return true
                end
            end
            if self.plan[c.id] then
                card.star = card.button:AddChild(Image("images/global_redux.xml", "star_checked.tex"))
                card.star:SetSize(44, 44)
                card.star:SetPosition(Card.W / 2 - 14, Card.H / 2 - 14)
                card.star:SetClickable(false)
                self.starred = self.starred + 1
            end
        end
    end
    self.header = Card.Label(self.root, HEADERFONT, 28, "", Card.CREAM, 0, Card.H / 2 + 36, BAR_W, 34)
    self.hint = Card.Label(self.root, CHATFONT, 20, "Or right-click a card: you take nothing now, and it is never offered to you again", Card.CREAM, 0, Card.H / 2 + 62, BAR_W, 24)
    self.bar = Card.Box(self.root, BAR_W, BAR_H, Card.GOLD, 0, Card.H / 2 + 13)

    self.time_total = math.max(0.1, timeout or 5)
    self.time_left = self.time_total
    self:ShowTime()
    self:Show()
    self:StartUpdating()
    TheFrontEnd:GetSound():PlaySound("dontstarve/HUD/research_available")
end

function DraftCards:Close()
    if self.root == nil then return end
    self:StopUpdating()
    self:Hide()
    self.root:Kill()
    self.root, self.header, self.hint, self.bar = nil, nil, nil, nil
end

function DraftCards:ShowTime()
    self.header:SetString(string.format("%s Press 1, 2, 3 or click a card (%d)", self.title, math.ceil(self.time_left)))
    self.bar:SetSize(math.max(1, BAR_W * self.time_left / self.time_total), BAR_H)
end

function DraftCards:OnUpdate(dt)
    if self.root == nil or TheNet:IsServerPaused() then return end
    self.time_left = math.max(0, self.time_left - dt)
    self:ShowTime()
end

return DraftCards
