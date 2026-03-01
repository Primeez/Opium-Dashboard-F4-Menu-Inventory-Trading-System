--[[
    Opium's UI - Inventory Panel
    Grid-based inventory system
]]

local PANEL = {}

-- Gacha card rarity colors (same as cl_gacha_anim.lua)
local RARITY_COLORS = {
    common       = Color(180, 180, 180),
    rare         = Color(59, 130, 246),
    epic         = Color(138, 43, 226),
    legend       = Color(255, 185, 50),
    transcendent = Color(255, 60, 100),
}
local RARITY_NAMES = {
    common = "Commun", rare = "Rare", epic = "Epique",
    legend = "Legendaire", transcendent = "Transcendant",
}
local RARITY_RANKS = {
    common = 1, rare = 2, epic = 3,
    legend = 4, transcendent = 5,
}

-- Load halftone material for backgrounds
local halftoneMat = Material("opium_ui/halftone.png", "noclamp smooth")
local gradUpMat = Material("gui/gradient_up")
local gradDownMat = Material("gui/gradient_down")

function PANEL:Init()
    self.T = OPIUM_UI.Theme

    -- Header Panel
    self.Header = vgui.Create("DPanel", self)
    self.Header:Dock(TOP)
    self.Header:SetTall(60)
    self.Header.Paint = function(pnl, w, h)
        local time = CurTime()
        local titleAlpha = 220 + math.sin(time * 2) * 35
        
        self.T:DrawTextShadow(OPIUM_UI:Lang("inv_title") or "Inventaire", "OpiumUI_Header", 20, h/2, ColorAlpha(self.T.Text, titleAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Decorative line under title
        local lineW = 100 + math.sin(time * 1.5) * 20
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 150)
        surface.DrawRect(20, h - 10, lineW, 2)
        
        -- Secondary dot
        surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 200)
        surface.DrawRect(20 + lineW + 5, h - 10, 4, 2)
    end

    self.EquippedPanel = vgui.Create("DPanel", self)
    self.EquippedPanel:Dock(LEFT)
    self.EquippedPanel:SetWide(ScrW() * 0.22) -- Slimmer left panel
    self.EquippedPanel:DockMargin(40, 40, 20, 40)
    self.EquippedPanel.Paint = function(pnl, w, h)
        self.T:DrawTextShadow("ARME ACTUELLE", "OpiumUI_Header", w/2, 15, self.T.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 150)
        surface.DrawRect(w*0.1, 40, w*0.8, 2)
    end

    self.ActiveWeaponContainer = vgui.Create("DPanel", self.EquippedPanel)
    self.ActiveWeaponContainer:Dock(FILL)
    self.ActiveWeaponContainer:DockMargin(10, 50, 10, 10)
    self.ActiveWeaponContainer.Paint = function() end

    -- Inventory Grid (Right side)
    -- We want the Grid to be a large centralized wide box.
    -- We will create an outer container that fills, then center the GridWrapper inside it to control its exact size/aspect ratio
    self.GridOuter = vgui.Create("DPanel", self)
    self.GridOuter:Dock(FILL)
    self.GridOuter.Paint = function(pnl, w, h)
        self.T:DrawTextShadow("INVENTAIRE", "OpiumUI_Header", w/2, ScrH() * 0.15 - 40, self.T.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 150)
        surface.DrawRect(w*0.1, ScrH() * 0.15 - 5, w*0.8, 2)
    end

    self.GridWrapper = vgui.Create("DPanel", self.GridOuter)
    self.GridWrapper.Paint = function(pnl, w, h)
        local accent = OPIUM_UI.Theme.Accent
        local bgDark = OPIUM_UI.Theme.Background
        
        -- Dark Background 
        draw.RoundedBox(0, 0, 0, w, h, bgDark)
        
        -- Halftone Pattern Overlay
        if not halftoneMat:IsError() then
            surface.SetDrawColor(accent.r, accent.g, accent.b, 60)
            surface.SetMaterial(halftoneMat)
            local tileW = w / 64
            local tileH = h / 64
            surface.DrawTexturedRectUV(0, 0, w, h, 0, 0, tileW, tileH)
        end
        
        -- Exact thin glowing frame from the image
        surface.SetDrawColor(accent)
        -- Top / Bottom
        surface.DrawRect(0, 0, w, 1)
        surface.DrawRect(0, h-1, w, 1)
        -- Left / Right
        surface.DrawRect(0, 0, 1, h)
        surface.DrawRect(w-1, 0, 1, h)
        
        -- Thicker subtle glow behind
        surface.SetDrawColor(accent.r, accent.g, accent.b, 50)
        surface.DrawRect(-2, -2, w+4, 5)
        surface.DrawRect(-2, h-3, w+4, 5)
        surface.DrawRect(-2, -2, 5, h+4)
        surface.DrawRect(w-3, -2, 5, h+4)
        
        -- Thin Corner crosshairs
        local cSize = 20
        surface.SetDrawColor(accent)
        -- TL
        surface.DrawRect(-cSize, 0, cSize * 2, 1)
        surface.DrawRect(0, -cSize, 1, cSize * 2)
        -- TR
        surface.DrawRect(w - cSize, 0, cSize * 2, 1)
        surface.DrawRect(w - 1, -cSize, 1, cSize * 2)
        -- BL
        surface.DrawRect(-cSize, h - 1, cSize * 2, 1)
        surface.DrawRect(0, h - cSize, 1, cSize * 2)
        -- BR
        surface.DrawRect(w - cSize, h - 1, cSize * 2, 1)
        surface.DrawRect(w - 1, h - cSize, 1, cSize * 2)
    end
    
    self.GridOuter.PerformLayout = function(p, w, h)
        -- Tighter grid block so the entire inventory is smaller
        local gw = ScrW() * 0.28 
        local gh = gw * 0.8 -- Taller than wide, classic grid
        
        if gh > h - 80 then gh = h - 80 end
        
        self.GridWrapper:SetSize(gw, gh)
        self.GridWrapper:SetPos(w/2 - gw/2, h/2 - gh/2)
    end
    
    self.Grid = vgui.Create("DScrollPanel", self.GridWrapper)
    self.Grid:Dock(FILL)
    self.Grid:DockMargin(25, 25, 25, 25)
    
    local sbar = self.Grid:GetVBar()
    sbar:SetWide(2)
    sbar:SetHideButtons(true)
    sbar.Paint = function(pnl, w, h)
        surface.SetDrawColor(OPIUM_UI.Theme.Surface.r, OPIUM_UI.Theme.Surface.g, OPIUM_UI.Theme.Surface.b, 150)
        surface.DrawRect(0,0,w,h)
    end
    sbar.btnGrip.Paint = function(pnl, w, h)
        surface.SetDrawColor(OPIUM_UI.Theme.Accent.r, OPIUM_UI.Theme.Accent.g, OPIUM_UI.Theme.Accent.b, 200)
        surface.DrawRect(0, 0, w, h)
    end

    self:PopulateSlots()
    self:PopulateEquippedWeapons()

    -- ═══════════════════════════════════
    -- SWIPEABLE: Arrow button + Gacha Card Collection
    -- ═══════════════════════════════════
    self.ShowingCards = false
    self.SwipeFrac = 0

    -- Arrow toggle button (right side)
    self.ArrowBtn = vgui.Create("DButton", self)
    self.ArrowBtn:SetText("")
    self.ArrowBtn:SetSize(40, 80)
    self.ArrowBtn:SetZPos(100)
    self.ArrowBtn.HoverFrac = 0
    self.ArrowBtn.Paint = function(pnl, w, h)
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 12)
        local hf = pnl.HoverFrac
        
        draw.RoundedBox(8, 0, 0, w, h, Color(15, 10, 28, 180 + hf * 75))
        surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 80 + hf * 120)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        
        local arrow = self.ShowingCards and "<" or ">"
        draw.SimpleText(arrow, "OpiumUI_Header", w/2, h/2, ColorAlpha(self.T.AccentGold, 180 + hf * 75), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    self.ArrowBtn.DoClick = function()
        surface.PlaySound("UI/buttonclick.wav")
        self.ShowingCards = not self.ShowingCards
    end

    -- Gacha Card Collection Panel (slides in from right)
    self.CardCollection = vgui.Create("DPanel", self)
    self.CardCollection:SetZPos(50)
    self.CardCollection.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(8, 4, 16, 240))
        
        surface.SetMaterial(gradUpMat)
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 10)
        surface.DrawTexturedRect(0, 0, w, h)
        
        self.T:DrawTextShadow("COLLECTION", "OpiumUI_Header", w/2, 25, self.T.AccentGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2)
        
        local cards = OPIUM_UI.GachaCards or {}
        local maxCards = OPIUM_UI.GachaMaxCards or 20
        local countText = #cards .. " / " .. maxCards
        self.T:DrawTextShadow(countText, "OpiumUI_SubHeader", w/2, 55, self.T.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 50)
        surface.DrawRect(20, 70, w - 40, 1)
    end
    
    -- Cards scroll inside collection
    self.CardScroll = vgui.Create("DScrollPanel", self.CardCollection)
    self.CardScroll:SetPos(10, 80)
    self.CardScroll.Paint = function() end
    
    local cbar = self.CardScroll:GetVBar()
    cbar:SetWide(4)
    cbar:SetHideButtons(true)
    cbar.Paint = function(pnl, w, h)
        surface.SetDrawColor(OPIUM_UI.Theme.Surface.r, OPIUM_UI.Theme.Surface.g, OPIUM_UI.Theme.Surface.b, 100)
        surface.DrawRect(0, 0, w, h)
    end
    cbar.btnGrip.Paint = function(pnl, w, h)
        surface.SetDrawColor(OPIUM_UI.Theme.AccentGold.r, OPIUM_UI.Theme.AccentGold.g, OPIUM_UI.Theme.AccentGold.b, 150)
        draw.RoundedBox(2, 0, 0, w, h, Color(OPIUM_UI.Theme.AccentGold.r, OPIUM_UI.Theme.AccentGold.g, OPIUM_UI.Theme.AccentGold.b, 150))
    end
    
    self:PopulateGachaCards()

    -- Hook to refresh when gacha cards update
    hook.Add("OpiumUI_GachaCardsUpdated", self, function()
        if IsValid(self) then
            self:PopulateGachaCards()
        end
    end)

    -- Hook to refresh when inventory updates
    hook.Add("OpiumUI_InventoryUpdated", self, function()
        if IsValid(self) then
            self:PopulateSlots()
            self:PopulateEquippedWeapons()
        end
    end)
    
    -- Also refresh when weapons change (re-equip from inventory)
    hook.Add("Think", "OpiumUI_InvWeaponCheck", function()
        if not IsValid(self) then
            hook.Remove("Think", "OpiumUI_InvWeaponCheck")
            return
        end
        if not self:IsVisible() then return end
        
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        local weps = ply:GetWeapons()
        local count = 0
        local cfg = OPIUM_UI.Config.Inventory or {}
        local blacklist = cfg.BlacklistedWeapons or {}
        for _, wep in ipairs(weps) do
            if not table.HasValue(blacklist, wep:GetClass()) then
                count = count + 1
            end
        end
        
        if count ~= (self._lastWepCount or -1) then
            self._lastWepCount = count
            self:PopulateEquippedWeapons()
        end
    end)
end

function PANEL:OnRemove()
    hook.Remove("Think", "OpiumUI_InvWeaponCheck")
    hook.Remove("OpiumUI_GachaCardsUpdated", self)
end

function PANEL:PopulateEquippedWeapons()
    self.ActiveWeaponContainer:Clear()

    local ply = LocalPlayer()
    local plyWeapons = ply:GetWeapons()
    
    local cfg = OPIUM_UI.Config.Inventory or {}
    local blacklist = cfg.BlacklistedWeapons or {}
    local validWeapons = {}
    
    for _, wep in ipairs(plyWeapons) do
        local class = wep:GetClass()
        if not table.HasValue(blacklist, class) then
            table.insert(validWeapons, wep)
        end
    end

    if #validWeapons == 0 then
        local empty = self.ActiveWeaponContainer:Add("DLabel")
        empty:SetText("Aucune arme rangeable.")
        empty:SetFont("OpiumUI_Body")
        empty:SetTextColor(self.T.TextDim)
        empty:Dock(TOP)
        empty:SetContentAlignment(5)
        return
    end

    self.CurrentWeaponIndex = self.CurrentWeaponIndex or 1
    if self.CurrentWeaponIndex > #validWeapons then self.CurrentWeaponIndex = 1 end
    if self.CurrentWeaponIndex < 1 then self.CurrentWeaponIndex = #validWeapons end

    local wep = validWeapons[self.CurrentWeaponIndex]
    local class = wep:GetClass()
    local printName = wep:GetPrintName() or class
    if printName == "" then printName = class end
    
    local wCard = vgui.Create("DButton", self.ActiveWeaponContainer)
    wCard:Dock(FILL)
    wCard:SetText("")
    
    local wModel = wep.WorldModel or ""
    if wModel ~= "" then
        local mpnl = vgui.Create("DModelPanel", wCard)
        mpnl:Dock(FILL)
        mpnl:DockMargin(5, 5, 5, 60) -- Leave space at bottom for info
        mpnl:SetModel(wModel)
        mpnl:SetMouseInputEnabled(false)
        
        local mn, mx = mpnl.Entity:GetRenderBounds()
        local size = 0
        size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
        size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
        size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
        mpnl:SetFOV(45)
        mpnl:SetCamPos(Vector(size, size, size * 0.5))
        mpnl:SetLookAt((mn + mx) * 0.5)

        mpnl.LayoutEntity = function(self_mpnl, ent)
            if not IsValid(ent) or not ent.SetAngles then return end
            ent:SetAngles(Angle(0, CurTime() * 15, 0))
        end

        mpnl.Paint = function(p, w, h)
            -- Premium gradient background
            -- Base dark
            draw.RoundedBox(0, 0, 0, w, h, Color(8, 4, 16, 255))
            
            -- Bottom-up violet glow
            surface.SetMaterial(gradUpMat)
            surface.SetDrawColor(OPIUM_UI.Theme.Accent.r, OPIUM_UI.Theme.Accent.g, OPIUM_UI.Theme.Accent.b, 15)
            surface.DrawTexturedRect(0, 0, w, h)
            
            -- Bottom-up gold glow (stronger, lower half)
            surface.SetDrawColor(OPIUM_UI.Theme.AccentGold.r, OPIUM_UI.Theme.AccentGold.g, OPIUM_UI.Theme.AccentGold.b, 12)
            surface.DrawTexturedRect(0, h * 0.4, w, h * 0.6)
            
            -- Top-down subtle darkening
            surface.SetMaterial(gradDownMat)
            surface.SetDrawColor(0, 0, 0, 120)
            surface.DrawTexturedRect(0, 0, w, h * 0.5)
            
            -- Halftone Overlay
            if not halftoneMat:IsError() then
                surface.SetDrawColor(OPIUM_UI.Theme.AccentGold.r, OPIUM_UI.Theme.AccentGold.g, OPIUM_UI.Theme.AccentGold.b, 30)
                surface.SetMaterial(halftoneMat)
                local tileW = w / 64
                local tileH = h / 64
                surface.DrawTexturedRectUV(0, 0, w, h, 0, 0, tileW, tileH)
            end

            -- Render 3D model
            vgui.GetControlTable("DModelPanel").Paint(p, w, h)
        end
    end
    
    wCard.HoverFrac = 0
    wCard.Paint = function(pnl, w, h)
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 12)
        
        -- Outer Ad Border
        surface.SetDrawColor(self.T.Primary.r, self.T.Primary.g, self.T.Primary.b, 255)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        
        local infoH = 60
        local infoY = h - infoH
        
        -- Info Block Background
        surface.SetDrawColor(self.T.Background.r, self.T.Background.g, self.T.Background.b, 240)
        surface.DrawRect(0, infoY, w, infoH)
        
        -- Top Line
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 255)
        surface.DrawRect(0, infoY, w, 2)
        
        surface.SetDrawColor(self.T.Accent.r, self.T.Accent.g, self.T.Accent.b, 15)
        surface.DrawRect(0, infoY + 2, w, infoH - 2)
        
        -- Ad Details: JUST the name
        draw.SimpleText(printName, "OpiumUI_Header", w/2, infoY + (infoH/2), Color(255,255,255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        if pnl.HoverFrac > 0.01 then
            surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, pnl.HoverFrac * 255)
            surface.DrawOutlinedRect(0, 0, w, h, 2)
            
            draw.RoundedBox(0, 0, 0, w, h, Color(0,0,0, pnl.HoverFrac * 150))
            draw.SimpleText("Stocker (Clic Droit)", "OpiumUI_Header", w/2, h/2, self.T.AccentGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    
    wCard.DoRightClick = function(pnl)
        net.Start("OpiumUI_InvStoreWeapon")
        net.WriteString(class)
        net.SendToServer()
        surface.PlaySound("UI/buttonclick.wav")
        timer.Simple(0.2, function()
            if IsValid(self) then self:PopulateEquippedWeapons() end
        end)
    end
    wCard.DoClick = wCard.DoRightClick

    -- Navigation Buttons
    if #validWeapons > 1 then
        local btnLeft = vgui.Create("DButton", wCard)
        btnLeft:SetText("")
        btnLeft:SetSize(40, 40)
        btnLeft.Paint = function(pnl, w, h)
            if pnl:IsHovered() then draw.RoundedBox(0, 0, 0, w, h, Color(255,255,255,30)) end
            draw.SimpleText("◄", "OpiumUI_Header", w/2, h/2 - 2, self.T.AccentGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        btnLeft.DoClick = function()
            self.CurrentWeaponIndex = self.CurrentWeaponIndex - 1
            self:PopulateEquippedWeapons()
        end

        local btnRight = vgui.Create("DButton", wCard)
        btnRight:SetText("")
        btnRight:SetSize(40, 40)
        btnRight.Paint = function(pnl, w, h)
            if pnl:IsHovered() then draw.RoundedBox(0, 0, 0, w, h, Color(255,255,255,30)) end
            draw.SimpleText("►", "OpiumUI_Header", w/2, h/2 - 2, self.T.AccentGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        btnRight.DoClick = function()
            self.CurrentWeaponIndex = self.CurrentWeaponIndex + 1
            self:PopulateEquippedWeapons()
        end

        -- Position buttons dynamically when the card lays out
        wCard.PerformLayout = function(p, w, h)
            btnLeft:SetPos(10, (h - 60) / 2 - 20)
            btnRight:SetPos(w - 50, (h - 60) / 2 - 20)
        end
    end
end

function PANEL:PopulateSlots()
    local cfg = OPIUM_UI.Config.Inventory or { Columns = 5, SlotCount = 25 }
    local cols = 4 -- Exactly 4 columns per row
    local slotCount = cfg.SlotCount or 36

    if IsValid(self.GridContainer) then self.GridContainer:Remove() end

    self.GridContainer = vgui.Create("DIconLayout", self.Grid)
    self.GridContainer:Dock(FILL)
    self.GridContainer:SetSpaceY(5)
    self.GridContainer:SetSpaceX(5)

    local invData = OPIUM_UI.Inventories or {}
    local itemsList = {}
    -- Convert dictionary of stored weapons to an array for the grid
    for id, data in pairs(invData) do
        table.insert(itemsList, data)
    end

    for i = 1, slotCount do
        local slot = self.GridContainer:Add("OpiumUI_ItemSlot")
        slot:SetSlotIndex(i)
        
        local space = 5
        -- Outer wrapper total width = ScrW - EquippedPanel width (0.22) - Margins (40 left, 20 right)
        local totalOuter = ScrW() - (ScrW() * 0.22) - 60
        -- GridWrapper width = Outer width but we locked it to ScrW() * 0.28 in PerformLayout
        local wrapperW = ScrW() * 0.28
        -- Grid ScrollPanel width = Wrapper - Margins (25 left, 25 right)
        local gridW = wrapperW - 50
        -- Subtract scrollbar width + extra safe padding
        local safeGridW = gridW - 20
        
        local w = math.floor((safeGridW - (space * (cols - 1))) / cols)
        
        slot:SetSize(w, w) -- Perfectly square

        local itemData = itemsList[i]
        if itemData then
            -- Fetch weapon info
            local wepTable = weapons.Get(itemData.id)
            local printName = wepTable and wepTable.PrintName or itemData.id
            if printName == "" then printName = itemData.id end
            local wepModel = wepTable and wepTable.WorldModel or nil
            
            slot:SetItem({
                id = itemData.id,
                name = printName,
                quantity = itemData.quantity or 1,
                model = wepModel,
            })
        end
    end
end

function PANEL:PopulateGachaCards()
    if not IsValid(self.CardScroll) then return end
    self.CardScroll:Clear()
    
    local cards = OPIUM_UI.GachaCards or {}
    
    if #cards == 0 then
        local empty = vgui.Create("DLabel", self.CardScroll)
        empty:SetText("Aucune carte")
        empty:SetFont("OpiumUI_Body")
        empty:SetTextColor(self.T.TextDim)
        empty:Dock(TOP)
        empty:DockMargin(10, 30, 10, 10)
        empty:SetContentAlignment(5)
        empty:SetTall(40)
        return
    end
    
    -- Clone table so we don't modify the global structure.
    local displayCards = {}
    for i, c in ipairs(cards) do
        local clone = table.Copy(c)
        clone.original_index = i
        table.insert(displayCards, clone)
    end

    -- Sort cards by rarity (least to most)
    table.sort(displayCards, function(a, b)
        local rA = RARITY_RANKS[a.rarity] or 1
        local rB = RARITY_RANKS[b.rarity] or 1
        if rA == rB then return (a.time or 0) < (b.time or 0) end
        return rA < rB
    end)
    
    local currentRarity = nil
    local currentGrid = nil
    
    for _, card in ipairs(displayCards) do
        local rarity = card.rarity or "common"
        local col = RARITY_COLORS[rarity] or RARITY_COLORS.common
        local name = RARITY_NAMES[rarity] or "Commun"
        local originalIndex = card.original_index
        
        if rarity ~= currentRarity then
            currentRarity = rarity
            
            -- Category Header
            local header = vgui.Create("DPanel", self.CardScroll)
            header:Dock(TOP)
            header:DockMargin(10, 15, 10, 10)
            header:SetTall(30)
            header.Paint = function(pnl, w, h)
                self.T:DrawTextShadow(name, "OpiumUI_Body", 10, h/2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                
                -- Beautiful horizontal line
                surface.SetDrawColor(col.r, col.g, col.b, 150)
                surface.DrawRect(120, h/2, w - 130, 1)
                
                surface.SetMaterial(gradUpMat)
                surface.SetDrawColor(col.r, col.g, col.b, 15)
                surface.DrawTexturedRect(0, 0, w, h)
            end
            
            -- New Grid for this category
            currentGrid = vgui.Create("DIconLayout", self.CardScroll)
            currentGrid:Dock(TOP)
            currentGrid:DockMargin(10, 0, 10, 10)
            currentGrid:SetSpaceX(8)
            currentGrid:SetSpaceY(8)
        end
        
        local cardPanel = vgui.Create("DPanel", currentGrid)
        cardPanel:SetSize(100, 140)
        cardPanel.HoverFrac = 0
        cardPanel.RarityIcon = OPIUM_UI.GachaAnim and OPIUM_UI.GachaAnim:GetRarityIcon(rarity) or nil
        cardPanel.Paint = function(pnl, w, h)
            local isHov = pnl:IsHovered() or pnl.ChildHovered
            pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, isHov and 1 or 0, 12)
            local hf = pnl.HoverFrac
            
            -- Card background
            draw.RoundedBox(6, 0, 0, w, h, Color(12, 8, 24, 230))
            
            -- Rarity glow (static, no pulse)
            local glowAlpha = 25 + hf * 40
            surface.SetMaterial(gradUpMat)
            surface.SetDrawColor(col.r, col.g, col.b, glowAlpha)
            surface.DrawTexturedRect(0, 0, w, h)
            
            -- Border (rarity color)
            surface.SetDrawColor(col.r, col.g, col.b, 120 + hf * 135)
            surface.DrawOutlinedRect(0, 0, w, h, 2)
            
            -- Top accent line
            draw.RoundedBoxEx(6, 0, 0, w, 4, ColorAlpha(col, 180 + hf * 75), true, true, false, false)
            
            -- Card number
            draw.SimpleText("#" .. originalIndex, "OpiumUI_Tag", 8, 14, ColorAlpha(self.T.TextDim, 150), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- Rarity icon image (from gacha card_rarity assets)
            local iconMat = pnl.RarityIcon
            if iconMat and not iconMat:IsError() then
                local iconSize = 48 + hf * 6
                local ix = w/2 - iconSize/2
                local iy = h * 0.3 - iconSize/2 + 8
                surface.SetDrawColor(col.r, col.g, col.b, 200 + hf * 55)
                surface.SetMaterial(iconMat)
                surface.DrawTexturedRect(ix, iy, iconSize, iconSize)
            end
            
            -- Rarity name (shift up slightly on hover to make room for sell button)
            local nameY = h - 20 - (hf * 15)
            draw.SimpleText(name, "OpiumUI_Tag", w/2, nameY, ColorAlpha(col, 180 + hf * 75), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- Custom Sell Button (only fully visible on card hover)
        local btnSell = vgui.Create("DButton", cardPanel)
        btnSell:SetSize(80, 24)
        btnSell:SetPos(10, 140 - 28)
        btnSell:SetText("")
        btnSell.HoverFrac = 0
        btnSell.Paint = function(btn, w, h)
            -- Use parent's hover fraction for smooth slide up
            local parentHf = cardPanel.HoverFrac
            if parentHf < 0.01 then return end -- Don't draw if not hovered

            btn.HoverFrac = OPIUM_UI.Anim:SmoothLerp(btn.HoverFrac, btn:IsHovered() and 1 or 0, 15)
            local hf = btn.HoverFrac
            
            local alphaOffset = parentHf * 255
            
            -- Base bg
            draw.RoundedBox(4, 0, 0, w, h, Color(25, 8, 8, alphaOffset * 0.8 + hf * 50))
            
            -- Border
            surface.SetDrawColor(self.T.Danger.r, self.T.Danger.g, self.T.Danger.b, alphaOffset * 0.4 + hf * 100)
            surface.DrawOutlinedRect(0, 0, w, h, 1)

            -- Get price from config
            local cfg = OPIUM_UI.Config.Gacha or {}
            local prices = cfg.CardSellPrices or { common=100, rare=500, epic=2000, legend=8000, transcendent=50000 }
            local price = prices[rarity] or 100
            
            local priceText = DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(price) or ("$" .. price)
            
            -- Shimmer on hover
            if hf > 0.05 then
                local D = OPIUM_UI.Draw
                D:SweepLine(0, 0, w, h, ColorAlpha(self.T.Danger, hf * 35), 1.5, 2, 10, 0.4)
            end
            
            draw.SimpleText("Vendre " .. priceText, "OpiumUI_Small", w/2, h/2 - 1, ColorAlpha(self.T.Danger, alphaOffset * 0.8 + hf * 50), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        btnSell.OnCursorEntered = function(s) cardPanel.ChildHovered = true end
        btnSell.OnCursorExited = function(s) cardPanel.ChildHovered = false end
        
        btnSell.DoClick = function()
            surface.PlaySound("UI/buttonclick.wav")
            net.Start("OpiumUI_SellGachaCard")
            net.WriteUInt(originalIndex, 16)
            net.SendToServer()
        end
    end
end

function PANEL:PerformLayout(w, h)
    -- Animate the swipe
    if self.SwipeFrac == nil then self.SwipeFrac = 0 end
    local target = self.ShowingCards and 1 or 0
    self.SwipeFrac = OPIUM_UI.Anim:SmoothLerp(self.SwipeFrac, target, 8)
    
    local collW = w * 0.55
    local slideOffset = self.SwipeFrac * collW
    
    -- Slide existing panels left together
    if IsValid(self.EquippedPanel) then
        self.EquippedPanel:SetPos(-slideOffset + 40, 100)
        self.EquippedPanel:SetWide(ScrW() * 0.22)
    end
    
    if IsValid(self.GridOuter) then
        local gox, goy = self.GridOuter:GetPos()
        self.GridOuter:SetPos(-slideOffset, goy or 0)
    end
    
    -- Arrow button: aligned with collection panel top
    if IsValid(self.ArrowBtn) then
        local arrowX = w - 55 - slideOffset
        self.ArrowBtn:SetPos(arrowX, 80)
    end
    
    -- Card collection slides in from right  
    if IsValid(self.CardCollection) then
        local collX = w - slideOffset
        self.CardCollection:SetPos(collX, 80)
        self.CardCollection:SetSize(collW, h - 100)
        
        if IsValid(self.CardScroll) then
            self.CardScroll:SetSize(collW - 20, h - 190)
        end
    end
end

function PANEL:Think()
    -- Continuously layout for smooth animation
    if self.ShowingCards ~= nil then
        self:InvalidateLayout()
    end
end

function PANEL:Paint(w, h)
    -- Handled by wrappers
end

vgui.Register("OpiumUI_InventoryPanel", PANEL, "DPanel")

-- Network synchronization from Server to Client
net.Receive("OpiumUI_InvSync", function()
    local count = net.ReadUInt(8)
    OPIUM_UI.Inventories = {}

    for i = 1, count do
        local class = net.ReadString()
        local clip1 = net.ReadInt(16)
        local clip2 = net.ReadInt(16)

        OPIUM_UI.Inventories[class] = {
            id = class,
            clip1 = clip1,
            clip2 = clip2,
            quantity = 1
        }
    end

    hook.Run("OpiumUI_InventoryUpdated")
end)

-- Gacha card collection sync from server
OPIUM_UI.GachaCards = OPIUM_UI.GachaCards or {}
OPIUM_UI.GachaMaxCards = 20

net.Receive("OpiumUI_SyncGachaCards", function()
    local count = net.ReadUInt(8)
    local maxCards = net.ReadUInt(8)
    OPIUM_UI.GachaMaxCards = maxCards
    OPIUM_UI.GachaCards = {}

    for i = 1, count do
        local rarity = net.ReadString()
        local timestamp = net.ReadUInt(32)
        table.insert(OPIUM_UI.GachaCards, {
            rarity = rarity,
            time = timestamp,
        })
    end

    hook.Run("OpiumUI_GachaCardsUpdated")
end)
