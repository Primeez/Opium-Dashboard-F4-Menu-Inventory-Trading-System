--[[
    Opium's UI - Jobs Panel (JJK Carousel Style)
    Horizontal scrolling with center-focused scaling: cards near center are bigger
]]
local PANEL = {}

-- Pre-cached materials
local arrowDownMat = Material("icon16/bullet_arrow_down.png")

-- Sort categories alphabetically to be consistent
local function GetSortedCategories()
    local cats = {}
    if not DarkRP or not DarkRP.getCategories then return cats end
    local jobsCats = DarkRP.getCategories().jobs or {}
    for _, cat in ipairs(jobsCats) do
        table.insert(cats, cat.name)
    end
    table.sort(cats)
    return cats
end

function PANEL:Init()
    self.T = OPIUM_UI.Theme
    self.ScrollOffset = 0
    self.TargetScroll = 0
    self.MaxScroll = 0
    self.IsDraggingBar = false
    self.Cards = {}

    -- Header
    self.Header = vgui.Create("DPanel", self)
    self.Header:Dock(TOP)
    self.Header:SetTall(60) -- Increased from 45 to prevent text cutoff
    self.Header:DockMargin(15, 8, 15, 0)
    self.Header.T = self.T
    self.Header.Paint = function(pnl, w, h)
        local T = pnl.T
        local time = CurTime()

        local titleAlpha = 200 + math.sin(time * 1.5) * 30
        T:DrawTextShadow(OPIUM_UI:Lang("jobs_title"), "OpiumUI_Header", 0, h / 2,
            ColorAlpha(T.Text, titleAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local jobCount = RPExtraTeams and #RPExtraTeams or 0
        T:DrawTextShadow(jobCount .. " métiers disponibles", "OpiumUI_Small",
            0, h / 2 + 22, T.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local lineW = 60 + math.sin(time * 2) * 10
        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 120)
        surface.DrawRect(0, h - 2, lineW, 2)
    end

    -- Category Selector
    self.SelectedCategory = "Tous les métiers"
    self.SelectorAlpha = 0 -- For animation
    
    self.CategoryCombo = vgui.Create("DComboBox", self.Header)
    self.CategoryCombo:Dock(RIGHT)
    self.CategoryCombo:SetWide(200)
    self.CategoryCombo:DockMargin(0, 10, 0, 10)
    self.CategoryCombo:SetValue("Tous les métiers")
    self.CategoryCombo:AddChoice("Tous les métiers")
    self.CategoryCombo:AddChoice("Favoris")
    
    -- Hide the default drop button to prevent the double arrow
    if IsValid(self.CategoryCombo.DropButton) then
        self.CategoryCombo.DropButton:SetVisible(false)
    end
    -- Make the native text invisible since we draw it perfectly centered ourselves
    self.CategoryCombo:SetTextColor(Color(0,0,0,0))
    
    for _, catName in ipairs(GetSortedCategories()) do
        self.CategoryCombo:AddChoice(catName)
    end
    
    self.CategoryCombo.OnSelect = function(pnl, index, value)
        self.SelectedCategory = value
        self.ScrollOffset = 0
        self.TargetScroll = 0
        self:PopulateJobs()
    end
    
    -- Custom styling for the combobox to match the JJK theme
    self.CategoryCombo.Paint = function(pnl, w, h)
        local T = self.T
        local alpha = self.SelectorAlpha * 255
        
        -- Background
        draw.RoundedBox(4, 0, 0, w, h, ColorAlpha(T.Surface, alpha))
        
        -- Border
        surface.SetDrawColor(ColorAlpha(T.Accent, alpha * 0.5))
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        
        -- Gold Diamonds (Left)
        local dSize = 6
        local dx, dy = 12, h/2
        draw.NoTexture()
        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, alpha)
        surface.DrawPoly({
            { x = dx, y = dy - dSize/2 },
            { x = dx + dSize/2, y = dy },
            { x = dx, y = dy + dSize/2 },
            { x = dx - dSize/2, y = dy },
        })
        
        -- Text
        draw.SimpleText(pnl:GetText(), "OpiumUI_Body", w/2, h/2, ColorAlpha(T.Text, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        -- Arrow
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(arrowDownMat)
        surface.DrawTexturedRect(w - 24, h / 2 - 8, 16, 16)
        
        -- Override default paint, but we also want it to NOT draw default elements
        return true
    end

    -- Style the drop-down menu that opens when clicking the ComboBox
    local oldOpen = self.CategoryCombo.OpenMenu
    self.CategoryCombo.OpenMenu = function(combo, pControlOpener)
        oldOpen(combo, pControlOpener)
        if IsValid(combo.Menu) then
            -- Limit visible items to 5, enabling scrolling for the rest
            combo.Menu:SetMaxHeight( (22 * 5) + 10 ) -- Approx 5 items height

            -- Disable menu rounding
            combo.Menu.Paint = function(pnl, w, h)
                draw.RoundedBox(4, 0, 0, w, h, ColorAlpha(self.T.Surface, 245))
                surface.SetDrawColor(self.T.Accent)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end
            
            -- Custom Scrollbar Invisible
            local vbar = combo.Menu:GetVBar()
            if IsValid(vbar) then
                vbar:SetWide(0) -- Hide completely
                vbar:SetHideButtons(true)
                
                vbar.Paint = function() return true end
                
                if IsValid(vbar.btnUp) then
                    vbar.btnUp.Paint = function() return true end
                    vbar.btnUp:SetTall(0)
                end
                
                if IsValid(vbar.btnDown) then
                    vbar.btnDown.Paint = function() return true end
                    vbar.btnDown:SetTall(0)
                end
                
                vbar.btnGrip.Paint = function() return true end
            end
            
            -- Style each item in the menu
            for _, child in ipairs(combo.Menu:GetCanvas():GetChildren()) do
                if child.ClassName == "DMenuOption" then
                    child:SetTextColor(self.T.Text)
                    child:SetFont("OpiumUI_Small")
                    child:SetTextInset(20, 0) -- Padding pour laisser place au diamant
                    child.Paint = function(b, w, h)
                        if b.Hovered then
                            draw.RoundedBox(0, 0, 0, w, h, ColorAlpha(self.T.AccentGold, 40))
                            
                            -- Highlight side bar
                            surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 255)
                            surface.DrawRect(0, 0, 3, h)
                        end
                        b:SetTall(28) 
                    end
                end
            end
        end
    end

    -- Card container
    self.Container = vgui.Create("DPanel", self)
    self.Container:Dock(FILL)
    self.Container:DockMargin(0, 8, 0, 10)
    self.Container.Paint = function() end

    timer.Simple(0.1, function()
        if IsValid(self) then
            self:PopulateJobs()
        end
    end)
end

function PANEL:PopulateJobs()
    for _, card in ipairs(self.Cards) do
        if IsValid(card) then card:Remove() end
    end
    self.Cards = {}

    local teams = RPExtraTeams or {}
    local filteredTeams = {}
    
    local savedFavorites = {}
    local cookieStr = cookie.GetString("opium_ui_job_favorites", "[]")
    if cookieStr then
        savedFavorites = util.JSONToTable(cookieStr) or {}
    end
    
    for k, job in ipairs(teams) do
        local includeJob = false
        if self.SelectedCategory == "Tous les métiers" then
            includeJob = true
        elseif self.SelectedCategory == "Favoris" then
            if table.HasValue(savedFavorites, job.command) then
                includeJob = true
            end
        elseif job.category == self.SelectedCategory then
            includeJob = true
        end
        
        if includeJob then
            table.insert(filteredTeams, {job = job, originalIndex = k})
        end
    end

    if #filteredTeams == 0 then
        local noJobs = vgui.Create("DLabel", self.Container)
        noJobs:SetText("Aucun métier dans cette catégorie")
        noJobs:SetFont("OpiumUI_Body")
        noJobs:SetTextColor(self.T.TextDim)
        noJobs:Dock(FILL)
        noJobs:SetContentAlignment(5)
        return
    end

    for _, data in ipairs(filteredTeams) do
        local card = vgui.Create("OpiumUI_JobCard", self.Container)
        card:SetJob(data.job, data.originalIndex)
        card.CardIndex = data.originalIndex
        table.insert(self.Cards, card)
    end

    self:InvalidateLayout()
end

function PANEL:PerformLayout(w, h)
    if not IsValid(self.Container) then return end

    local containerW, containerH = self.Container:GetSize()
    local baseCardW = math.floor(containerW / 3.5)  -- Wider cards
    local gap = 8
    local padX = 15
    local viewCenterX = containerW / 2

    local maxCardH = containerH * 0.6
    local verticalCenter = (containerH - maxCardH) / 2 - 12  -- Center vertically, offset for scrollbar

    for i, card in ipairs(self.Cards) do
        if IsValid(card) then
            local cardX = padX + (i - 1) * (baseCardW + gap) - self.ScrollOffset
            local cardCenterX = cardX + baseCardW / 2

            local distFromCenter = math.abs(cardCenterX - viewCenterX) / (containerW / 2)
            distFromCenter = math.Clamp(distFromCenter, 0, 1)

            local scale = 1 - distFromCenter * 0.12
            local cardW = baseCardW * scale
            local cardH = maxCardH * scale

            local cardY = verticalCenter + (maxCardH - cardH) / 2

            card.CenterScale = scale
            card.DistFromCenter = distFromCenter

            card:SetSize(cardW, cardH)
            card:SetPos(cardX + (baseCardW - cardW) / 2, cardY)
            card:SetVisible(cardX + baseCardW > -80 and cardX < containerW + 80)
        end
    end

    local totalW = padX * 2 + #self.Cards * (baseCardW + gap) - gap
    self.MaxScroll = math.max(0, totalW - containerW)
    self.BaseCardW = baseCardW
    self.CardGap = gap

    -- Scrollbar below the centered cards
    self.ScrollBarY = verticalCenter + maxCardH + 45
    self.ScrollBarH = 4
    self.ScrollBarX = containerW * 0.15
    self.ScrollBarW = containerW * 0.7  -- Centered scrollbar
end

function PANEL:Think()
    self.ScrollOffset = OPIUM_UI.Anim:SmoothLerp(self.ScrollOffset, self.TargetScroll, 10)

    -- Check if any card is hovered to hide the selector
    local anyHovered = false
    for _, card in ipairs(self.Cards) do
        if IsValid(card) and card.IsHovered then
            anyHovered = true
            break
        end
    end
    
    local targetAlpha = anyHovered and 0 or 1
    self.SelectorAlpha = OPIUM_UI.Anim:SmoothLerp(self.SelectorAlpha, targetAlpha, 8)
    
    if self.CategoryCombo then
        self.CategoryCombo:SetMouseInputEnabled(self.SelectorAlpha > 0.5)
        if anyHovered and self.CategoryCombo:IsMenuOpen() then
            self.CategoryCombo:CloseMenu()
        end
    end

    if self.IsDraggingBar and input.IsMouseDown(MOUSE_LEFT) then
        local mx = gui.MouseX()
        local containerX = select(1, self.Container:LocalToScreen(0, 0))
        local localMX = mx - containerX - self.ScrollBarX
        local frac = math.Clamp(localMX / self.ScrollBarW, 0, 1)
        self.TargetScroll = frac * self.MaxScroll
    elseif self.IsDraggingBar then
        self.IsDraggingBar = false
    end

    if math.abs(self.ScrollOffset - self.TargetScroll) > 0.5 then
        self:InvalidateLayout()
    end
end

function PANEL:OnMouseWheeled(delta)
    local scrollStep = (self.BaseCardW or 200) + (self.CardGap or 8)
    self.TargetScroll = math.Clamp(self.TargetScroll - delta * scrollStep * 0.5, 0, self.MaxScroll)
    self:InvalidateLayout()
end

function PANEL:OnMousePressed(keyCode)
    if keyCode ~= MOUSE_LEFT then return end
    if self.ScrollBarY and self.MaxScroll > 0 then
        local mx, my = self:CursorPos()
        local containerX, containerY = self.Container:GetPos()
        local localY = my - containerY
        if localY >= self.ScrollBarY - 4 and localY <= self.ScrollBarY + self.ScrollBarH + 4 then
            self.IsDraggingBar = true
        end
    end
end

function PANEL:Paint(w, h)
end

function PANEL:PaintOver(w, h)
    local T = self.T

    if not self.ScrollBarY or self.MaxScroll <= 0 then return end

    local containerX, containerY = self.Container:GetPos()
    local barX = containerX + self.ScrollBarX
    local barY = containerY + self.ScrollBarY
    local barW = self.ScrollBarW
    local barH = self.ScrollBarH

    local time = CurTime()

    -- JJK scrollbar track (shard-shaped)
    local trackSkew = 3
    draw.NoTexture()
    surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 15)
    surface.DrawPoly({
        { x = barX + trackSkew, y = barY },
        { x = barX + barW + trackSkew, y = barY },
        { x = barX + barW, y = barY + barH },
        { x = barX, y = barY + barH },
    })

    -- End markers
    surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 40)
    surface.DrawRect(barX + trackSkew, barY - 1, 2, barH + 2)
    surface.DrawRect(barX + barW - 2, barY - 1, 2, barH + 2)

    -- Thumb
    local totalCards = #self.Cards
    if totalCards == 0 then return end

    local viewFrac = math.Clamp(self.Container:GetWide() / (totalCards * ((self.BaseCardW or 200) + (self.CardGap or 8))), 0.1, 1)
    local thumbW = math.max(barW * viewFrac, 40)
    local scrollFrac = self.MaxScroll > 0 and (self.ScrollOffset / self.MaxScroll) or 0
    local thumbX = barX + scrollFrac * (barW - thumbW)

    -- Thumb glow
    local thumbAlpha = self.IsDraggingBar and 220 or (100 + math.sin(time * 2) * 30)
    local glowA = self.IsDraggingBar and 30 or 10
    draw.RoundedBox(barH, thumbX - 2, barY - 2, thumbW + 4, barH + 4,
        ColorAlpha(T.Accent, glowA))

    -- Thumb shard shape
    local tSkew = 2
    draw.NoTexture()
    surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, thumbAlpha)
    surface.DrawPoly({
        { x = thumbX + tSkew, y = barY },
        { x = thumbX + thumbW + tSkew, y = barY },
        { x = thumbX + thumbW, y = barY + barH },
        { x = thumbX, y = barY + barH },
    })
end

vgui.Register("OpiumUI_JobsPanel", PANEL, "DPanel")




