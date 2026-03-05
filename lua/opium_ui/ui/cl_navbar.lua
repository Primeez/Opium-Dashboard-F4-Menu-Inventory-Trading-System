local PANEL = {}

local _navGradMat = Material("gui/gradient")
local _navGradLeftMat = Material("vgui/gradient-l")
local _navGlowMat = Material("sprites/light_glow02_add", "smooth")

local _navBg1 = Color(0, 0, 0, 250)
local _navBg2 = Color(0, 0, 0, 245)
local _navGlassCol = Color(0, 0, 0, 20)
local _navDotCol = Color(0, 0, 0, 8)
local _navSepCol = Color(0, 0, 0, 0)

function PANEL:Init()
    self.T = OPIUM_UI.Theme
    self.Tabs = {}
    self.ActiveTab = nil
    self.HoverTab = nil

    local function createNavBtn(matPath, linkKey)
        local mat = Material(matPath, "smooth mips")
        local btn = vgui.Create("DButton", self)
        btn:SetText("")
        btn:SetSize(48, 48)
        btn.HoverFrac = 0
        btn.Paint = function(pnl, w, h)
            pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 15)
            
            if pnl.HoverFrac < 0.005 then pnl.HoverFrac = 0 end
            if pnl.HoverFrac > 0.995 then pnl.HoverFrac = 1 end
            
            local time = CurTime()
            local iconSize = 32 + (pnl.HoverFrac * 6) 
            local iconX = w/2 - iconSize/2
            local iconY = h/2 - iconSize/2
            
            if not mat:IsError() then
                
                if pnl.HoverFrac > 0.05 then
                    local glowSize = iconSize * 1.5
                    local glowAlpha = pnl.HoverFrac * 100
                    surface.SetDrawColor(88, 101, 242, glowAlpha) 
                    surface.SetMaterial(_navGlowMat)
                    surface.DrawTexturedRect(w/2 - glowSize/2, h/2 - glowSize/2, glowSize, glowSize)
                end
                
                local col = Color(255, 255, 255, 200 + pnl.HoverFrac * 55)
                surface.SetDrawColor(col)
                surface.SetMaterial(mat)
                surface.DrawTexturedRect(iconX, iconY, iconSize, iconSize)
            end
        end
        btn.DoClick = function()
            surface.PlaySound("button_click_opium.wav")
            local link = OPIUM_UI.Config.Branding[linkKey]
            if link and link ~= "" then
                gui.OpenURL(link)
            end
        end
        return btn
    end

    self.DiscordBtn = createNavBtn("opium_ui/discord_ico.png", "DiscordLink")
    self.SiteBtn = createNavBtn("opium_ui/Internet_opium.png", "SiteLink")
    self.RulesBtn = createNavBtn("opium_ui/rules_opium.png", "RulesLink")
end

function PANEL:AddTab(id, label, icon, panel)
    local tab = {
        id = id,
        label = label,
        icon = icon and Material(icon, "smooth mips") or nil,
        panel = panel,
        hoverFrac = 0,
        badgeCount = 0,
    }
    table.insert(self.Tabs, tab)

    if #self.Tabs == 1 then
        self:SetActiveTab(id)
    else
        if panel and IsValid(panel) then
            panel:SetVisible(false)
        end
    end

    return tab
end

function PANEL:SetActiveTab(id)
    self.ActiveTab = id

    for _, tab in ipairs(self.Tabs) do
        if tab.panel and IsValid(tab.panel) then
            tab.panel:SetVisible(tab.id == id)
        end
    end

    if self.OnTabChanged then
        self:OnTabChanged(id)
    end
end

function PANEL:GetActiveTab()
    return self.ActiveTab
end

function PANEL:SetTabBadge(id, count)
    for _, tab in ipairs(self.Tabs) do
        if tab.id == id then
            tab.badgeCount = count
            break
        end
    end
end

function PANEL:Think()
    
    for _, tab in ipairs(self.Tabs) do
        local target = (tab.id == self.ActiveTab) and 1 or (tab.id == self.HoverTab and 0.5 or 0)
        tab.hoverFrac = OPIUM_UI.Anim:SmoothLerp(tab.hoverFrac, target, 10)
    end
end

function PANEL:Paint(w, h)
    local T = self.T
    local D = OPIUM_UI.Draw
    local time = CurTime()

    draw.RoundedBox(0, 0, 0, w, h, _navBg1)
    _navBg2.r = T.Background.r; _navBg2.g = T.Background.g; _navBg2.b = T.Background.b
    draw.RoundedBox(0, 0, 0, w, h, _navBg2)

    surface.SetMaterial(_navGradMat)
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 8)
    surface.DrawTexturedRect(0, 0, w, h)

    _navGlassCol.r = T.Surface.r; _navGlassCol.g = T.Surface.g; _navGlassCol.b = T.Surface.b
    draw.RoundedBoxEx(0, 0, 0, w, h * 0.35, _navGlassCol, true, true, false, false)

    for i = 1, 12 do
        local px = (math.sin(time * 0.3 + i * 1.7) * 0.5 + 0.5) * w
        local py = (math.cos(time * 0.2 + i * 2.3) * 0.5 + 0.5) * h
        _navDotCol.r = T.AccentGold.r; _navDotCol.g = T.AccentGold.g; _navDotCol.b = T.AccentGold.b
        draw.RoundedBox(1, px, py, 2, 2, _navDotCol)
    end

    local lineAlpha = 50 + math.sin(time * 1.2) * 15
    surface.SetDrawColor(ColorAlpha(T.Accent, lineAlpha))
    surface.DrawRect(w - 1, 0, 1, h)

    surface.SetDrawColor(ColorAlpha(T.Accent, lineAlpha * 0.3))
    surface.DrawRect(w - 3, 0, 2, h)

    surface.SetDrawColor(ColorAlpha(T.Accent, 30))
    surface.DrawOutlinedRect(0, 0, w, h, 1)
    surface.SetDrawColor(ColorAlpha(T.AccentGold, 15))
    surface.DrawOutlinedRect(1, 1, w - 2, h - 2, 1)

    local ornInset = 14
    local ornSize = 5
    local ornPulse = 0.8 + math.sin(time * 2) * 0.2
    local ornColor = ColorAlpha(T.AccentGold, ornPulse * 160)
    local ornOutline = ColorAlpha(T.Accent, ornPulse * 50)

    D:Diamond(ornInset, ornInset, ornSize, ornSize, ornColor)
    D:Diamond(w - ornInset, ornInset, ornSize, ornSize, ornColor)
    D:Diamond(ornInset, h - ornInset, ornSize, ornSize, ornColor)
    D:Diamond(w - ornInset, h - ornInset, ornSize, ornSize, ornColor)

    D:DiamondOutline(ornInset, ornInset, ornSize * 2, ornSize * 2, ornOutline, 1)
    D:DiamondOutline(w - ornInset, ornInset, ornSize * 2, ornSize * 2, ornOutline, 1)
    D:DiamondOutline(ornInset, h - ornInset, ornSize * 2, ornSize * 2, ornOutline, 1)
    D:DiamondOutline(w - ornInset, h - ornInset, ornSize * 2, ornSize * 2, ornOutline, 1)
end

function PANEL:PerformLayout(w, h)
    
    local startY = 120
    local tabHeight = 70
    local spacing = 10

    for i, tab in ipairs(self.Tabs) do
        local y = startY + (i - 1) * (tabHeight + spacing)
        tab.bounds = { x = 8, y = y, w = w - 16, h = tabHeight }
    end

    local btnSize = 48
    local spacing = 10
    local totalW = (btnSize * 3) + (spacing * 2)
    local startX = w / 2 - totalW / 2
    local startY = h - btnSize - 15

    if IsValid(self.SiteBtn) then
        self.SiteBtn:SetPos(startX, startY)
    end
    
    if IsValid(self.DiscordBtn) then
        self.DiscordBtn:SetPos(startX + btnSize + spacing, startY)
    end

    if IsValid(self.RulesBtn) then
        self.RulesBtn:SetPos(startX + (btnSize * 2) + (spacing * 2), startY)
    end
end

function PANEL:OnCursorMoved(x, y)
    local oldHoverTab = self.HoverTab
    self.HoverTab = nil
    for _, tab in ipairs(self.Tabs) do
        if tab.bounds then
            local b = tab.bounds
            if x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h then
                self.HoverTab = tab.id
                self:SetCursor("hand")
                
                if oldHoverTab ~= self.HoverTab then
                    OPIUM_UI:PlayHoverSound()
                end
                
                return
            end
        end
    end
    self:SetCursor("arrow")
end

function PANEL:OnCursorExited()
    self.HoverTab = nil
end

function PANEL:OnMousePressed(keyCode)
    if keyCode == MOUSE_LEFT and self.HoverTab then
        surface.PlaySound("button_click_opium.wav")
        self:SetActiveTab(self.HoverTab)
    end
end

function PANEL:PaintOver(w, h)
    local T = self.T
    local D = OPIUM_UI.Draw
    local time = CurTime()

    local branding = OPIUM_UI.Config.Branding or { Title = "OPIUM'S", LogoURL = "" }

    local haloAlpha = 20 + math.sin(time * 0.8) * 8
    D:CircleOutline(w / 2, 55, 38, ColorAlpha(T.Accent, haloAlpha), 1, 48)
    D:CircleOutline(w / 2, 55, 44, ColorAlpha(T.AccentGold, haloAlpha * 0.4), 1, 48)

    if branding.LogoURL and branding.LogoURL ~= "" then
        
        if not OPIUM_UI.LogoCache then OPIUM_UI.LogoCache = {} end
        
        if OPIUM_UI.LogoCache.URL ~= branding.LogoURL then
            OPIUM_UI.LogoCache.URL = branding.LogoURL
            OPIUM_UI.LogoCache.Mat = nil
            OPIUM_UI.LogoCache.Fetching = true
            
            http.Fetch(branding.LogoURL, function(body, len, headers, code)
                if code == 200 and len > 0 then
                    file.CreateDir("opium_ui")
                    
                    local fileName = "custom_logo_" .. util.CRC(branding.LogoURL) .. ".png"
                    file.Write("opium_ui/" .. fileName, body)
                    
                    OPIUM_UI.LogoCache.Mat = Material("../data/opium_ui/" .. fileName, "noclamp smooth")
                end
                OPIUM_UI.LogoCache.Fetching = false
            end, function(err)
                OPIUM_UI.LogoCache.Fetching = false
                print("[Opium UI] Logo Fetch Error: ", err)
            end)
        end
        
        if OPIUM_UI.LogoCache.Mat and not OPIUM_UI.LogoCache.Mat:IsError() then
            
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(OPIUM_UI.LogoCache.Mat)
            
            local mw, mh = 160, 80
            local iw, ih = OPIUM_UI.LogoCache.Mat:Width(), OPIUM_UI.LogoCache.Mat:Height()
            local scale = math.min(mw / iw, mh / ih)
            local dw, dh = iw * scale, ih * scale
            
            surface.DrawTexturedRect(w / 2 - dw / 2, 55 - dh / 2, dw, dh)
        elseif OPIUM_UI.LogoCache.Fetching then
            
            T:DrawTextShadow(OPIUM_UI:Lang("nav_loading"), "OpiumUI_Small", w / 2, 55, T.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            
            T:DrawTextShadow(OPIUM_UI:Lang("nav_logo_error"), "OpiumUI_Small", w / 2, 55, T.Danger, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    else
        
        local rawTitle = branding.Title or "OPIUM'S"
        local parts = string.Explode(" ", rawTitle)
        
        if #parts > 1 then
            local p1 = parts[1]
            table.remove(parts, 1)
            local p2 = string.Implode(" ", parts)
            T:DrawTextShadow(p1, "OpiumUI_Title", w / 2, 45, T.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2)
            T:DrawTextShadow(p2, "OpiumUI_Small", w / 2, 82, T.AccentGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            T:DrawTextShadow(rawTitle, "OpiumUI_Title", w / 2, 60, T.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2)
        end
    end

    local sepW = 80
    local sepX = (w - sepW) / 2
    
    local third = math.floor(sepW / 3)
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 25)
    surface.DrawRect(sepX, 102, third, 1)
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 50)
    surface.DrawRect(sepX + third, 102, third, 1)
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 25)
    surface.DrawRect(sepX + third * 2, 102, sepW - third * 2, 1)

    for i, tab in ipairs(self.Tabs) do
        if not tab.bounds then continue end
        local b = tab.bounds
        local isActive = (tab.id == self.ActiveTab)

        local bgAlphaTop = isActive and 35 or (tab.hoverFrac * 20)
        local bgAlphaBot = isActive and 15 or (tab.hoverFrac * 8)

        if bgAlphaTop > 0.5 then
            
            local steps = 8
            local stepH = math.ceil(b.h / steps)
            local gCol = isActive and T.AccentGold or T.Accent
            for gi = 0, steps - 1 do
                local a = Lerp(gi / steps, bgAlphaTop, bgAlphaBot)
                surface.SetDrawColor(gCol.r, gCol.g, gCol.b, a)
                surface.DrawRect(b.x, b.y + gi * stepH, b.w, stepH)
            end
        end

        if isActive then
            local barW = 3
            local barPulse = 0.85 + math.sin(time * 2.5) * 0.15

            surface.SetMaterial(_navGradLeftMat)
            surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 60 * barPulse)
            surface.DrawTexturedRect(b.x + barW, b.y + 6, 8, b.h - 12)

            draw.RoundedBox(2, b.x, b.y + 6, barW, b.h - 12, ColorAlpha(T.AccentGold, 255 * barPulse))
        elseif tab.hoverFrac > 0.05 then
            
            local barAlpha = tab.hoverFrac * 180
            draw.RoundedBox(1, b.x, b.y + 12, 2, b.h - 24, ColorAlpha(T.AccentGold, barAlpha))
        end

        if isActive then
            
            local lineAlpha = 60
            surface.SetDrawColor(ColorAlpha(T.AccentGold, lineAlpha))
            surface.DrawRect(b.x + 8, b.y, b.w - 16, 1)
            surface.DrawRect(b.x + 8, b.y + b.h - 1, b.w - 16, 1)
        elseif tab.hoverFrac > 0.01 then
            local lineAlpha = tab.hoverFrac * 40
            surface.SetDrawColor(ColorAlpha(T.Accent, lineAlpha))
            surface.DrawRect(b.x + 8, b.y, b.w - 16, 1)
            surface.DrawRect(b.x + 8, b.y + b.h - 1, b.w - 16, 1)
        end

        if not tab.BgPatternLines or tab.OldW ~= b.w or tab.OldH ~= b.h or tab.OldX ~= b.x or tab.OldY ~= b.y then
            tab.OldW, tab.OldH, tab.OldX, tab.OldY = b.w, b.h, b.x, b.y
            tab.BgPatternLines = {}
            local step = 12
            local pad = 1 
            for x = -b.h, b.w + b.h, step do
                
                local min_y = math.max(b.y + pad, b.y + x - (b.w - pad))
                local max_y = math.min(b.y + b.h - pad, b.y + x - pad)
                
                if min_y <= max_y then
                    local x1 = b.x + x - (min_y - b.y)
                    local y1 = min_y
                    local x2 = b.x + x - (max_y - b.y)
                    local y2 = max_y
                    
                    if x1 ~= x2 or y1 ~= y2 then 
                        table.insert(tab.BgPatternLines, { x1 = x1, y1 = y1, x2 = x2, y2 = y2 })
                    end
                end
            end
        end

        local lineMaxAlpha = isActive and 12 or (3 + tab.hoverFrac * 6)
        if lineMaxAlpha > 0 then
            surface.SetDrawColor(255, 255, 255, lineMaxAlpha)
            for j = 1, #tab.BgPatternLines do
                local ln = tab.BgPatternLines[j]
                surface.DrawLine(ln.x1, ln.y1, ln.x2, ln.y2)
            end
        end

        local textColor
        if isActive then
            textColor = T.AccentGold
        else
            textColor = T:LerpColor(tab.hoverFrac, T.TextDim, T.Text)
        end

        if tab.icon then
            local iconSize = 24
            surface.SetDrawColor(textColor)
            surface.SetMaterial(tab.icon)
            surface.DrawTexturedRect(b.x + 20, b.y + (b.h - iconSize) / 2, iconSize, iconSize)

            T:DrawTextShadow(tab.label, "OpiumUI_Body", b.x + 52, b.y + b.h / 2, textColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            T:DrawTextShadow(tab.label, "OpiumUI_Body", b.x + b.w / 2, b.y + b.h / 2, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        if tab.hoverFrac > 0.05 and not isActive then
            local diamondX = b.x + 10 + (1 - tab.hoverFrac) * (-8)
            local diamondAlpha = tab.hoverFrac * 150
            D:Diamond(diamondX, b.y + b.h / 2, 3, 4, ColorAlpha(T.AccentGold, diamondAlpha))
        end

        if isActive then
            local diamondPulse = 0.8 + math.sin(time * 2) * 0.2
            D:Diamond(b.x + 10, b.y + b.h / 2, 4, 5, ColorAlpha(T.AccentGold, 200 * diamondPulse))
        end
        
        if tab.id == "trade" and OPIUM_UI.TradeRequests then
            tab.badgeCount = #OPIUM_UI.TradeRequests
        end
        
        if tab.badgeCount and tab.badgeCount > 0 then
            local badgeText = "+" .. tab.badgeCount
            surface.SetFont("OpiumUI_Small")
            local bw, bh = surface.GetTextSize(badgeText)
            local pad = 6
            local bx = b.x + b.w - bw - pad * 2 - 15
            local by = b.y + b.h/2 - bh/2
            
            draw.RoundedBox(6, bx, by, bw + pad * 2, bh, T.Danger)
            draw.SimpleText(badgeText, "OpiumUI_Small", bx + pad, by, T.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        if i < #self.Tabs then
            local sepY = b.y + b.h + 4
            local sepCenterX = b.x + b.w / 2

            D:Diamond(sepCenterX, sepY + 1, 3, 3, ColorAlpha(T.AccentGold, 50))

            local lineW = (b.w / 2) - 20
            local lt = math.floor(lineW / 3)
            surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 13)
            surface.DrawRect(b.x + 8, sepY, lt, 1)
            surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 27)
            surface.DrawRect(b.x + 8 + lt, sepY, lt, 1)
            surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 40)
            surface.DrawRect(b.x + 8 + lt * 2, sepY, lineW - lt * 2, 1)

            surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 40)
            surface.DrawRect(sepCenterX + 8, sepY, lt, 1)
            surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 27)
            surface.DrawRect(sepCenterX + 8 + lt, sepY, lt, 1)
            surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 13)
            surface.DrawRect(sepCenterX + 8 + lt * 2, sepY, lineW - lt * 2, 1)
        end
    end
end

vgui.Register("OpiumUI_Navbar", PANEL, "DPanel")
