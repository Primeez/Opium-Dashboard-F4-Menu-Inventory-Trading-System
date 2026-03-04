--[[
    Opium's UI - Settings Panel
    Controls local preferences, such as enabling/disabling the Opium HUD.
]]

local PANEL = {}

-- Create a local ConVar to store the preference across sessions
CreateClientConVar("opium_hud_enabled", "1", true, false, "Activer ou désactiver le HUD Opium")

function PANEL:Init()
    self.T = OPIUM_UI.Theme

    -- Title
    self.Title = vgui.Create("DLabel", self)
    self.Title:SetText("PARAMÈTRES")
    self.Title:SetFont("OpiumUI_Header")
    self.Title:SetTextColor(self.T.Text)
    self.Title:Dock(TOP)
    self.Title:DockMargin(10, 10, 10, 10)
    self.Title:SetTall(30)

    -- Scroll Area
    self.Scroll = vgui.Create("OpiumUI_ScrollPanel", self)
    self.Scroll:Dock(FILL)
    self.Scroll:DockMargin(10, 0, 10, 10)

    -- HUD Settings Section
    self:AddCategoryTitle("Interface (HUD)")

    -- HUD Toggle Button
    local isHudEnabled = GetConVar("opium_hud_enabled"):GetBool()
    self:AddToggleOption("Activer le HUD personnalisé", "Activer l'affichage du HUD personnalisé sur votre écran.", isHudEnabled, function(val)
        RunConsoleCommand("opium_hud_enabled", val and "1" or "0")
        if DarkRP and DarkRP.notify then
            DarkRP.notify(LocalPlayer(), 0, 3, "HUD " .. (val and "Activé" or "Désactivé") .. ".")
        end
    end)
    
    -- Theme Selection Settings Section
    self:AddCategoryTitle("Personnalisation Visuelle")
    
    local currentTheme = GetConVar("opium_theme"):GetString()
    self:AddThemeSelector("Thème du Menu", "Choisissez l'ambiance visuelle de votre interface.", currentTheme)
    
    -- Font Selection Section
    self:AddCategoryTitle("Police d'écriture")
    self:AddFontSelector()
    
    -- Admin Section (only for admins)
    local ply = LocalPlayer()
    if IsValid(ply) and (ply:IsSuperAdmin() or ply:IsAdmin()) then
        self:AddCategoryTitle("Administration")
        
        local adminBtn = vgui.Create("DButton", self.Scroll)
        adminBtn:Dock(TOP)
        adminBtn:SetTall(50)
        adminBtn:DockMargin(0, 0, 0, 10)
        adminBtn:SetText("")
        adminBtn.HoverFrac = 0
        adminBtn.Paint = function(btn, w, h)
            local T = self.T
            btn.HoverFrac = OPIUM_UI.Anim:SmoothLerp(btn.HoverFrac, btn:IsHovered() and 1 or 0, 12)
            local hf = btn.HoverFrac
            
            draw.RoundedBox(6, 0, 0, w, h, Color(25, 12, 12, 200 + hf * 55))
            surface.SetDrawColor(T.Danger.r, T.Danger.g, T.Danger.b, 40 + hf * 120)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            
            -- Left icon bar
            draw.RoundedBoxEx(6, 0, 0, 6, h, ColorAlpha(T.Danger, 150 + hf * 105), true, false, true, false)
            
            T:DrawTextShadow("⚙ Ouvrir le panneau d'administration", "OpiumUI_Body", 20, h/2, ColorAlpha(T.Danger, 180 + hf * 75), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        adminBtn.DoClick = function()
            surface.PlaySound("button_click_opium.wav")
            -- Create admin panel as popup
            if IsValid(OPIUM_UI.AdminPopup) then
                OPIUM_UI.AdminPopup:Remove()
            end
            
            local popup = vgui.Create("DFrame")
            popup:SetSize(math.max(1200, ScrW() * 0.75), math.max(800, ScrH() * 0.75))
            popup:Center()
            popup:SetTitle("")
            popup:SetDraggable(true)
            popup:ShowCloseButton(false)
            popup:MakePopup()
            popup.Paint = function(pnl, w, h)
                local T = OPIUM_UI.Theme
                local time = CurTime()

                -- Base
                draw.RoundedBox(0, 0, 0, w, h, Color(T.Background.r, T.Background.g, T.Background.b, 252))

                -- Gradient overlay (left to right, accent tinted)
                local gradMat = Material("gui/gradient")
                surface.SetMaterial(gradMat)
                surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 8)
                surface.DrawTexturedRect(0, 0, w, h)

                -- Top glass
                draw.RoundedBoxEx(0, 0, 0, w, h * 0.20,
                    Color(T.Surface.r, T.Surface.g, T.Surface.b, 20), true, true, false, false)

                -- Subtle animated pattern dots in background
                for i = 1, 12 do
                    local px = (math.sin(time * 0.3 + i * 1.7) * 0.5 + 0.5) * w
                    local py = (math.cos(time * 0.2 + i * 2.3) * 0.5 + 0.5) * h
                    draw.RoundedBox(1, px, py, 2, 2, Color(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 8))
                end

                -- Corner accent bars
                local bl = 30
                surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 40)
                surface.DrawRect(0, 0, bl, 1) surface.DrawRect(0, 0, 1, bl)
                surface.DrawRect(w - bl, 0, bl, 1) surface.DrawRect(w - 1, 0, 1, bl)
                surface.DrawRect(0, h - 1, bl, 1) surface.DrawRect(0, h - bl, 1, bl)
                surface.DrawRect(w - bl, h - 1, bl, 1) surface.DrawRect(w - 1, h - bl, 1, bl)

                -- Border
                surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 25)
                surface.DrawOutlinedRect(0, 0, w, h, 1)

                T:DrawTextShadow("ADMINISTRATION", "OpiumUI_Header", w/2, 30, T.AccentGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            
            -- Hide main menu while admin panel is open
            if IsValid(OPIUM_UI.Menu) then
                OPIUM_UI.Menu:SetVisible(false)
            end
            
            popup.OnRemove = function(pnl)
                if IsValid(OPIUM_UI.Menu) then
                    OPIUM_UI.Menu:SetVisible(true)
                end
            end
            
            popup.OnKeyCodePressed = function(pnl, code)
                if code == KEY_ESCAPE then
                    pnl:Remove()
                    gui.HideGameUI()
                end
            end
            
            -- Custom close button
            local closeBtn = vgui.Create("DButton", popup)
            closeBtn:SetSize(32, 32)
            closeBtn:SetPos(popup:GetWide() - 42, 8)
            closeBtn:SetText("")
            closeBtn.HoverFrac = 0
            closeBtn.Paint = function(pnl, w, h)
                local T = OPIUM_UI.Theme
                pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 12)
                local hf = pnl.HoverFrac
                draw.RoundedBox(0, 0, 0, w, h, Color(T.Surface.r, T.Surface.g, T.Surface.b, 150 + hf * 100))
                local col = Color(200 + hf * 55, 80 - hf * 40, 80 - hf * 40, 180 + hf * 75)
                local cx, cy = w/2, h/2
                local s = 8
                surface.SetDrawColor(col)
                surface.DrawLine(cx - s, cy - s, cx + s, cy + s)
                surface.DrawLine(cx + s, cy - s, cx - s, cy + s)
                surface.DrawLine(cx - s + 1, cy - s, cx + s + 1, cy + s)
                surface.DrawLine(cx + s + 1, cy - s, cx - s + 1, cy + s)
            end
            closeBtn.DoClick = function() popup:Remove() end
            
            local adminContent = vgui.Create("OpiumUI_AdminPanel", popup)
            adminContent:Dock(FILL)
            adminContent:DockMargin(10, 40, 10, 10)
            
            OPIUM_UI.AdminPopup = popup
        end
    end
end

function PANEL:AddCategoryTitle(text)
    local lbl = vgui.Create("DLabel", self.Scroll)
    lbl:SetText(string.upper(text))
    lbl:SetFont("OpiumUI_SubHeader")
    lbl:SetTextColor(self.T.AccentGold)
    lbl:Dock(TOP)
    lbl:DockMargin(0, 10, 0, 10)
    lbl:SetTall(25)
    
    local line = vgui.Create("DPanel", self.Scroll)
    line:Dock(TOP)
    line:SetTall(1)
    line:DockMargin(0, 0, 0, 15)
    line.Paint = function(pnl, w, h)
        surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 100)
        surface.DrawRect(0, 0, w, h)
    end
end

function PANEL:AddToggleOption(title, desc, defaultVal, onChange)
    local container = vgui.Create("DPanel", self.Scroll)
    container:Dock(TOP)
    container:SetTall(60)
    container:DockMargin(0, 0, 0, 10)
    container.Paint = function(pnl, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Color(15, 12, 25, 180))
    end

    local textLayout = vgui.Create("DPanel", container)
    textLayout:Dock(FILL)
    textLayout:DockMargin(15, 10, 10, 10)
    textLayout.Paint = function() end

    local titleLbl = vgui.Create("DLabel", textLayout)
    titleLbl:SetText(title)
    titleLbl:SetFont("OpiumUI_Body")
    titleLbl:SetTextColor(self.T.Text)
    titleLbl:Dock(TOP)
    titleLbl:SetTall(20)

    local descLbl = vgui.Create("DLabel", textLayout)
    descLbl:SetText(desc)
    descLbl:SetFont("OpiumUI_Small")
    descLbl:SetTextColor(self.T.TextDim)
    descLbl:Dock(TOP)
    descLbl:SetTall(20)

    -- Custom Toggle Checkbox
    local toggleBtn = vgui.Create("DButton", container)
    toggleBtn:Dock(RIGHT)
    toggleBtn:SetWide(60)
    toggleBtn:DockMargin(10, 15, 15, 15)
    toggleBtn:SetText("")
    toggleBtn.IsOn = defaultVal
    toggleBtn.AnimFrac = defaultVal and 1 or 0
    toggleBtn.DoClick = function(pnl)
        pnl.IsOn = not pnl.IsOn
        surface.PlaySound("button_click_opium.wav")
        if onChange then onChange(pnl.IsOn) end
    end
    toggleBtn.Paint = function(pnl, w, h)
        pnl.AnimFrac = OPIUM_UI.Anim:SmoothLerp(pnl.AnimFrac, pnl.IsOn and 1 or 0, 15)
        
        -- Background track (Anti-aliased)
        local trackCol = self.T:LerpColor(pnl.AnimFrac, Color(30, 20, 30), self.T.Accent)
        local rad = h / 2
        OPIUM_UI.Draw:Circle(rad, rad, rad, trackCol, 32)
        OPIUM_UI.Draw:Circle(w - rad, rad, rad, trackCol, 32)
        surface.SetDrawColor(trackCol)
        surface.DrawRect(rad, 0, w - rad * 2, h)

        -- Knob (Anti-aliased)
        local knobM = 4
        local knobS = h - knobM * 2
        local knobR = knobS / 2
        local knobX = knobM + knobR + (w - knobS - knobM * 2) * pnl.AnimFrac
        OPIUM_UI.Draw:Circle(knobX, h / 2, knobR, color_white, 32)
    end
end

function PANEL:AddThemeSelector(title, desc, defaultVal)
    local container = vgui.Create("DPanel", self.Scroll)
    container:Dock(TOP)
    container:SetTall(90) -- Taller to fit the buttons below text
    container:DockMargin(0, 0, 0, 10)
    container.Paint = function(pnl, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Color(15, 12, 25, 180))
    end

    local textLayout = vgui.Create("DPanel", container)
    textLayout:Dock(TOP)
    textLayout:SetTall(40)
    textLayout:DockMargin(15, 10, 10, 0)
    textLayout.Paint = function() end

    local titleLbl = vgui.Create("DLabel", textLayout)
    titleLbl:SetText(title)
    titleLbl:SetFont("OpiumUI_Body")
    titleLbl:SetTextColor(self.T.Text)
    titleLbl:Dock(TOP)
    titleLbl:SetTall(20)

    local descLbl = vgui.Create("DLabel", textLayout)
    descLbl:SetText(desc)
    descLbl:SetFont("OpiumUI_Small")
    descLbl:SetTextColor(self.T.TextDim)
    descLbl:Dock(TOP)
    descLbl:SetTall(20)

    local btnLayout = vgui.Create("DPanel", container)
    btnLayout:Dock(FILL)
    btnLayout:DockMargin(15, 5, 15, 10)
    btnLayout.Paint = function() end
    
    local themes = {
        { id = "default", name = "Classique (Sombre/Violet)", color = Color(88, 28, 135) },
        { id = "tokyopop", name = "Tokyo Pop Art (Multicolore)", color = Color(29, 78, 216) }
    }
    
    for i, theme in ipairs(themes) do
        local btn = vgui.Create("DButton", btnLayout)
        btn:Dock(LEFT)
        btn:SetWide(300)
        btn:DockMargin(0, 0, 10, 0)
        btn:SetText("")
        btn.ThemeID = theme.id
        btn.HoverFrac = 0
        
        btn.Paint = function(pnl, w, h)
            pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 15)
            
            local isSelected = GetConVar("opium_theme"):GetString() == pnl.ThemeID
            local bgCol = isSelected and self.T.SurfaceLight or self.T.Surface
            draw.RoundedBox(4, 0, 0, w, h, bgCol)
            
            -- Color indicator stripe
            draw.RoundedBoxEx(4, 0, 0, 8, h, theme.color, true, false, true, false)
            
            local txtCol = isSelected and self.T.AccentGold or self.T.Text
            if pnl.HoverFrac > 0.01 and not isSelected then
                txtCol = self.T:LerpColor(pnl.HoverFrac, self.T.Text, self.T.Accent)
            end
            
            draw.SimpleText(theme.name, "OpiumUI_Small", 20, h/2, txtCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            if isSelected then
                surface.SetDrawColor(self.T.AccentGold)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end
        end
        
        btn.DoClick = function(pnl)
            surface.PlaySound("button_click_opium.wav")
            RunConsoleCommand("opium_theme", pnl.ThemeID)
            if DarkRP and DarkRP.notify then
                DarkRP.notify(LocalPlayer(), 0, 3, "Thème appliqué !")
            end
        end
    end
end

function PANEL:AddFontSelector()
    local descLbl = vgui.Create("DLabel", self.Scroll)
    descLbl:SetText("Choisissez la police utilisée dans tout le menu.")
    descLbl:SetFont("OpiumUI_Small")
    descLbl:SetTextColor(self.T.TextDim)
    descLbl:Dock(TOP)
    descLbl:DockMargin(0, 0, 0, 10)
    descLbl:SetTall(20)
    
    local catalog = OPIUM_UI.FontCatalog or {}
    local currentFont = GetConVar("opium_font"):GetString()
    
    for _, fontInfo in ipairs(catalog) do
        -- Create a preview font for this specific card
        local previewFontName = "_OpiumPreview_" .. string.gsub(fontInfo.id, " ", "_")
        surface.CreateFont(previewFontName, {
            font      = fontInfo.id,
            size      = 22,
            weight    = 600,
            antialias = true,
            extended  = true,
        })
        
        local card = vgui.Create("DButton", self.Scroll)
        card:Dock(TOP)
        card:SetTall(65)
        card:DockMargin(0, 0, 0, 5)
        card:SetText("")
        card.FontID = fontInfo.id
        card.FontName = fontInfo.name
        card.FontDesc = fontInfo.desc
        card.PreviewFont = previewFontName
        card.HoverFrac = 0
        
        card.Paint = function(btn, w, h)
            local T = self.T
            btn.HoverFrac = OPIUM_UI.Anim:SmoothLerp(btn.HoverFrac, btn:IsHovered() and 1 or 0, 12)
            local hf = btn.HoverFrac
            
            local isSelected = GetConVar("opium_font"):GetString() == btn.FontID
            
            -- Background
            local bgAlpha = isSelected and 220 or (160 + hf * 60)
            draw.RoundedBox(6, 0, 0, w, h, Color(15, 10, 28, bgAlpha))
            
            -- Left accent bar
            local accentCol = isSelected and T.AccentGold or T:LerpColor(hf, T.Surface, T.Accent)
            draw.RoundedBoxEx(6, 0, 0, 5, h, accentCol, true, false, true, false)
            
            -- Border
            if isSelected then
                surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 180)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            elseif hf > 0.01 then
                surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, hf * 80)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end
            
            -- Font name
            local nameCol = isSelected and T.AccentGold or T:LerpColor(hf, T.Text, T.AccentGold)
            draw.SimpleText(btn.FontName, "OpiumUI_Small", 18, 14, nameCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            
            -- Description
            draw.SimpleText(btn.FontDesc, "OpiumUI_Small", 18, 36, T.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            
            -- Live preview text (rendered in the actual font)
            draw.SimpleText("Aperçu : Opium's UI", "OpiumUI_Small", w - 15, h/1.7, ColorAlpha(T.Text, 150 + hf * 105), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            
            -- Checkmark for selected
            if isSelected then
                draw.SimpleText("✓", "OpiumUI_Small", w - 5, 1, T.AccentGold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            end
        end
        
        card.DoClick = function(btn)
            surface.PlaySound("button_click_opium.wav")
            RunConsoleCommand("opium_font", btn.FontID)
        end
    end
end

function PANEL:Paint(w, h)
    -- Transparent
end

vgui.Register("OpiumUI_SettingsPanel", PANEL, "DPanel")




