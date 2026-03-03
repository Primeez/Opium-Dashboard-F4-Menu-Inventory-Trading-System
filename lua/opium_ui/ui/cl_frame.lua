--[[
    Opium's UI - Main Frame
    The main menu window with animated open/close
    Masterclass JJK design with stencils, DrawPoly, and glow effects
]]

local PANEL = {}

-- Load JJK background image
local bgJJKMat = Material("opium_ui/bg_opium_ui.png", "noclamp smooth")

function PANEL:Init()
    self.T = OPIUM_UI.Theme

    local maxW, maxH = ScrW() * 0.95, ScrH() * 0.95
    local menuW = math.max(1000, ScrW() * 0.7)
    if menuW > maxW then menuW = maxW end
    
    local menuH = math.max(650, ScrH() * 0.75)
    if menuH > maxH then menuH = maxH end

    self:SetSize(menuW, menuH)
    self:SetTitle("")
    self:ShowCloseButton(false)
    self:SetDraggable(false)
    self:DockPadding(0, 0, 0, 0)

    -- No animation — instant open (avoids NULL panel hook issues)
    self.OpenFrac = 1

    -- Initialize cursed energy particles (reduced count)
    self.Particles = OPIUM_UI.Draw:InitParticles(6)

    -- Navigation bar (left sidebar)
    self.Navbar = vgui.Create("OpiumUI_Navbar", self)
    self.Navbar:Dock(LEFT)
    
    -- Dynamically scale navbar width: min 180, max 240
    local navW = math.Clamp(menuW * 0.2, 180, 240)
    self.Navbar:SetWide(navW)

    -- Content area
    self.ContentArea = vgui.Create("DPanel", self)
    self.ContentArea:Dock(FILL)
    self.ContentArea:DockMargin(0, 0, 0, 0)
    self.ContentArea.Paint = function() end

    -- Setup tabs
    self:SetupTabs()

    -- Center after everything is created
    self:Center()
    self:MakePopup()
    self:SetKeyboardInputEnabled(true) -- Doit être à true pour recevoir la touche Echap correctement dans l'UI
    
    self.NextThinkTime = CurTime()
    self.Think = function(pnl)
        if CurTime() < pnl.NextThinkTime then return end
        pnl.NextThinkTime = CurTime() + 0.1
        
        -- Option ESCAPE supprimee par requete utilisateur.
    end
end

function PANEL:SetupTabs()
    local cfg = OPIUM_UI.Config.Modules

    -- Info tab first (default tab)
    if cfg.Info then
        local infoPanel = vgui.Create("OpiumUI_InfoPanel", self.ContentArea)
        infoPanel:Dock(FILL)
        infoPanel:DockMargin(10, 10, 10, 10)
        self.Navbar:AddTab("info", OPIUM_UI:Lang("tab_info"), nil, infoPanel)
    end

    if cfg.Jobs then
        local jobsPanel = vgui.Create("OpiumUI_JobsPanel", self.ContentArea)
        jobsPanel:Dock(FILL)
        jobsPanel:DockMargin(10, 10, 10, 10)
        self.Navbar:AddTab("jobs", OPIUM_UI:Lang("tab_jobs"), nil, jobsPanel)
    end

    if cfg.Inventory then
        local invPanel = vgui.Create("OpiumUI_InventoryPanel", self.ContentArea)
        invPanel:Dock(FILL)
        invPanel:DockMargin(10, 10, 10, 10)
        self.Navbar:AddTab("inventory", OPIUM_UI:Lang("tab_inventory"), nil, invPanel)
    end

    if cfg.Gacha then
        local gachaPanel = vgui.Create("OpiumUI_GachaPanel", self.ContentArea)
        gachaPanel:Dock(FILL)
        gachaPanel:DockMargin(10, 10, 10, 10)
        self.Navbar:AddTab("gacha", "Invocation / Shop", nil, gachaPanel)
    end
    
    if cfg.Trade then
        local tradePanel = vgui.Create("OpiumUI_TradeTab", self.ContentArea)
        tradePanel:Dock(FILL)
        tradePanel:DockMargin(10, 10, 10, 10)
        self.Navbar:AddTab("trade", "Échanges", nil, tradePanel)
    end

    -- Personnage tab moved to Info module

    -- Admin tab moved to Settings panel

    if cfg.Settings ~= false then -- Default to true if not explicitly false
        local settingsPanel = vgui.Create("OpiumUI_SettingsPanel", self.ContentArea)
        settingsPanel:Dock(FILL)
        settingsPanel:DockMargin(10, 10, 10, 10)
        self.Navbar:AddTab("settings", "Paramètres", nil, settingsPanel)
    end
end

function PANEL:AnimClose()
    if IsValid(OPIUM_UI.ShopPopup) then
        OPIUM_UI.ShopPopup:Remove()
    end
    self:Remove()
    OPIUM_UI.MenuOpen = false
end

function PANEL:OnKeyCodePressed(key)
    if key == KEY_ESCAPE or key == KEY_F4 then
        -- Ne pas fermer le menu principal si on est en plein échange (fullscreen)
        if IsValid(OPIUM_UI.TradeMenu) then return end
        
        self:AnimClose()
    end
end

function PANEL:Paint(w, h)
    local T = self.T
    local D = OPIUM_UI.Draw
    local time = CurTime()
    local alpha = self.OpenFrac * 255

    -- ═══════════════════════════════════════════
    -- 1. DIM OVERLAY (fullscreen darken)
    -- ═══════════════════════════════════════════
    draw.RoundedBox(0, -ScrW(), -ScrH(), ScrW() * 3, ScrH() * 3, Color(0, 0, 0, alpha * 0.5))


    -- ═══════════════════════════════════════════
    -- 2. STENCIL-MASKED BACKGROUND
    --    Everything inside is clipped to rounded rect
    -- ═══════════════════════════════════════════
    D:BeginStencil(0, 0, 0, w, h)

    -- Animated vertical gradient background (deep violet → near-black)
    local pulseShift = math.sin(time * 0.4) * 4
    local colTop = Color(18 + pulseShift, 8, 35 + pulseShift, alpha)
    local colBot = Color(5, 2, 12, alpha)
    D:GradientV(0, 0, w, h, colTop, colBot)

    -- Cursed energy aura orbs (floating radial glows)
    local navW = 240
    local contentCX = navW + (w - navW) / 2
    local contentCY = h / 2

    local auras = {
        { speedX = 0.15, speedY = 0.12, rangeX = 0.25, rangeY = 0.3, size = 180, color = T.Accent },
        { speedX = -0.10, speedY = 0.08, rangeX = 0.20, rangeY = 0.25, size = 140, color = T.AccentGold },
        { speedX = 0.07, speedY = -0.14, rangeX = 0.30, rangeY = 0.20, size = 160, color = T.Accent },
    }

    for i, aura in ipairs(auras) do
        local ax = contentCX + math.sin(time * aura.speedX + i * 2) * (w * aura.rangeX)
        local ay = contentCY + math.cos(time * aura.speedY + i * 1.5) * (h * aura.rangeY)
        local auraAlpha = (3 + math.sin(time * 0.3 + i) * 1.5) * self.OpenFrac

        -- Radial glow: concentric rings fading outward
        local rings = 12
        for r = rings, 1, -1 do
            local frac = r / rings
            local radius = aura.size * frac
            local a = auraAlpha * (1 - frac) * (1 - frac)
            if a > 0.3 then
                surface.SetDrawColor(aura.color.r, aura.color.g, aura.color.b, a)
                -- Draw as a soft filled area using horizontal spans
                for row = -radius, radius, 2 do
                    local rowFrac = math.abs(row) / radius
                    local halfW = radius * math.sqrt(math.max(1 - rowFrac * rowFrac, 0))
                    surface.DrawRect(ax - halfW, ay + row, halfW * 2, 2)
                end
            end
        end
    end

    -- ═══════════════════════════════════════════
    -- 2.5 JJK BACKGROUND IMAGE (subtle overlay)  
    -- ═══════════════════════════════════════════
    if self.OpenFrac > 0.2 and not bgJJKMat:IsError() then
        local navW = 240
        local bgAlpha = self.OpenFrac * 1
        surface.SetDrawColor(255, 255, 255, bgAlpha)
        surface.SetMaterial(bgJJKMat)
        surface.DrawTexturedRect(navW, 0, w - navW, h)
    end

    -- ═══════════════════════════════════════════
    -- 3. SEALING CIRCLES (Gojo Unlimited Void)
    --    Concentric rotating rings on content area
    -- ═══════════════════════════════════════════
    if self.OpenFrac > 0.3 then
        local navW = 240
        local cx = navW + (w - navW) / 2
        local cy = h / 2
        local baseAlpha = self.OpenFrac * 18

        -- Ring definitions: { radius, segments, speed, dashRatio }
        local rings = {
            { r = math.min(w, h) * 0.12, segs = 64, speed =  0.15, dash = 1.0 },
            { r = math.min(w, h) * 0.22, segs = 80, speed = -0.10, dash = 0.6 },
            { r = math.min(w, h) * 0.33, segs = 96, speed =  0.07, dash = 0.5 },
            { r = math.min(w, h) * 0.44, segs = 112, speed = -0.05, dash = 0.4 },
            { r = math.min(w, h) * 0.56, segs = 128, speed =  0.03, dash = 0.35 },
        }

        for _, ring in ipairs(rings) do
            local r = ring.r
            local segs = ring.segs
            local rotation = time * ring.speed
            local dashLen = math.floor(segs * ring.dash)

            for i = 0, segs - 1 do
                -- Dashed pattern: skip some segments
                local segPhase = (i + math.floor(rotation * segs)) % segs
                if segPhase < dashLen then
                    local a1 = (i / segs) * math.pi * 2 + rotation
                    local a2 = ((i + 1) / segs) * math.pi * 2 + rotation

                    local x1 = cx + math.cos(a1) * r
                    local y1 = cy + math.sin(a1) * r
                    local x2 = cx + math.cos(a2) * r
                    local y2 = cy + math.sin(a2) * r

                    -- Edge fade
                    local distFromEdge = math.min(
                        math.min(x1 - navW, w - x1),
                        math.min(y1, h - y1)
                    )
                    local fade = math.Clamp(distFromEdge / 80, 0, 1)
                    local a = baseAlpha * fade

                    if a > 0.5 then
                        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, a)
                        surface.DrawLine(x1, y1, x2, y2)
                    end
                end
            end

            -- Small tick marks on outer rings
            if ring.r > math.min(w, h) * 0.3 then
                local tickCount = 12
                for ti = 0, tickCount - 1 do
                    local ta = (ti / tickCount) * math.pi * 2 + rotation * 2
                    local tx1 = cx + math.cos(ta) * (r - 4)
                    local ty1 = cy + math.sin(ta) * (r - 4)
                    local tx2 = cx + math.cos(ta) * (r + 4)
                    local ty2 = cy + math.sin(ta) * (r + 4)

                    local distFromEdge = math.min(
                        math.min(tx1 - navW, w - tx1),
                        math.min(ty1, h - ty1)
                    )
                    local fade = math.Clamp(distFromEdge / 80, 0, 1)

                    if fade > 0.05 then
                        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, baseAlpha * fade * 0.7)
                        surface.DrawLine(tx1, ty1, tx2, ty2)
                    end
                end
            end
        end
    end

    D:EndStencil()

    -- ═══════════════════════════════════════════
    -- 4. MULTI-LAYER GLOWING BORDER
    -- ═══════════════════════════════════════════
    if self.OpenFrac > 0.4 then
        local glowIntensity = (self.OpenFrac - 0.4) / 0.6
        local pulse = 0.7 + math.sin(time * 1.5) * 0.3

        -- Purple glow layers
        D:GlowBorder(0, 0, w, h, 0, T.Accent, 4, glowIntensity * pulse)

        -- Gold accent glow (subtler, offset phase)
        local goldPulse = 0.5 + math.sin(time * 1.5 + math.pi) * 0.5
        D:GlowBorder(0, 0, w, h, 0, T.AccentGold, 2, glowIntensity * goldPulse * 0.3)

        -- Inner frame border (crisp, full edges)
        local borderAlpha = glowIntensity * 80
        local borderColor = ColorAlpha(T.Accent, borderAlpha)

        surface.SetDrawColor(borderColor)
        -- Top & bottom
        surface.DrawRect(0, 0, w, 1)
        surface.DrawRect(0, h - 1, w, 1)
        -- Left & right
        surface.DrawRect(0, 0, 1, h)
        surface.DrawRect(w - 1, 0, 1, h)
    end

    -- ═══════════════════════════════════════════
    -- 5. CORNER DIAMOND ORNAMENTS
    -- ═══════════════════════════════════════════
    if self.OpenFrac > 0.6 then
        local ornAlpha = (self.OpenFrac - 0.6) / 0.4
        local ornSize = 6
        local ornInset = 18
        local ornPulse = ornAlpha * (0.8 + math.sin(time * 2) * 0.2)
        local ornColor = ColorAlpha(T.AccentGold, ornPulse * 180)

        -- Four corners
        D:Diamond(ornInset, ornInset, ornSize, ornSize, ornColor)
        D:Diamond(w - ornInset, ornInset, ornSize, ornSize, ornColor)
        D:Diamond(ornInset, h - ornInset, ornSize, ornSize, ornColor)
        D:Diamond(w - ornInset, h - ornInset, ornSize, ornSize, ornColor)

        -- Subtle diamond outlines (larger, behind)
        local outlineColor = ColorAlpha(T.Accent, ornPulse * 60)
        D:DiamondOutline(ornInset, ornInset, ornSize * 2, ornSize * 2, outlineColor, 1)
        D:DiamondOutline(w - ornInset, ornInset, ornSize * 2, ornSize * 2, outlineColor, 1)
        D:DiamondOutline(ornInset, h - ornInset, ornSize * 2, ornSize * 2, outlineColor, 1)
        D:DiamondOutline(w - ornInset, h - ornInset, ornSize * 2, ornSize * 2, outlineColor, 1)
    end

    -- ═══════════════════════════════════════════
    -- 6. CURSED ENERGY FLOATING PARTICLES
    -- ═══════════════════════════════════════════
    if self.OpenFrac > 0.5 and self.Particles then
        D:DrawParticles(self.Particles, 0, 0, w, h, T.Accent)
    end
end

-- Retrait de OnKeyCodePressed qui bloquait le F4 natif

vgui.Register("OpiumUI_Frame", PANEL, "DFrame")




