--[[
    Opium's UI - Navigation Bar
    Vertical sidebar with tab icons and labels
    Masterclass JJK design with gradient buttons, accents, and diamond ornaments
]]

local PANEL = {}

function PANEL:Init()
    self.T = OPIUM_UI.Theme
    self.Tabs = {}
    self.ActiveTab = nil
    self.HoverTab = nil

    -- Social / External Links Buttons
    local function createNavBtn(matPath, linkKey)
        local mat = Material(matPath, "smooth mips")
        local btn = vgui.Create("DButton", self)
        btn:SetText("")
        btn:SetSize(48, 48)
        btn.HoverFrac = 0
        btn.Paint = function(pnl, w, h)
            pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 15)
            
            -- Stop sub-pixel rendering jitter at the end of animations
            if pnl.HoverFrac < 0.005 then pnl.HoverFrac = 0 end
            if pnl.HoverFrac > 0.995 then pnl.HoverFrac = 1 end
            
            local time = CurTime()
            local iconSize = 32 + (pnl.HoverFrac * 6) -- Base 32, scales up to 38 on hover
            local iconX = w/2 - iconSize/2
            local iconY = h/2 - iconSize/2
            
            if not mat:IsError() then
                -- Glow effect based on hover
                if pnl.HoverFrac > 0.05 then
                    local glowSize = iconSize * 1.5
                    local glowAlpha = pnl.HoverFrac * 100
                    surface.SetDrawColor(88, 101, 242, glowAlpha) -- Generic glow
                    surface.SetMaterial(Material("sprites/light_glow02_add", "smooth"))
                    surface.DrawTexturedRect(w/2 - glowSize/2, h/2 - glowSize/2, glowSize, glowSize)
                end
                
                -- Actual Icon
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

    -- Auto-select first tab, hide all others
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
    -- Update hover fractions
    for _, tab in ipairs(self.Tabs) do
        local target = (tab.id == self.ActiveTab) and 1 or (tab.id == self.HoverTab and 0.5 or 0)
        tab.hoverFrac = OPIUM_UI.Anim:SmoothLerp(tab.hoverFrac, target, 10)
    end
end

function PANEL:Paint(w, h)
    local T = self.T
    local D = OPIUM_UI.Draw
    local time = CurTime()

    -- Sidebar background - matching admin panel and job confirmation
    draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 250))
    draw.RoundedBox(0, 0, 0, w, h, Color(T.Background.r, T.Background.g, T.Background.b, 245))

    -- Gradient overlay (left to right, accent tinted)
    local gradMat = Material("gui/gradient")
    surface.SetMaterial(gradMat)
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 8)
    surface.DrawTexturedRect(0, 0, w, h)

    -- Top glass
    draw.RoundedBoxEx(0, 0, 0, w, h * 0.35,
        Color(T.Surface.r, T.Surface.g, T.Surface.b, 20), true, true, false, false)

    -- Subtle animated pattern dots in background
    for i = 1, 12 do
        local px = (math.sin(time * 0.3 + i * 1.7) * 0.5 + 0.5) * w
        local py = (math.cos(time * 0.2 + i * 2.3) * 0.5 + 0.5) * h
        draw.RoundedBox(1, px, py, 2, 2, Color(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 8))
    end

    -- Subtle vertical accent line on right edge
    local lineAlpha = 50 + math.sin(time * 1.2) * 15
    surface.SetDrawColor(ColorAlpha(T.Accent, lineAlpha))
    surface.DrawRect(w - 1, 0, 1, h)

    -- Second glow line behind
    surface.SetDrawColor(ColorAlpha(T.Accent, lineAlpha * 0.3))
    surface.DrawRect(w - 3, 0, 2, h)

    -- Navbar border (matching main frame style)
    surface.SetDrawColor(ColorAlpha(T.Accent, 30))
    surface.DrawOutlinedRect(0, 0, w, h, 1)
    surface.SetDrawColor(ColorAlpha(T.AccentGold, 15))
    surface.DrawOutlinedRect(1, 1, w - 2, h - 2, 1)

    -- Diamond ornaments at navbar corners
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
    -- Title area
    local startY = 120
    local tabHeight = 70
    local spacing = 10

    for i, tab in ipairs(self.Tabs) do
        local y = startY + (i - 1) * (tabHeight + spacing)
        tab.bounds = { x = 8, y = y, w = w - 16, h = tabHeight }
    end

    -- Position Social Buttons Horizontally at Bottom Center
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

    -- ═══════════════════════════════════
    -- TITLE AREA with halo circle
    -- ═══════════════════════════════════
    local branding = OPIUM_UI.Config.Branding or { Title = "OPIUM'S", LogoURL = "" }

    -- Subtle halo ring behind title/logo
    local haloAlpha = 20 + math.sin(time * 0.8) * 8
    D:CircleOutline(w / 2, 55, 38, ColorAlpha(T.Accent, haloAlpha), 1, 48)
    D:CircleOutline(w / 2, 55, 44, ColorAlpha(T.AccentGold, haloAlpha * 0.4), 1, 48)

    if branding.LogoURL and branding.LogoURL ~= "" then
        -- Image fetching and caching logic
        if not OPIUM_UI.LogoCache then OPIUM_UI.LogoCache = {} end
        
        if OPIUM_UI.LogoCache.URL ~= branding.LogoURL then
            OPIUM_UI.LogoCache.URL = branding.LogoURL
            OPIUM_UI.LogoCache.Mat = nil
            OPIUM_UI.LogoCache.Fetching = true
            
            http.Fetch(branding.LogoURL, function(body, len, headers, code)
                if code == 200 and len > 0 then
                    file.CreateDir("opium_ui")
                    -- Generate a unique filename based on the URL to prevent caching issues
                    local fileName = "custom_logo_" .. util.CRC(branding.LogoURL) .. ".png"
                    file.Write("opium_ui/" .. fileName, body)
                    
                    -- Use the ../data/ trick to load materials from the data folder in GMod
                    OPIUM_UI.LogoCache.Mat = Material("../data/opium_ui/" .. fileName, "noclamp smooth")
                end
                OPIUM_UI.LogoCache.Fetching = false
            end, function(err)
                OPIUM_UI.LogoCache.Fetching = false
                print("[Opium UI] Logo Fetch Error: ", err)
            end)
        end
        
        if OPIUM_UI.LogoCache.Mat and not OPIUM_UI.LogoCache.Mat:IsError() then
            -- Draw Logo
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(OPIUM_UI.LogoCache.Mat)
            
            -- Keep aspect ratio within a max box of 160x80
            local mw, mh = 160, 80
            local iw, ih = OPIUM_UI.LogoCache.Mat:Width(), OPIUM_UI.LogoCache.Mat:Height()
            local scale = math.min(mw / iw, mh / ih)
            local dw, dh = iw * scale, ih * scale
            
            surface.DrawTexturedRect(w / 2 - dw / 2, 55 - dh / 2, dw, dh)
        elseif OPIUM_UI.LogoCache.Fetching then
            -- Loading state
            T:DrawTextShadow("Chargement...", "OpiumUI_Small", w / 2, 55, T.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            -- Error / Fallback
            T:DrawTextShadow("Erreur Logo", "OpiumUI_Small", w / 2, 55, T.Danger, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    else
        -- Text rendering (Auto-split if string has a space)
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

    -- Small separator line under title/logo
    local sepW = 80
    local sepX = (w - sepW) / 2
    for col = 0, sepW do
        local frac = col / sepW
        local a = math.sin(frac * math.pi) * 50
        surface.SetDrawColor(ColorAlpha(T.AccentGold, a))
        surface.DrawRect(sepX + col, 102, 1, 1)
    end

    -- ═══════════════════════════════════
    -- DRAW TABS
    -- ═══════════════════════════════════
    for i, tab in ipairs(self.Tabs) do
        if not tab.bounds then continue end
        local b = tab.bounds
        local isActive = (tab.id == self.ActiveTab)

        -- ────────────────────────────────
        -- Button background gradient
        -- ────────────────────────────────
        local bgAlphaTop = isActive and 35 or (tab.hoverFrac * 20)
        local bgAlphaBot = isActive and 15 or (tab.hoverFrac * 8)

        if bgAlphaTop > 0.5 then
            for row = 0, b.h - 1 do
                local frac = row / b.h
                local a = Lerp(frac, bgAlphaTop, bgAlphaBot)
                if isActive then
                    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, a)
                else
                    surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, a)
                end
                surface.DrawRect(b.x, b.y + row, b.w, 1)
            end
        end

        -- ────────────────────────────────
        -- Left accent bar (gold, animated)
        -- ────────────────────────────────
        if isActive then
            local barW = 3
            local barPulse = 0.85 + math.sin(time * 2.5) * 0.15

            -- Clean Glow behind accent bar
            local gradMat = Material("vgui/gradient-l")
            surface.SetMaterial(gradMat)
            surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 60 * barPulse)
            surface.DrawTexturedRect(b.x + barW, b.y + 6, 8, b.h - 12)

            -- Solid accent bar
            draw.RoundedBox(2, b.x, b.y + 6, barW, b.h - 12, ColorAlpha(T.AccentGold, 255 * barPulse))
        elseif tab.hoverFrac > 0.05 then
            -- Hover: thinner accent bar fading in
            local barAlpha = tab.hoverFrac * 180
            draw.RoundedBox(1, b.x, b.y + 12, 2, b.h - 24, ColorAlpha(T.AccentGold, barAlpha))
        end

        -- ────────────────────────────────
        -- Border lines (subtle)
        -- ────────────────────────────────
        if isActive then
            -- Top & bottom subtle lines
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

        -- ────────────────────────────────
        -- Dot stipple texture inside button
        -- ────────────────────────────────
        local dotSp = 10
        local dotMaxAlpha = isActive and 25 or (10 + tab.hoverFrac * 15)
        for ddx = b.x + 4, b.x + b.w - 4, dotSp do
            for ddy = b.y + 4, b.y + b.h - 4, dotSp do
                local edgeFadeX = math.min((ddx - b.x) / 25, (b.x + b.w - ddx) / 25, 1)
                local edgeFadeY = math.min((ddy - b.y) / 18, (b.y + b.h - ddy) / 18, 1)
                local dotAlpha = edgeFadeX * edgeFadeY * dotMaxAlpha
                if dotAlpha > 1 then
                    surface.SetDrawColor(255, 255, 255, dotAlpha)
                    surface.DrawRect(ddx, ddy, 1, 1)
                end
            end
        end

        -- ────────────────────────────────
        -- Text
        -- ────────────────────────────────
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

        -- ────────────────────────────────
        -- Hover diamond icon (slides in from left)
        -- ────────────────────────────────
        if tab.hoverFrac > 0.05 and not isActive then
            local diamondX = b.x + 10 + (1 - tab.hoverFrac) * (-8)
            local diamondAlpha = tab.hoverFrac * 150
            D:Diamond(diamondX, b.y + b.h / 2, 3, 4, ColorAlpha(T.AccentGold, diamondAlpha))
        end

        -- Active diamond (always visible)
        if isActive then
            local diamondPulse = 0.8 + math.sin(time * 2) * 0.2
            D:Diamond(b.x + 10, b.y + b.h / 2, 4, 5, ColorAlpha(T.AccentGold, 200 * diamondPulse))
        end
        
        -- Badge (Trade Notifications)
        -- We sync it dynamically if it's the trade tab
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

        -- ═══════════════════════════════════
        -- SEPARATOR between buttons
        -- Diamond ornament flanked by fading lines
        -- ═══════════════════════════════════
        if i < #self.Tabs then
            local sepY = b.y + b.h + 4
            local sepCenterX = b.x + b.w / 2

            -- Small centered diamond
            D:Diamond(sepCenterX, sepY + 1, 3, 3, ColorAlpha(T.AccentGold, 50))

            -- Left fading line
            local lineW = (b.w / 2) - 20
            for col = 0, lineW do
                local frac = col / lineW
                local a = frac * 40
                surface.SetDrawColor(ColorAlpha(T.AccentGold, a))
                surface.DrawRect(b.x + 8 + col, sepY, 1, 1)
            end

            -- Right fading line
            for col = 0, lineW do
                local frac = 1 - (col / lineW)
                local a = frac * 40
                surface.SetDrawColor(ColorAlpha(T.AccentGold, a))
                surface.DrawRect(sepCenterX + 8 + col, sepY, 1, 1)
            end
        end
    end
end

vgui.Register("OpiumUI_Navbar", PANEL, "DPanel")




