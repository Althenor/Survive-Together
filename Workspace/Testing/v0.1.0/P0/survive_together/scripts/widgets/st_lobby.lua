-- scripts/widgets/st_lobby.lua
-- The character selection: only the characters this mod has made ready can be picked. They come first and in colour,
-- the others are dark. There is no random character.

local READY = require("defs/characters")
local DARK = { 0.16, 0.16, 0.18, 1 }

local M = { READY = READY }

function M.Order(characters)
    local ready, rest = {}, {}
    for _, name in ipairs(characters) do
        if READY[name] then ready[#ready + 1] = name
        elseif name ~= "random" then rest[#rest + 1] = name end
    end
    for _, name in ipairs(rest) do ready[#ready + 1] = name end
    return ready
end

-- widgets/redux/characterbutton
function M.PatchButton(button)
    local SetCharacter, focus, click = button.SetCharacter, button.ongainfocus, button.onclick
    local function Shade()
        button.st_closed = READY[button.herocharacter] == nil
        if button.st_closed then
            button.image:SetTint(unpack(DARK))
            button.head_animstate:SetMultColour(unpack(DARK))
            button.lock_img:Hide()
        end
    end
    function button:SetCharacter(...)
        SetCharacter(self, ...)
        Shade()
    end
    button.ongainfocus = function(...) if focus and not button.st_closed then focus(...) end end
    button:SetOnClick(function(...) if click and not button.st_closed then click(...) end end)
    Shade()
end

-- widgets/redux/characterselect: the class itself, because its list is made in the constructor
function M.PatchList(CharacterSelect)
    local Build = CharacterSelect._BuildCharactersList
    function CharacterSelect:_BuildCharactersList(...) return M.Order(Build(self, ...)) end
end

return M
