--[[
    Opium's UI - Cosmetics Selection Panel
    Bodygroups, skins, and accessories customization
]]

local PANEL = {}

function PANEL:Init()
    self.T = OPIUM_UI.Theme
    self.ModelPanelRef = nil

    -- Section title
    self.Title = vgui.Create("DLabel", self)
    self.Title:SetText(OPIUM_UI:Lang("char_cosmetics"))
    self.Title:SetFont("OpiumUI_SubHeader")
    self.Title:SetTextColor(self.T.Text)
    self.Title:Dock(TOP)
    self.Title:DockMargin(0, 0, 0, 10)
    self.Title:SetTall(25)

    -- Scrollable options list
    self.Scroll = vgui.Create("OpiumUI_ScrollPanel", self)
    self.Scroll:Dock(FILL)

    -- Options container
    self.OptionsList = vgui.Create("DListLayout", self.Scroll)
    self.OptionsList:Dock(FILL)
    self.OptionsList:DockMargin(0, 0, 0, 0)

    -- Buttons at the bottom
    self.BtnArea = vgui.Create("DPanel", self)
    self.BtnArea:Dock(BOTTOM)
    self.BtnArea:SetTall(50)
    self.BtnArea:DockMargin(0, 10, 0, 0)
    self.BtnArea.Paint = function() end

    self.ApplyBtn = vgui.Create("DButton", self.BtnArea)
    self.ApplyBtn:Dock(LEFT)
    self.ApplyBtn:SetWide(160)
    self.ApplyBtn:DockMargin(0, 5, 10, 5)
    self.ApplyBtn:SetText("")
    self.ApplyBtn.HoverFrac = 0
    self.ApplyBtn.Paint = function(pnl, w, h)
        local T = self.T
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 15)
        local hf = pnl.HoverFrac
        local pf = 0

        -- ── Glass card base ──
        draw.RoundedBox(6, 0, 0, w, h, Color(T.Background.r + 8, T.Background.g + 5, T.Background.b + 12, 210 + hf * 40))
        
        -- Inner light layer (top half, gives glass feel)
        draw.RoundedBoxEx(6, 0, 0, w, h * 0.45,
            Color(T.Surface.r, T.Surface.g, T.Surface.b, 30 + hf * 20), true, true, false, false)

        -- ── Animated accent underline (Success color for Apply) ──
        local lineW = w * (0.3 + hf * 0.5)
        local lineX = (w - lineW) / 2
        draw.RoundedBox(1, lineX, h - 2, lineW, 2,
            ColorAlpha(T.Success, 60 + hf * 180))
        -- Glow under the line
        if hf > 0.05 then
            draw.RoundedBox(2, lineX - 2, h - 4, lineW + 4, 4,
                ColorAlpha(T.Success, hf * 20))
        end

        -- ── Border ──
        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 18 + hf * 40)
        surface.DrawOutlinedRect(0, 0, w, h, 1)

        local labelCol = T:LerpColor(hf, T.TextDim, Color(255, 255, 255))
        draw.SimpleText("APPLIQUER", "OpiumUI_Small", w/2, h/2 - 1, labelCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    self.ApplyBtn.DoClick = function() self:ApplyChanges() end

    self.ResetBtn = vgui.Create("DButton", self.BtnArea)
    self.ResetBtn:Dock(LEFT)
    self.ResetBtn:SetWide(160)
    self.ResetBtn:DockMargin(0, 5, 0, 5)
    self.ResetBtn:SetText("")
    self.ResetBtn.HoverFrac = 0
    self.ResetBtn.Paint = function(pnl, w, h)
        local T = self.T
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 15)
        local hf = pnl.HoverFrac

        -- ── Glass card base ──
        draw.RoundedBox(6, 0, 0, w, h, Color(T.Background.r + 8, T.Background.g + 5, T.Background.b + 12, 210 + hf * 40))
        
        -- Inner light layer (top half, gives glass feel)
        draw.RoundedBoxEx(6, 0, 0, w, h * 0.45,
            Color(T.Surface.r, T.Surface.g, T.Surface.b, 30 + hf * 20), true, true, false, false)

        -- ── Animated accent underline (Danger color for Reset) ──
        local lineW = w * (0.3 + hf * 0.5)
        local lineX = (w - lineW) / 2
        draw.RoundedBox(1, lineX, h - 2, lineW, 2,
            ColorAlpha(T.Danger, 60 + hf * 180))
        -- Glow under the line
        if hf > 0.05 then
            draw.RoundedBox(2, lineX - 2, h - 4, lineW + 4, 4,
                ColorAlpha(T.Danger, hf * 20))
        end

        -- ── Border ──
        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 18 + hf * 40)
        surface.DrawOutlinedRect(0, 0, w, h, 1)

        local labelCol = T:LerpColor(hf, T.TextDim, Color(255, 255, 255))
        draw.SimpleText("RÉINITIALISER", "OpiumUI_Small", w/2, h/2 - 1, labelCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    self.ResetBtn.DoClick = function() self:ResetChanges() end
end

function PANEL:SetModelPanel(modelPanel)
    self.ModelPanelRef = modelPanel
    self:PopulateOptions()
end

function PANEL:PopulateOptions()
    self.OptionsList:Clear()

    if not IsValid(self.ModelPanelRef) then return end

    local ent = self.ModelPanelRef:GetEntity()
    if not IsValid(ent) then return end

    -- Skin selector
    local skinCount = ent:SkinCount()
    if skinCount and skinCount > 1 then
        self:AddSkinSelector(skinCount)
    end

    -- Bodygroup selectors
    local bgCount = ent:GetNumBodyGroups()
    for i = 0, bgCount - 1 do
        local bgName = ent:GetBodygroupName(i)
        local bgMax = ent:GetBodygroupCount(i) - 1

        if bgMax > 0 then
            self:AddBodygroupSelector(i, bgName, bgMax)
        end
    end

    if skinCount <= 1 and bgCount <= 1 then
        local noOptions = vgui.Create("DLabel", self.OptionsList)
        noOptions:SetText("Aucune option disponible pour ce modèle")
        noOptions:SetFont("OpiumUI_Body")
        noOptions:SetTextColor(self.T.TextDim)
        noOptions:SetTall(40)
        noOptions:SetContentAlignment(5)
        noOptions:Dock(TOP)
    end
end

function PANEL:AddSkinSelector(skinCount)
    local container = self:CreateOptionContainer(OPIUM_UI:Lang("char_skin"))
    local bgMax = skinCount - 1

    local currentBg = 0
    if IsValid(self.ModelPanelRef) then
        local ent = self.ModelPanelRef:GetEntity()
        if IsValid(ent) then
            currentBg = ent:GetSkin() or 0
        end
    end

    local valLabel = vgui.Create("DLabel", container)
    valLabel:Dock(RIGHT)
    valLabel:SetWide(60) -- Wider to prevent 3 dots clipping
    valLabel:SetText(currentBg .. " / " .. bgMax)
    valLabel:SetFont("OpiumUI_Body")
    valLabel:SetTextColor(self.T.AccentGold)
    valLabel:SetContentAlignment(6)

    local sliderC = vgui.Create("DPanel", container)
    sliderC:Dock(FILL)
    sliderC:DockMargin(10, 10, 10, 10)
    
    local isDragging = false
    local visualFrac = bgMax > 0 and (currentBg / bgMax) or 0
    
    local function UpdateBodygroup(frac)
        visualFrac = frac
        local newVal = math.Round(frac * bgMax)
        if newVal ~= currentBg then
            currentBg = newVal
            valLabel:SetText(currentBg .. " / " .. bgMax)
            if IsValid(self.ModelPanelRef) then
                local ent = self.ModelPanelRef:GetEntity()
                if IsValid(ent) then ent:SetSkin(currentBg) end
            end
            -- Removed sound to prevent spam
        end
    end

    sliderC.Paint = function(pnl, w, h)
        local draw = OPIUM_UI.Draw
        local trackH = 6
        local trackY = h / 2 - trackH / 2
        
        -- Background Track
        draw:Circle(trackH/2, trackY + trackH/2, trackH/2, Color(10, 8, 15, 200), 16)
        draw:Circle(w - trackH/2, trackY + trackH/2, trackH/2, Color(10, 8, 15, 200), 16)
        surface.SetDrawColor(10, 8, 15, 200)
        surface.DrawRect(trackH/2, trackY, w - trackH, trackH)

        -- Determine Handle Position (Visually fluid)
        local displayFrac = isDragging and visualFrac or (bgMax > 0 and (currentBg / bgMax) or 0)
        local handleSpace = w - trackH
        local handleX = trackH/2 + displayFrac * handleSpace

        -- Active Track (Filled)
        if displayFrac > 0 then
            draw:Circle(trackH/2, trackY + trackH/2, trackH/2, self.T.AccentGold, 16)
            surface.SetDrawColor(self.T.AccentGold)
            surface.DrawRect(trackH/2, trackY, handleX - trackH/2, trackH)
        end

        -- Handle (Knob)
        local knobR = 6
        local knobCol = (isDragging or pnl:IsHovered()) and color_white or self.T.Text
        draw:Circle(handleX, h / 2, knobR, knobCol, 24)
    end

    sliderC.OnMousePressed = function(pnl, btn)
        if btn == MOUSE_LEFT then
            if bgMax <= 0 then return end
            isDragging = true
            pnl:MouseCapture(true)
            local x, _ = pnl:CursorPos()
            local frac = math.Clamp((x - 3) / (pnl:GetWide() - 6), 0, 1)
            UpdateBodygroup(frac)
        end
    end

    sliderC.OnMouseReleased = function(pnl, btn)
        if btn == MOUSE_LEFT then
            isDragging = false
            pnl:MouseCapture(false)
            -- Snap visual fraction back to exact integer value
            visualFrac = bgMax > 0 and (currentBg / bgMax) or 0
        end
    end

    sliderC.OnCursorMoved = function(pnl, x, y)
        if isDragging then
            local frac = math.Clamp((x - 3) / (pnl:GetWide() - 6), 0, 1)
            UpdateBodygroup(frac)
        end
    end
end

function PANEL:AddBodygroupSelector(bgIndex, bgName, bgMax)
    local container = self:CreateOptionContainer(bgName)

    local currentBg = 0
    if IsValid(self.ModelPanelRef) then
        local ent = self.ModelPanelRef:GetEntity()
        if IsValid(ent) then
            currentBg = ent:GetBodygroup(bgIndex) or 0
        end
    end

    local valLabel = vgui.Create("DLabel", container)
    valLabel:Dock(RIGHT)
    valLabel:SetWide(60) -- Wider to prevent 3 dots clipping
    valLabel:SetText(currentBg .. " / " .. bgMax)
    valLabel:SetFont("OpiumUI_Body")
    valLabel:SetTextColor(self.T.AccentGold)
    valLabel:SetContentAlignment(6)

    local sliderC = vgui.Create("DPanel", container)
    sliderC:Dock(FILL)
    sliderC:DockMargin(10, 10, 10, 10)
    
    local isDragging = false
    local visualFrac = bgMax > 0 and (currentBg / bgMax) or 0
    
    local function UpdateBodygroup(frac)
        visualFrac = frac
        local newVal = math.Round(frac * bgMax)
        if newVal ~= currentBg then
            currentBg = newVal
            valLabel:SetText(currentBg .. " / " .. bgMax)
            if IsValid(self.ModelPanelRef) then
                local ent = self.ModelPanelRef:GetEntity()
                if IsValid(ent) then ent:SetBodygroup(bgIndex, currentBg) end
            end
            -- Removed sound to prevent spam
        end
    end

    sliderC.Paint = function(pnl, w, h)
        local draw = OPIUM_UI.Draw
        local trackH = 6
        local trackY = h / 2 - trackH / 2
        
        -- Background Track
        draw:Circle(trackH/2, trackY + trackH/2, trackH/2, Color(10, 8, 15, 200), 16)
        draw:Circle(w - trackH/2, trackY + trackH/2, trackH/2, Color(10, 8, 15, 200), 16)
        surface.SetDrawColor(10, 8, 15, 200)
        surface.DrawRect(trackH/2, trackY, w - trackH, trackH)

        -- Determine Handle Position (Visually fluid)
        local displayFrac = isDragging and visualFrac or (bgMax > 0 and (currentBg / bgMax) or 0)
        local handleSpace = w - trackH
        local handleX = trackH/2 + displayFrac * handleSpace

        -- Active Track (Filled)
        if displayFrac > 0 then
            draw:Circle(trackH/2, trackY + trackH/2, trackH/2, self.T.AccentGold, 16)
            surface.SetDrawColor(self.T.AccentGold)
            surface.DrawRect(trackH/2, trackY, handleX - trackH/2, trackH)
        end

        -- Handle (Knob)
        local knobR = 6
        local knobCol = (isDragging or pnl:IsHovered()) and color_white or self.T.Text
        draw:Circle(handleX, h / 2, knobR, knobCol, 24)
    end

    sliderC.OnMousePressed = function(pnl, btn)
        if btn == MOUSE_LEFT then
            if bgMax <= 0 then return end
            isDragging = true
            pnl:MouseCapture(true)
            local x, _ = pnl:CursorPos()
            local frac = math.Clamp((x - 3) / (pnl:GetWide() - 6), 0, 1)
            UpdateBodygroup(frac)
        end
    end

    sliderC.OnMouseReleased = function(pnl, btn)
        if btn == MOUSE_LEFT then
            isDragging = false
            pnl:MouseCapture(false)
            -- Snap visual fraction back to exact integer value
            visualFrac = bgMax > 0 and (currentBg / bgMax) or 0
        end
    end

    sliderC.OnCursorMoved = function(pnl, x, y)
        if isDragging then
            local frac = math.Clamp((x - 3) / (pnl:GetWide() - 6), 0, 1)
            UpdateBodygroup(frac)
        end
    end
end

function PANEL:CreateOptionContainer(label)
    local wrap = vgui.Create("DPanel", self.OptionsList)
    wrap:Dock(TOP)
    wrap:SetTall(60)
    wrap:DockMargin(0, 0, 0, 10)
    wrap.HoverFrac = 0
    wrap.Paint = function(pnl, w, h)
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsChildHovered() and 1 or 0, 12)
        local hf = pnl.HoverFrac
        
        -- Angled Shard Background
        local skew = 10
        local poly = {
            { x = skew, y = 0 },
            { x = w, y = 0 },
            { x = w - skew, y = h },
            { x = 0, y = h },
        }
        
        draw.NoTexture()
        local bgDark = self.T:LerpColor(hf * 0.5, Color(16, 12, 24, 200), Color(24, 18, 36, 240))
        surface.SetDrawColor(bgDark)
        surface.DrawPoly(poly)
        
        -- Left glowing accent
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 100 + hf * 155)
        surface.DrawLine(poly[1].x, poly[1].y, poly[4].x, poly[4].y)
        surface.DrawLine(poly[1].x+1, poly[1].y, poly[4].x+1, poly[4].y)
    end

    local lbl = vgui.Create("DLabel", wrap)
    lbl:SetText(string.upper(label))
    lbl:SetFont("OpiumUI_Small")
    lbl:SetTextColor(self.T.TextDim)
    lbl:Dock(TOP)
    lbl:DockMargin(15, 4, 8, 0)
    lbl:SetTall(16)

    local controlArea = vgui.Create("DPanel", wrap)
    controlArea:Dock(FILL)
    controlArea:DockMargin(15, 0, 15, 5)
    controlArea.Paint = function() end

    return controlArea
end

function PANEL:ApplyChanges()
    if not IsValid(self.ModelPanelRef) then return end
    local ent = self.ModelPanelRef:GetEntity()
    if not IsValid(ent) then return end

    local currentSkin = ent:GetSkin() or 0
    local bgCount = ent:GetNumBodyGroups()
    
    -- Count how many bodygroups we are actually sending
    local validBgs = {}
    for i = 0, bgCount - 1 do
        local val = ent:GetBodygroup(i)
        if val then
            table.insert(validBgs, { id = i, val = val })
        end
    end

    net.Start("OpiumUI_UpdateCosmetics")
        net.WriteUInt(currentSkin, 8)
        net.WriteUInt(#validBgs, 8)
        for _, bg in ipairs(validBgs) do
            net.WriteUInt(bg.id, 8)
            net.WriteUInt(bg.val, 8)
        end
    net.SendToServer()

    surface.PlaySound("button_click_opium.wav")
    
    -- Notification
    if DarkRP and DarkRP.notify then
        DarkRP.notify(LocalPlayer(), 0, 3, "Cosmétiques appliqués avec succès.")
    else
        MsgC(Color(34, 197, 94), "[Opium's UI] ", Color(255, 255, 255), "Apparence sauvegardée !\n")
    end
end

function PANEL:ResetChanges()
    if IsValid(self.ModelPanelRef) then
        local ent = self.ModelPanelRef:GetEntity()
        if IsValid(ent) then
            ent:SetSkin(0)
            for i = 0, ent:GetNumBodyGroups() - 1 do
                ent:SetBodygroup(i, 0)
            end
        end
    end
    self:PopulateOptions()
    surface.PlaySound("button_click_opium.wav")
end

function PANEL:Paint(w, h)
    -- Transparent
end

vgui.Register("OpiumUI_Cosmetics", PANEL, "DPanel")




