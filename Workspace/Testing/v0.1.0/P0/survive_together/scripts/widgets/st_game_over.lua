-- scripts/widgets/st_game_over.lua
-- The end of a run: everything turns black, with "Game Over" or "Victory!" in the middle. Esc opens DST's menu, to leave the world.

local Screen = require("widgets/screen")
local Widget = require("widgets/widget")
local Image = require("widgets/image")
local Text = require("widgets/text")
local ImageButton = require("widgets/imagebutton")

local FADE = 1.5 -- seconds until the screen is black

local GameOver = Class(Screen, function(self, nights, level, won)
    Screen._ctor(self, "SurviveTogetherGameOver")
    self.time = 0
    self.black = self:AddChild(Image("images/global.xml", "square.tex"))
    self.black:SetVRegPoint(ANCHOR_MIDDLE)
    self.black:SetHRegPoint(ANCHOR_MIDDLE)
    self.black:SetVAnchor(ANCHOR_MIDDLE)
    self.black:SetHAnchor(ANCHOR_MIDDLE)
    self.black:SetScaleMode(SCALEMODE_FILLSCREEN)
    self.black:SetTint(0, 0, 0, 0)

    self.root = self:AddChild(Widget("root"))
    self.root:SetVAnchor(ANCHOR_MIDDLE)
    self.root:SetHAnchor(ANCHOR_MIDDLE)
    self.root:SetScaleMode(SCALEMODE_PROPORTIONAL)
    self.title = self.root:AddChild(Text(HEADERFONT, 110, won and "Victory!" or "Game Over", won and { 0.98, 0.76, 0.36, 1 } or { 0.80, 0.16, 0.12, 1 }))
    self.note = self.root:AddChild(Text(CHATFONT, 30, string.format(won and "The fortress stood through all %d %s. Your team reached level %d." or "The fortress stood for %d %s. Your team reached level %d.", nights, nights == 1 and "night" or "nights", level), { 0.85, 0.80, 0.68, 1 }))
    self.note:SetPosition(0, -90)
    self.menu = self.root:AddChild(ImageButton())
    self.menu:SetText("Menu")
    self.menu:SetPosition(0, -190)
    self.menu:SetOnClick(function() self:OpenMenu() end)
    self.root:Hide()
    self.default_focus = self.menu
end)

function GameOver:OpenMenu()
    TheFrontEnd:PushScreen(require("screens/redux/pausescreen")())
end

function GameOver:OnControl(control, down)
    if GameOver._base.OnControl(self, control, down) then return true end
    if not down and (control == CONTROL_CANCEL or control == CONTROL_PAUSE) then
        self:OpenMenu()
        return true
    end
end

function GameOver:OnUpdate(dt)
    if self.time >= FADE then return end
    self.time = self.time + dt
    self.black:SetTint(0, 0, 0, math.min(1, self.time / FADE))
    if self.time >= FADE then self.root:Show() end
end

function GameOver.Open(nights, level, won) TheFrontEnd:PushScreen(GameOver(nights, level, won)) end

return GameOver
