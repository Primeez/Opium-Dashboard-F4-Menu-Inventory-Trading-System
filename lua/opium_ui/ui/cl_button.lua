--[[
    Opium's UI - Styled Button Component
    A beautiful button with hover/click animations
]]

local PANEL = {}

function PANEL:Init()
    self.T = OPIUM_UI.Theme

    self.Label = ""
    self.Icon = nil
    self.HoverFrac = 0
    self.ClickFrac = 0
    self.IsHovered = false
    self.Disabled = false

    self.ColorNormal = self.T.Accent
    self.ColorHover = Color(
        math.min(self.T.Accent.r + 30, 255),
        math.min(self.T.Accent.g + 30, 255),
        math.min(self.T.Accent.b + 30, 255)
    )

    self:SetCursor("hand")
    self:SetText("")
end

function PANEL:SetLabel(text)
    self.Label = text
end

function PANEL:SetIcon(matPath)
    self.Icon = Material(matPath, "smooth mips")
end

function PANEL:SetColor(normal, hover)
    self.ColorNormal = normal
    self.ColorHover = hover or Color(
        math.min(normal.r + 30, 255),
        math.min(normal.g + 30, 255),
        math.min(normal.b + 30, 255)
    )
end

function PANEL:SetDisabled(disabled)
    self.Disabled = disabled
    self:SetCursor(disabled and "arrow" or "hand")
end

function PANEL:OnCursorEntered()
    if self:GetDisabled() then return end
    self.IsHovered = true
    if not self.SoundPlayed then
        OPIUM_UI:PlayHoverSound()
        self.SoundPlayed = true
    end
end
function PANEL:OnCursorExited()
    self.IsHovered = false
end

function PANEL:OnMousePressed(keyCode)
    if keyCode == MOUSE_LEFT and not self.Disabled then
        self.ClickFrac = 1

        if self.DoClick then
            surface.PlaySound("button_click_opium.wav")
            self:DoClick()
        end
    end
end

function PANEL:Think()
    local target = self.IsHovered and 1 or 0
    self.HoverFrac = OPIUM_UI.Anim:SmoothLerp(self.HoverFrac, target, 12)
    self.ClickFrac = OPIUM_UI.Anim:SmoothLerp(self.ClickFrac, 0, 8)
end

function PANEL:Paint(w, h)
    local T = self.T

    -- Background color with hover interpolation
    local bgColor
    if self.Disabled then
        bgColor = Color(60, 60, 60, 200)
    else
        bgColor = T:LerpColor(self.HoverFrac, self.ColorNormal, self.ColorHover)
    end

    -- Click scale effect
    local shrink = self.ClickFrac * 2
    local x, y = shrink, shrink
    local bw, bh = w - shrink * 2, h - shrink * 2

    -- Draw shadow
    draw.RoundedBox(8, x + 2, y + 2, bw, bh, T.Shadow)

    -- Draw button
    draw.RoundedBox(8, x, y, bw, bh, bgColor)

    -- Hover glow border
    if self.HoverFrac > 0.01 and not self.Disabled then
        local glowAlpha = self.HoverFrac * 80
        surface.SetDrawColor(ColorAlpha(self.ColorHover, glowAlpha))
        surface.DrawOutlinedRect(x, y, bw, bh, 1)
    end

    -- Icon + Text
    local textColor = self.Disabled and T.TextDim or T.Text

    if self.Icon then
        local iconSize = bh * 0.5
        local totalWidth = iconSize + 6

        surface.SetFont("OpiumUI_Button")
        local tw = surface.GetTextSize(self.Label)
        totalWidth = totalWidth + tw

        local startX = (w - totalWidth) / 2

        surface.SetDrawColor(textColor)
        surface.SetMaterial(self.Icon)
        surface.DrawTexturedRect(startX, (h - iconSize) / 2, iconSize, iconSize)

        T:DrawTextShadow(self.Label, "OpiumUI_Button", startX + iconSize + 6, h / 2, textColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    else
        T:DrawTextShadow(self.Label, "OpiumUI_Button", w / 2, h / 2, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

vgui.Register("OpiumUI_Button", PANEL, "DButton")




