local PANEL = {}

local bgJJKMat = Material("opium_ui/bg_opium_ui.png", "noclamp smooth")
local _frameGlowMat = Material("sprites/light_glow02_add", "smooth")

local _frameDimCol = Color(0, 0, 0, 0)
local _frameGradTop = Color(18, 8, 35, 255)
local _frameGradBot = Color(5, 2, 12, 255)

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

    self.OpenFrac = 1

    self.Particles = OPIUM_UI.Draw:InitParticles(6)

    self.Navbar = vgui.Create("OpiumUI_Navbar", self)
    self.Navbar:Dock(LEFT)
    
    local navW = math.Clamp(menuW * 0.2, 180, 240)
    self.Navbar:SetWide(navW)

    self.ContentArea = vgui.Create("DPanel", self)
    self.ContentArea:Dock(FILL)
    self.ContentArea:DockMargin(0, 0, 0, 0)
    self.ContentArea.Paint = function() end

    self:SetupTabs()

    self:Center()
    self:MakePopup()
    self:SetKeyboardInputEnabled(true) 
    
    self.NextThinkTime = CurTime()
    self.Think = function(pnl)
        if CurTime() < pnl.NextThinkTime then return end
        pnl.NextThinkTime = CurTime() + 0.1
        
    end
end

function PANEL:SetupTabs()
    local cfg = OPIUM_UI.Config.Modules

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
        self.Navbar:AddTab("gacha", OPIUM_UI:Lang("tab_gacha"), nil, gachaPanel)
    end
    
    if cfg.Trade then
        local tradePanel = vgui.Create("OpiumUI_TradeTab", self.ContentArea)
        tradePanel:Dock(FILL)
        tradePanel:DockMargin(10, 10, 10, 10)
        self.Navbar:AddTab("trade", OPIUM_UI:Lang("tab_trade"), nil, tradePanel)
    end

    if cfg.Settings ~= false then 
        local settingsPanel = vgui.Create("OpiumUI_SettingsPanel", self.ContentArea)
        settingsPanel:Dock(FILL)
        settingsPanel:DockMargin(10, 10, 10, 10)
        self.Navbar:AddTab("settings", OPIUM_UI:Lang("tab_settings"), nil, settingsPanel)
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
        
        if IsValid(OPIUM_UI.TradeMenu) then return end
        
        self:AnimClose()
    end
end

function PANEL:Paint(w, h)
    local T = self.T
    local D = OPIUM_UI.Draw
    local time = CurTime()
    local alpha = self.OpenFrac * 255

    _frameDimCol.a = alpha * 0.5
    draw.RoundedBox(0, -ScrW(), -ScrH(), ScrW() * 3, ScrH() * 3, _frameDimCol)

    D:BeginStencil(0, 0, 0, w, h)

    local pulseShift = math.sin(time * 0.4) * 4
    _frameGradTop.r = 18 + pulseShift; _frameGradTop.b = 35 + pulseShift; _frameGradTop.a = alpha
    _frameGradBot.a = alpha
    D:GradientV(0, 0, w, h, _frameGradTop, _frameGradBot)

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

        local glowMat = _frameGlowMat
        local finalAlpha = auraAlpha * 4 
        if finalAlpha > 1 then
            surface.SetMaterial(glowMat)
            surface.SetDrawColor(aura.color.r, aura.color.g, aura.color.b, finalAlpha)
            local diam = aura.size * 2
            surface.DrawTexturedRect(ax - aura.size, ay - aura.size, diam, diam)
        end
    end

    if self.OpenFrac > 0.2 and not bgJJKMat:IsError() then
        local navW = 240
        local bgAlpha = self.OpenFrac * 1
        surface.SetDrawColor(255, 255, 255, bgAlpha)
        surface.SetMaterial(bgJJKMat)
        surface.DrawTexturedRect(navW, 0, w - navW, h)
    end

        if not self.VoidRingCache or self.OldW ~= w or self.OldH ~= h then
            self.OldW, self.OldH = w, h
            self.VoidRingCache = {
                { r = math.min(w, h) * 0.12, segs = 64, speed =  0.15, dash = 1.0 },
                { r = math.min(w, h) * 0.22, segs = 80, speed = -0.10, dash = 0.6 },
                { r = math.min(w, h) * 0.33, segs = 96, speed =  0.07, dash = 0.5 },
                { r = math.min(w, h) * 0.44, segs = 112, speed = -0.05, dash = 0.4 },
                { r = math.min(w, h) * 0.56, segs = 128, speed =  0.03, dash = 0.35 },
            }
            
            for _, ring in ipairs(self.VoidRingCache) do
                ring.dashLen = math.floor(ring.segs * ring.dash)
                ring.points = {}
                for i = 0, ring.segs - 1 do
                    local a1 = (i / ring.segs) * math.pi * 2
                    local a2 = ((i + 1) / ring.segs) * math.pi * 2
                    ring.points[i] = {
                        c1 = math.cos(a1), s1 = math.sin(a1),
                        c2 = math.cos(a2), s2 = math.sin(a2)
                    }
                end
                
                ring.ticks = {}
                if ring.r > math.min(w, h) * 0.3 then
                    for ti = 0, 11 do
                        local ta = (ti / 12) * math.pi * 2
                        ring.ticks[ti] = { c = math.cos(ta), s = math.sin(ta) }
                    end
                end
            end
        end

        local navW = 240
        local cx = navW + (w - navW) / 2
        local cy = h / 2
        local baseAlpha = self.OpenFrac * 18

        for _, ring in ipairs(self.VoidRingCache) do
            local r = ring.r
            local segs = ring.segs
            local rotation = time * ring.speed
            local dashLen = ring.dashLen
            
            local cRot = math.cos(rotation)
            local sRot = math.sin(rotation)
            local phaseShift = math.floor(rotation * segs)

            for i = 0, segs - 1 do
                
                local segPhase = (i + phaseShift) % segs
                if segPhase < dashLen then
                    local pt = ring.points[i]
                    
                    local rx1 = pt.c1 * cRot - pt.s1 * sRot
                    local ry1 = pt.s1 * cRot + pt.c1 * sRot
                    local rx2 = pt.c2 * cRot - pt.s2 * sRot
                    local ry2 = pt.s2 * cRot + pt.c2 * sRot

                    local x1 = cx + rx1 * r
                    local y1 = cy + ry1 * r
                    local x2 = cx + rx2 * r
                    local y2 = cy + ry2 * r

                    local distX = x1 - navW
                    if w - x1 < distX then distX = w - x1 end
                    local distY = y1
                    if h - y1 < distY then distY = h - y1 end
                    
                    local minEdge = distX < distY and distX or distY
                    local fade = minEdge / 80
                    if fade > 1 then fade = 1 elseif fade < 0 then fade = 0 end

                    local a = baseAlpha * fade
                    if a > 0.5 then
                        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, a)
                        surface.DrawLine(x1, y1, x2, y2)
                    end
                end
            end

            if #ring.ticks > 0 then
                local tRot = rotation * 2
                local ctRot = math.cos(tRot)
                local stRot = math.sin(tRot)
                
                local rInner = r - 4
                local rOuter = r + 4
                
                for ti = 0, 11 do
                    local pt = ring.ticks[ti]
                    local rx1 = pt.c * ctRot - pt.s * stRot
                    local ry1 = pt.s * ctRot + pt.c * stRot
                    
                    local tx1 = cx + rx1 * rInner
                    local ty1 = cy + ry1 * rInner
                    local tx2 = cx + rx1 * rOuter
                    local ty2 = cy + ry1 * rOuter

                    local distX = tx1 - navW
                    if w - tx1 < distX then distX = w - tx1 end
                    local distY = ty1
                    if h - ty1 < distY then distY = h - ty1 end
                    
                    local minEdge = distX < distY and distX or distY
                    local fade = minEdge / 80
                    if fade > 1 then fade = 1 elseif fade < 0 then fade = 0 end

                    if fade > 0.05 then
                        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, baseAlpha * fade * 0.7)
                        surface.DrawLine(tx1, ty1, tx2, ty2)
                    end
                end
            end
        end

    D:EndStencil()

    if self.OpenFrac > 0.4 then
        local glowIntensity = (self.OpenFrac - 0.4) / 0.6
        local pulse = 0.7 + math.sin(time * 1.5) * 0.3

        D:GlowBorder(0, 0, w, h, 0, T.Accent, 4, glowIntensity * pulse)

        local goldPulse = 0.5 + math.sin(time * 1.5 + math.pi) * 0.5
        D:GlowBorder(0, 0, w, h, 0, T.AccentGold, 2, glowIntensity * goldPulse * 0.3)

        local borderAlpha = glowIntensity * 80
        local borderColor = ColorAlpha(T.Accent, borderAlpha)

        surface.SetDrawColor(borderColor)
        
        surface.DrawRect(0, 0, w, 1)
        surface.DrawRect(0, h - 1, w, 1)
        
        surface.DrawRect(0, 0, 1, h)
        surface.DrawRect(w - 1, 0, 1, h)
    end

    if self.OpenFrac > 0.6 then
        local ornAlpha = (self.OpenFrac - 0.6) / 0.4
        local ornSize = 6
        local ornInset = 18
        local ornPulse = ornAlpha * (0.8 + math.sin(time * 2) * 0.2)
        local ornColor = ColorAlpha(T.AccentGold, ornPulse * 180)

        D:Diamond(ornInset, ornInset, ornSize, ornSize, ornColor)
        D:Diamond(w - ornInset, ornInset, ornSize, ornSize, ornColor)
        D:Diamond(ornInset, h - ornInset, ornSize, ornSize, ornColor)
        D:Diamond(w - ornInset, h - ornInset, ornSize, ornSize, ornColor)

        local outlineColor = ColorAlpha(T.Accent, ornPulse * 60)
        D:DiamondOutline(ornInset, ornInset, ornSize * 2, ornSize * 2, outlineColor, 1)
        D:DiamondOutline(w - ornInset, ornInset, ornSize * 2, ornSize * 2, outlineColor, 1)
        D:DiamondOutline(ornInset, h - ornInset, ornSize * 2, ornSize * 2, outlineColor, 1)
        D:DiamondOutline(w - ornInset, h - ornInset, ornSize * 2, ornSize * 2, outlineColor, 1)
    end

    if self.OpenFrac > 0.5 and self.Particles then
        D:DrawParticles(self.Particles, 0, 0, w, h, T.Accent)
    end
end

vgui.Register("OpiumUI_Frame", PANEL, "DFrame")
