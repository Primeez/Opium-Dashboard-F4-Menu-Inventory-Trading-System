local JJK_BORDER = Material("opium_ui/JJK_border2_white.png", "noclamp smooth")

local PANEL = {}

function PANEL:Init()
    self.T = OPIUM_UI.Theme

    self.Title = vgui.Create("DLabel", self)
    self.Title:SetText(OPIUM_UI:Lang("char_3d_view"))
    self.Title:SetFont("OpiumUI_SubHeader")
    self.Title:SetTextColor(color_white)
    self.Title:Dock(TOP)
    self.Title:DockMargin(10, 5, 10, 5)
    self.Title:SetTall(30)

    self.ContentArea = vgui.Create("DPanel", self)
    self.ContentArea:Dock(FILL)
    self.ContentArea:DockMargin(10, 0, 10, 10)
    self.ContentArea.Paint = function() end

    self.ModelPanel = vgui.Create("DModelPanel", self.ContentArea)
    self.ModelPanel:Dock(LEFT)
    self.ModelPanel:DockMargin(0, 0, 0, 0)
    self.ModelPanel:SetFOV(OPIUM_UI.Config.Character.CameraFOV or 40)
    self.ModelPanel:SetModel(LocalPlayer():GetModel())
    self.ModelPanel:SetAnimated(true)

    local ent = self.ModelPanel:GetEntity()
    if IsValid(ent) and IsValid(LocalPlayer()) then
        ent:SetSkin(LocalPlayer():GetSkin() or 0)
        for i = 0, ent:GetNumBodyGroups() - 1 do
            ent:SetBodygroup(i, LocalPlayer():GetBodygroup(i) or 0)
        end
    end
    
    self.ModelPanel:SetAmbientLight(Color(30, 20, 50))
    self.ModelPanel:SetDirectionalLight(BOX_TOP, Color(220, 200, 255))
    self.ModelPanel:SetDirectionalLight(BOX_FRONT, Color(100, 80, 200))

    self.ModelPanel.LayoutEntity = function(pnl, ent)
        if OPIUM_UI.Config.Character.AllowRotation then
            ent:SetAngles(Angle(0, pnl.LastAngle or 0, 0))
        end
        pnl:RunAnimation()
    end

    self.ModelPanel.LastAngle = 0
    self.ModelPanel.Dragging = false
    self.ModelPanel.DragStartX = 0

    self.ModelPanel.OnMousePressed = function(pnl, keyCode)
        if keyCode == MOUSE_LEFT then
            pnl.Dragging = true
            pnl.DragStartX = gui.MouseX()
        end
    end

    self.ModelPanel.OnMouseReleased = function(pnl, keyCode)
        if keyCode == MOUSE_LEFT then
            pnl.Dragging = false
        end
    end

    self.ModelPanel.Think = function(pnl)
        if pnl.Dragging then
            local mx = gui.MouseX()
            local diff = mx - pnl.DragStartX
            pnl.LastAngle = (pnl.LastAngle or 0) + diff * 0.5
            pnl.DragStartX = mx
        end
    end

    local oldPaint = self.ModelPanel.Paint

    self.ModelPanel.Paint = function(pnl, w, h)
        local T = self.T
        local time = CurTime()

        local cx, cy = w / 2, h * 0.85

        draw.NoTexture()
        local pulse = 0.8 + math.sin(time * 2) * 0.2
        local glowW, glowH = w * 0.4, h * 0.08
        
        local glowMat = Material("sprites/light_glow02_add", "smooth")
        local glowAlpha = 40 * pulse
        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, glowAlpha)
        surface.SetMaterial(glowMat)
        surface.DrawTexturedRect(cx - glowW, cy - glowH, glowW * 2, glowH * 2)

        local ovalW = w * 0.35
        local ovalH = h * 0.06
        
        local segments = 64
        local tOffset = time * 0.2
        for s = 0, segments - 1 do
            if s % 2 == 0 then
                local a1 = math.rad((s / segments) * 360 + tOffset * 360)
                local a2 = math.rad(((s + 0.6) / segments) * 360 + tOffset * 360)
                local p1x, p1y = cx + math.cos(a1) * ovalW, cy + math.sin(a1) * ovalH
                local p2x, p2y = cx + math.cos(a2) * ovalW, cy + math.sin(a2) * ovalH
                
                local depth1 = math.sin(a1)
                local depth2 = math.sin(a2)
                local depthAlpha = 150 + ((depth1 + depth2) / 2) * 105 
                
                surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, depthAlpha * 0.8)
                surface.DrawLine(p1x, p1y, p2x, p2y)
                
                surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, depthAlpha * 0.3)
                surface.DrawLine(p1x, p1y + 1, p2x, p2y + 1)
            end
        end

        local innerW, innerH = ovalW * 0.8, ovalH * 0.8
        for s = 0, segments - 1 do
            local a1 = math.rad((s / segments) * 360 - tOffset * 180)
            local a2 = math.rad(((s + 1) / segments) * 360 - tOffset * 180)
            local p1x, p1y = cx + math.cos(a1) * innerW, cy + math.sin(a1) * innerH
            local p2x, p2y = cx + math.cos(a2) * innerW, cy + math.sin(a2) * innerH
            
            local depth = math.sin((a1 + a2) / 2)
            local depthAlpha = 150 + depth * 105
            
            surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, depthAlpha * 0.8)
            surface.DrawLine(p1x, p1y, p2x, p2y)
        end
        
        local centerW, centerH = ovalW * 0.5, ovalH * 0.5
        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 20 * pulse)
        
        if not pnl.CenterGlowPoly or pnl.OldCX ~= cx or pnl.OldCY ~= cy then
            pnl.OldCX, pnl.OldCY = cx, cy
            pnl.CenterGlowPoly = {}
            for s = 0, 32 do
                local a = math.rad((s / 32) * 360)
                table.insert(pnl.CenterGlowPoly, {
                    x = cx + math.cos(a) * centerW,
                    y = cy + math.sin(a) * centerH
                })
            end
        end
        surface.DrawPoly(pnl.CenterGlowPoly)

        for i = 1, 10 do
            local offsetAngle = i * 36 + time * 15
            local rad = ovalW * 0.85
            local radH = ovalH * 0.85
            local px = cx + math.cos(math.rad(offsetAngle)) * rad
            
            local pyOffset = (time * 40 + i * 20) % (h * 0.6)
            local py = cy + math.sin(math.rad(offsetAngle)) * radH - pyOffset
            
            local pAlpha = 150 * (1 - (pyOffset / (h * 0.6)))
            local size = 1 + (i % 2)
            
            surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, pAlpha)
            surface.DrawRect(px, py, size, size * 2)
        end

        oldPaint(pnl, w, h)
    end

    self.Separator = vgui.Create("DPanel", self.ContentArea)
    self.Separator:Dock(LEFT)
    self.Separator:SetWide(30)
    self.Separator.Paint = function(pnl, w, h)
        local T = OPIUM_UI.Theme
        
        local cx = w / 2
        local lineH = h * 0.85
        local startY = (h - lineH) / 2
        
        local alpha = 120
        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, alpha)
        surface.DrawRect(cx - 1, startY, 2, lineH)
        
        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, alpha * 0.5)
        surface.DrawRect(cx - 2, startY + lineH * 0.1, 4, lineH * 0.8)
        
        OPIUM_UI.Draw:Diamond(cx, h / 2, 4, 6, ColorAlpha(T.AccentGold, 220))
    end

    self.CosmeticsPanel = vgui.Create("OpiumUI_Cosmetics", self.ContentArea)
    self.CosmeticsPanel:Dock(FILL)
    self.CosmeticsPanel:SetModelPanel(self.ModelPanel)
end

function PANEL:PerformLayout(w, h)
    local modelW = math.max(w * 0.45, 300)
    self.ModelPanel:SetWide(modelW)
end

function PANEL:Paint(w, h)
    
end

vgui.Register("OpiumUI_CharacterPanel", PANEL, "DPanel")
