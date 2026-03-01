--[[
    Opium's UI - Character Panel
    3D character viewer with rotation and cosmetics
]]

-- Load the provided JJK border material
local JJK_BORDER = Material("opium_ui/JJK_border2_white.png", "noclamp smooth")

local PANEL = {}

function PANEL:Init()
    self.T = OPIUM_UI.Theme

    -- Title
    self.Title = vgui.Create("DLabel", self)
    self.Title:SetText("Vue 3D")
    self.Title:SetFont("OpiumUI_SubHeader")
    self.Title:SetTextColor(self.T.AccentGold)
    self.Title:Dock(TOP)
    self.Title:DockMargin(10, 5, 10, 5)
    self.Title:SetTall(30)

    -- Main layout: model on left, options on right
    self.ContentArea = vgui.Create("DPanel", self)
    self.ContentArea:Dock(FILL)
    self.ContentArea:DockMargin(10, 0, 10, 10)
    self.ContentArea.Paint = function() end

    -- 3D Model Panel
    self.ModelPanel = vgui.Create("DModelPanel", self.ContentArea)
    self.ModelPanel:Dock(LEFT)
    self.ModelPanel:DockMargin(0, 0, 0, 0)
    self.ModelPanel:SetFOV(OPIUM_UI.Config.Character.CameraFOV or 40)
    self.ModelPanel:SetModel(LocalPlayer():GetModel())
    self.ModelPanel:SetAnimated(true)

    -- Copy current player skin and bodygroups to the preview model
    local ent = self.ModelPanel:GetEntity()
    if IsValid(ent) and IsValid(LocalPlayer()) then
        ent:SetSkin(LocalPlayer():GetSkin() or 0)
        for i = 0, ent:GetNumBodyGroups() - 1 do
            ent:SetBodygroup(i, LocalPlayer():GetBodygroup(i) or 0)
        end
    end
    
    -- Improve lighting for cinematic look
    self.ModelPanel:SetAmbientLight(Color(30, 20, 50))
    self.ModelPanel:SetDirectionalLight(BOX_TOP, Color(220, 200, 255))
    self.ModelPanel:SetDirectionalLight(BOX_FRONT, Color(100, 80, 200))

    self.ModelPanel.LayoutEntity = function(pnl, ent)
        if OPIUM_UI.Config.Character.AllowRotation then
            ent:SetAngles(Angle(0, pnl.LastAngle or 0, 0))
        end
        pnl:RunAnimation()
    end

    -- Allow rotation with mouse drag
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

    -- Save the default paint method which handles the 3D rendering
    local oldPaint = self.ModelPanel.Paint

    -- JJK Masterclass Background for Model
    self.ModelPanel.Paint = function(pnl, w, h)
        local T = self.T
        local time = CurTime()

        -- Base void background (Slightly narrower and much more transparent)
        local bgW = w * 0.85
        local bgX = (w - bgW) / 2
        draw.RoundedBox(16, bgX, 10, bgW, h - 20, Color(10, 6, 18, 140))

        local cx, cy = w / 2, h * 0.85

        -- Domain / Incantation Circle beneath feet (Perspective projection fake)
        -- Reduced size to avoid clipping on the sides
        local ovalW = w * 0.35
        local ovalH = h * 0.08

        -- Aura rings
        draw.NoTexture()
        for i = 1, 3 do
            local ringScale = 1 + math.sin(time * 2 + i) * 0.1
            local rw = ovalW * (0.8 + i * 0.1) * ringScale
            local rh = ovalH * (0.8 + i * 0.1) * ringScale
            
            local alpha = (80 - i * 20) + math.sin(time * 3) * 15
            
            surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, alpha)
            
            -- Draw a simple perspective ellipse
            local segments = 32
            local poly = {}
            for s = 0, segments do
                local a = math.rad((s / segments) * 360)
                table.insert(poly, {
                    x = cx + math.cos(a) * rw,
                    y = cy + math.sin(a) * rh
                })
            end
            surface.DrawPoly(poly)
            
            -- Ring outline
            surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, alpha * 1.5)
            for s = 1, #poly do
                local p1 = poly[s]
                local p2 = poly[(s % #poly) + 1]
                surface.DrawLine(p1.x, p1.y, p2.x, p2.y)
            end
        end

        -- Cursed energy rising (particles)
        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 100)
        for i = 1, 8 do
            local px = cx + (math.cos(i * 123) * ovalW * 0.7)
            local pyOffset = (time * 40 + i * 37) % (h * 0.5)
            local py = cy - pyOffset
            local pAlpha = 100 * (1 - (pyOffset / (h * 0.5)))
            
            surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, pAlpha)
            surface.DrawRect(px, py, 2, math.random(4, 10))
        end

        -- IMPORTANT: Call the default DModelPanel paint to render the actual 3D character entity over the background
        oldPaint(pnl, w, h)
    end

    -- The new dynamic separator panel
    self.Separator = vgui.Create("DPanel", self.ContentArea)
    self.Separator:Dock(LEFT)
    self.Separator:SetWide(60) -- A bit wider to accommodate rotation
    self.Separator.Paint = function(pnl, w, h)
        local time = CurTime()
        local alpha = 200 + math.sin(time*2)*55
        
        -- Use white so the original texture color ("JJK_border2_white") is preserved
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(JJK_BORDER)
        
        local cx, cy = w / 2, h / 2
        
        -- Make the bar vertically larger, e.g., 80% of the total height
        local barHeight = h * 0.8
        
        -- Draw rotated. The texture will be stretched to 'barHeight' width and 'w' height before rotation.
        surface.DrawTexturedRectRotated(cx, cy, barHeight, w, 90)
    end

    -- Cosmetics panel (right side)
    self.CosmeticsPanel = vgui.Create("OpiumUI_Cosmetics", self.ContentArea)
    self.CosmeticsPanel:Dock(FILL)
    self.CosmeticsPanel:SetModelPanel(self.ModelPanel)
end

function PANEL:PerformLayout(w, h)
    local modelW = math.max(w * 0.45, 300)
    self.ModelPanel:SetWide(modelW)
end

function PANEL:Paint(w, h)
    -- Transparent
end

vgui.Register("OpiumUI_CharacterPanel", PANEL, "DPanel")
