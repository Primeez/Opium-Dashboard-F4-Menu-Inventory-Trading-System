--[[
    Opium's UI - Styled Scroll Panel
    Custom scrollbar with JJK theme
]]

local PANEL = {}

function PANEL:Init()
    self.T = OPIUM_UI.Theme

    self.VBar = self:GetVBar()
    self.VBar:SetHideButtons(true)
    self.VBar:SetWide(6)

    self.VBar.Paint = function(_, w, h)
        draw.RoundedBox(3, 0, 0, w, h, Color(255, 255, 255, 10))
    end

    self.VBar.btnGrip.Paint = function(_, w, h)
        draw.RoundedBox(3, 0, 0, w, h, OPIUM_UI.Theme.Accent)
    end
end

function PANEL:Paint(w, h)
    -- Transparent background by default
end

vgui.Register("OpiumUI_ScrollPanel", PANEL, "DScrollPanel")




