local PANEL = {}

local arrowDownMat = Material("icon16/bullet_arrow_down.png")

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

    self.Header = vgui.Create("DPanel", self)
    self.Header:Dock(TOP)
    self.Header:SetTall(60) 
    self.Header:DockMargin(15, 8, 15, 0)
    self.Header.T = self.T
    self.Header.Paint = function(pnl, w, h)
        local T = pnl.T
        local time = CurTime()

        local titleAlpha = 200 + math.sin(time * 1.5) * 30
        T:DrawTextShadow(OPIUM_UI:Lang("jobs_title"), "OpiumUI_Header", 0, h / 2,
            ColorAlpha(T.Text, titleAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local jobCount = RPExtraTeams and #RPExtraTeams or 0
        T:DrawTextShadow(string.format(OPIUM_UI:Lang("jobs_available_count"), jobCount), "OpiumUI_Small",
            0, h / 2 + 22, T.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local lineW = 60 + math.sin(time * 2) * 10
        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 120)
        surface.DrawRect(0, h - 2, lineW, 2)
    end

    self.SelectedCategory = "__all__"
    self.SelectorAlpha = 0 
    
    self.SearchBar = vgui.Create("DPanel", self)
    self.SearchBar:SetSize(300, 36)
    self.SearchBar.Paint = function() end
    
    self.SearchText = ""
    
    self.SearchEntry = vgui.Create("DTextEntry", self.SearchBar)
    self.SearchEntry:SetSize(300, 36)
    self.SearchEntry:SetFont("OpiumUI_Body")
    self.SearchEntry:SetPlaceholderText(OPIUM_UI:Lang("search") or "Rechercher...")
    self.SearchEntry:SetDrawLanguageID(false)
    self.SearchEntry:SetPaintBackground(false)
    self.SearchEntry.Paint = function(pnl, w, h)
        local T = self.T
        local alpha = self.SelectorAlpha * 255
        
        draw.RoundedBox(6, 0, 0, w, h, ColorAlpha(T.SurfaceLight, alpha))
        
        local outlineCol = pnl:IsEditing() and T.AccentGold or T.Accent
        surface.SetDrawColor(ColorAlpha(outlineCol, alpha * 0.4))
        surface.DrawOutlinedRect(0, 0, w, h, 1)

        pnl:DrawTextEntryText(ColorAlpha(T.Text, alpha), ColorAlpha(T.Accent, alpha), ColorAlpha(T.Text, alpha))
        
        if pnl:GetText() == "" and not pnl:IsEditing() then
            draw.SimpleText(pnl:GetPlaceholderText(), "OpiumUI_Body", 8, h/2, ColorAlpha(T.TextDim, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    self.SearchEntry.OnChange = function(pnl)
        self.SearchText = pnl:GetValue():lower()
        self.ScrollOffset = 0
        self.TargetScroll = 0
        self:PopulateJobs()
    end

    self.CategoryCombo = vgui.Create("DComboBox", self.Header)
    self.CategoryCombo:Dock(RIGHT)
    self.CategoryCombo:SetWide(200)
    self.CategoryCombo:DockMargin(0, 10, 0, 10)
    self.CategoryCombo:SetValue(OPIUM_UI:Lang("jobs_all"))
    self.CategoryCombo:AddChoice(OPIUM_UI:Lang("jobs_all"), "__all__")
    self.CategoryCombo:AddChoice(OPIUM_UI:Lang("jobs_favorites"), "__favorites__")
    
    if IsValid(self.CategoryCombo.DropButton) then
        self.CategoryCombo.DropButton:SetVisible(false)
    end
    
    self.CategoryCombo:SetTextColor(Color(0,0,0,0))
    
    for _, catName in ipairs(GetSortedCategories()) do
        self.CategoryCombo:AddChoice(catName)
    end
    
    self.CategoryCombo.OnSelect = function(pnl, index, value, data)
        self.SelectedCategory = data or value
        self.ScrollOffset = 0
        self.TargetScroll = 0
        self:PopulateJobs()
    end
    
    self.CategoryCombo.Paint = function(pnl, w, h)
        local T = self.T
        local alpha = self.SelectorAlpha * 255
        
        draw.RoundedBox(4, 0, 0, w, h, ColorAlpha(T.Surface, alpha))
        
        surface.SetDrawColor(ColorAlpha(T.Accent, alpha * 0.5))
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        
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
        
        draw.SimpleText(pnl:GetText(), "OpiumUI_Body", w/2, h/2, ColorAlpha(T.Text, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(arrowDownMat)
        surface.DrawTexturedRect(w - 24, h / 2 - 8, 16, 16)
        
        return true
    end

    local oldOpen = self.CategoryCombo.OpenMenu
    self.CategoryCombo.OpenMenu = function(combo, pControlOpener)
        oldOpen(combo, pControlOpener)
        if IsValid(combo.Menu) then
            
            combo.Menu:SetMaxHeight( (22 * 5) + 10 ) 

            combo.Menu.Paint = function(pnl, w, h)
                draw.RoundedBox(4, 0, 0, w, h, ColorAlpha(self.T.Surface, 245))
                surface.SetDrawColor(self.T.Accent)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end
            
            local vbar = combo.Menu:GetVBar()
            if IsValid(vbar) then
                vbar:SetWide(0) 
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
            
            for _, child in ipairs(combo.Menu:GetCanvas():GetChildren()) do
                if child.ClassName == "DMenuOption" then
                    child:SetTextColor(self.T.Text)
                    child:SetFont("OpiumUI_Small")
                    child:SetTextInset(20, 0) 
                    child.Paint = function(b, w, h)
                        if b.Hovered then
                            draw.RoundedBox(0, 0, 0, w, h, ColorAlpha(self.T.AccentGold, 40))
                            
                            surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 255)
                            surface.DrawRect(0, 0, 3, h)
                        end
                        b:SetTall(28) 
                    end
                end
            end
        end
    end

    self.Container = vgui.Create("DPanel", self)
    self.Container:Dock(FILL)
    self.Container:DockMargin(0, 20, 0, 10)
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
        if self.SelectedCategory == "__all__" then
            includeJob = true
        elseif self.SelectedCategory == "__favorites__" then
            if table.HasValue(savedFavorites, job.command) then
                includeJob = true
            end
        elseif job.category == self.SelectedCategory then
            includeJob = true
        end
        
        if includeJob and self.SearchText and self.SearchText ~= "" then
            local jobName = (job.name or ""):lower()
            if not string.find(jobName, self.SearchText, 1, true) then
                includeJob = false
            end
        end

        if includeJob then
            table.insert(filteredTeams, {job = job, originalIndex = k})
        end
    end

    if #filteredTeams == 0 then
        local noJobs = vgui.Create("DLabel", self.Container)
        noJobs:SetText(OPIUM_UI:Lang("jobs_no_category"))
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
    local baseCardW = math.floor(containerW / 3.5)  
    local gap = 8
    local padX = 15
    local viewCenterX = containerW / 2

    local maxCardH = containerH * 0.6
    local verticalCenter = (containerH - maxCardH) / 2 - 12    if IsValid(self.SearchBar) then
        self.SearchBar:SetPos(containerW / 2 - 150, verticalCenter - 50)
    end

    for i, card in ipairs(self.Cards) do
    if IsValid(self.SearchBar) then
        self.SearchBar:SetPos(containerW / 2 - 150, verticalCenter - 50)
    end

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
            
            local z = 100 - math.floor(distFromCenter * 100)
            if card.IsHovered then z = z + 200 end
            card:SetZPos(z)
            
            card:SetVisible(cardX + baseCardW > -50 and cardX < containerW + 50)
        end
    end

    local totalW = padX * 2 + #self.Cards * (baseCardW + gap) - gap
    self.MaxScroll = math.max(0, totalW - containerW)
    self.BaseCardW = baseCardW
    self.CardGap = gap

    self.ScrollBarY = verticalCenter + maxCardH + 45
    self.ScrollBarH = 4
    self.ScrollBarX = containerW * 0.15
    self.ScrollBarW = containerW * 0.7  
end

function PANEL:Think()
    self.ScrollOffset = OPIUM_UI.Anim:SmoothLerp(self.ScrollOffset, self.TargetScroll, 10)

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
        if self.SearchEntry then
            self.SearchEntry:SetMouseInputEnabled(self.SelectorAlpha > 0.5)
        end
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

    local trackSkew = 3
    draw.NoTexture()
    surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 15)
    surface.DrawPoly({
        { x = barX + trackSkew, y = barY },
        { x = barX + barW + trackSkew, y = barY },
        { x = barX + barW, y = barY + barH },
        { x = barX, y = barY + barH },
    })

    surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 40)
    surface.DrawRect(barX + trackSkew, barY - 1, 2, barH + 2)
    surface.DrawRect(barX + barW - 2, barY - 1, 2, barH + 2)

    local totalCards = #self.Cards
    if totalCards == 0 then return end

    local viewFrac = math.Clamp(self.Container:GetWide() / (totalCards * ((self.BaseCardW or 200) + (self.CardGap or 8))), 0.1, 1)
    local thumbW = math.max(barW * viewFrac, 40)
    local scrollFrac = self.MaxScroll > 0 and (self.ScrollOffset / self.MaxScroll) or 0
    local thumbX = barX + scrollFrac * (barW - thumbW)

    local thumbAlpha = self.IsDraggingBar and 220 or (100 + math.sin(time * 2) * 30)
    local glowA = self.IsDraggingBar and 30 or 10
    draw.RoundedBox(barH, thumbX - 2, barY - 2, thumbW + 4, barH + 4,
        ColorAlpha(T.Accent, glowA))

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
