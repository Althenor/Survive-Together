-- scripts/widgets/st_minimap.lua
-- A small map in the corner, centred on the player, with a marker that always points to the fortress.
-- DST has a single map picture, shared with its full map screen, so this one hides while that is open.

local Widget = require("widgets/widget")
local Image = require("widgets/image")
local Card = require("widgets/st_card")

local W, H = 240, 135 -- the map picture has the shape of the screen
local EDGE = 12       -- keeps the marker inside the frame
local ZOOM = 2        -- 1 is the closest DST allows

local MiniMap = Class(Widget, function(self, owner)
    Widget._ctor(self, "SurviveTogetherMiniMap")
    self.owner = owner
    self.map = TheWorld.minimap.MiniMap
    Card.Box(self, W + 6, H + 6, { 0.05, 0.04, 0.03, 0.9 })
    self.picture = self:AddChild(Image())
    self.picture:SetSize(W, H)
    self.picture:SetClickable(false)
    self.picture.inst.ImageWidget:SetBlendMode(BLENDMODE.Additive)
    self.me = Card.Box(self, 7, 7, Card.CREAM)
    self.fort = self:AddChild(Widget("st_fort"))
    Card.Box(self.fort, 20, 20, Card.GOLD)
    Card.Icon(self.fort, "wall_stone_item", 18)
    self.distance = Card.Label(self, CHATFONT, 17, "", Card.CREAM, 0, -H / 2 - 13, W, 18)
    self:StartUpdating()
end)

-- Takes the map picture back after the full map screen used it
function MiniMap:Claim()
    if not self.map:IsVisible() then self.map:ToggleVisibility() end
    self.map:ResetOffset()
    self.map:Zoom(ZOOM - self.map:GetZoom())
    self.picture.inst.ImageWidget:SetTextureHandle(self.map:GetTextureHandle())
    self.picture:SetSize(W, H)
    self.claimed = true
end

function MiniMap:OnUpdate()
    if not self.owner:IsValid() then return end
    if self.owner.HUD and self.owner.HUD:IsMapScreenOpen() then
        self.claimed = false
        return
    end
    if not self.claimed or not self.map:IsVisible() then self:Claim() end

    if self.fort_x == nil then -- it never moves, so look it up only once
        local citadel = TheSim:FindFirstEntityWithTag("bastion_citadel")
        if citadel == nil then
            self.fort:Hide()
            return
        end
        local x, _, z = citadel.Transform:GetWorldPosition()
        self.fort_x, self.fort_z = x, z
        self.fort:Show()
    end
    local x, y = self.map:WorldPosToMapPos(self.fort_x, self.fort_z, 0)
    x, y = x * W / 2, y * H / 2
    local shrink = math.min(1, (W / 2 - EDGE) / math.max(1, math.abs(x)), (H / 2 - EDGE) / math.max(1, math.abs(y)))
    self.fort:SetPosition(x * shrink, y * shrink)

    local px, _, pz = self.owner.Transform:GetWorldPosition()
    local far = math.sqrt((px - self.fort_x) ^ 2 + (pz - self.fort_z) ^ 2)
    self.distance:SetString(far < 14 and "At the fort" or string.format("Fort: %d steps", far))
end

return MiniMap
