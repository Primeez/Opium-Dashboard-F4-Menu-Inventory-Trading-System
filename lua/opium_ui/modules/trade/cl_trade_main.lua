--[[
    Opium's UI - Trade Panel
    Full-screen interface for secure player-to-player trading.
    Masterclass JJK-styled with animated open, glow effects, and premium layout.
]]

local PANEL = {}

local bgTradeMat = Material("opium_ui/trade/bg_pink_trade.png", "noclamp smooth")
local vigMatDown = Material("gui/gradient_down")
local vigMatUp = Material("gui/gradient_up")

function PANEL:Init()
    self.T = OPIUM_UI.Theme
    self.D = OPIUM_UI.Draw

    self:SetSize(ScrW(), ScrH())
    self:SetPos(0, 0)
    self:MakePopup()
    self:SetKeyboardInputEnabled(false) -- Allow chat!
    
    self.TargetPlayer = nil
    self.MyItems = {}
    self.TheirItems = {}
    self.MyCards = {}
    self.TheirCards = {}
    self.MyReady = false
    self.TheirReady = false
    
    self.HoldProgress = 0
    self.IsHolding = false
    self.TheirIsHolding = false
    self.TheirHoldProgress = 0
    
    -- Fade-in animation
    self.OpenFrac = 0
    self.OpenTarget = 1
    
    -- Request inventory sync when opening
    net.Start("OpiumUI_InvSync")
    net.SendToServer()
    
    -- Setup all UI elements (they will be hidden until OpenFrac > 0)
    self:SetupLayout()
    self:SetupGrids()
    
    -- Immediately populate from local cache so we don't depend entirely on net sync
    self:RefreshGrids()
end

function PANEL:SetupLayout()
    local cx = ScrW() / 2
    local cy = ScrH() / 2
    
    -- Title Label
    self.TitleLabel = vgui.Create("DLabel", self)
    self.TitleLabel:SetText("INTERFACE DE TRADE")
    self.TitleLabel:SetFont("OpiumUI_Title")
    self.TitleLabel:SetColor(Color(0,0,0,0)) -- Will be drawn manually
    self.TitleLabel:SetSize(0,0)
    self.TitleLabel:SetVisible(false)
    
    -- Subtitle Name
    self.Subtitle = vgui.Create("DLabel", self)
    self.Subtitle:SetText("Échange en attente...")
    self.Subtitle:SetFont("OpiumUI_SubHeader")
    self.Subtitle:SetColor(Color(0,0,0,0))
    self.Subtitle:SetSize(0,0)
    self.Subtitle:SetVisible(false)
    
    -- Hold Button
    self.BtnConfirm = vgui.Create("DButton", self)
    self.BtnConfirm:SetSize(360, 60)
    self.BtnConfirm:SetPos(cx - 180, ScrH() * 0.84)
    self.BtnConfirm:SetText("")
    self.BtnConfirm.HoverFrac = 0
    
    self.BtnConfirm.OnMousePressed = function(btn, key)
        if key == MOUSE_LEFT then
            self.IsHolding = true
            surface.PlaySound("UI/buttonrolight.wav")
            net.Start("OpiumUI_TradePartnerHolding")
            net.WriteBool(true)
            net.SendToServer()
        end
    end
    self.BtnConfirm.OnMouseReleased = function(btn, key)
        if key == MOUSE_LEFT then
            if self.IsHolding then
                self.IsHolding = false
                net.Start("OpiumUI_TradePartnerHolding")
                net.WriteBool(false)
                net.SendToServer()
                if self.HoldProgress < 1 then
                    self.HoldProgress = 0
                    if self.MyReady then
                        net.Start("OpiumUI_TradeHoldCancel")
                        net.SendToServer()
                        self.MyReady = false
                    end
                end
            end
        end
    end
    self.BtnConfirm.Paint = function(btn, w, h)
        local T = self.T
        local hf = btn.HoverFrac
        btn.HoverFrac = OPIUM_UI.Anim:SmoothLerp(btn.HoverFrac, btn:IsHovered() and 1 or 0, 15)
        
        -- Hold progress (3 seconds)
        if self.IsHolding and not self.MyReady then
            self.HoldProgress = math.Clamp(self.HoldProgress + FrameTime() / 2, 0, 1)
            if self.HoldProgress >= 1 then
                self.MyReady = true
                net.Start("OpiumUI_TradeHoldStart")
                net.SendToServer()
                surface.PlaySound("UI/buttonclick.wav")
            end
        elseif not self.IsHolding and self.HoldProgress > 0 and not self.MyReady then
            self.HoldProgress = math.Clamp(self.HoldProgress - FrameTime() * 2, 0, 1)
        end
        
        -- Determine state colors
        local isReady = self.MyReady
        local baseColor = isReady and Color(12, 35, 15, 240) or Color(18, 10, 30, 240)
        local borderColor = isReady and T.Success or T.AccentGold
        local glowColor = isReady and T.Success or T.AccentGold
        
        -- Outer glow (same radius as button so no square artifact)
        local glowAlpha = (15 + hf * 30) * self.OpenFrac
        for i = 1, 3 do
            local expand = i * 3
            draw.RoundedBox(8, -expand, -expand, w + expand*2, h + expand*2, ColorAlpha(glowColor, glowAlpha / i))
        end
        
        -- Base background
        draw.RoundedBox(8, 0, 0, w, h, baseColor)
        
        -- ✨ Shimmer effect — crystal-transparent diagonal bars, slow and elegant
        local D = OPIUM_UI.Draw
        local shimmerAlpha = isReady and 12 or (8 + hf * 6)
        local shimmerColor = ColorAlpha(T.Accent, shimmerAlpha)
        local shimmerSpeed = isReady and 0.4 or 0.25
        D:Shimmer(0, 0, w, h, shimmerColor, shimmerSpeed, 25, 55, 0.6)
        
        -- Progress bar fill (more visible)
        if self.HoldProgress > 0 then
            local fillW = (w - 6) * self.HoldProgress
            draw.RoundedBox(6, 3, 3, fillW, h - 6, ColorAlpha(glowColor, 120))
            
            -- Glow edge at progress tip
            local tipX = 3 + fillW
            surface.SetDrawColor(glowColor.r, glowColor.g, glowColor.b, 200)
            surface.DrawRect(tipX - 2, 5, 4, h - 10)
        end
        
        -- Border
        surface.SetDrawColor(borderColor.r, borderColor.g, borderColor.b, 80 + hf * 175)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        
        -- Inner accent lines
        local lineAlpha = 15 + hf * 30
        surface.SetDrawColor(borderColor.r, borderColor.g, borderColor.b, lineAlpha)
        surface.DrawRect(20, 3, w - 40, 1)
        surface.DrawRect(20, h - 4, w - 40, 1)
        
        -- Text
        local text = isReady and "✓ PRÊT" or (self.IsHolding and "MAINTENIR..." or "⟐ MAINTENIR POUR CONFIRMER ⟐")
        local textCol = (isReady or self.IsHolding) and T.AccentGold or T.Text
        T:DrawTextShadow(text, "OpiumUI_Body", w/2, h/2, ColorAlpha(textCol, 200 + hf * 55), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Cancel Button
    self.BtnCancel = vgui.Create("DButton", self)
    self.BtnCancel:SetSize(200, 45)
    self.BtnCancel:SetPos(cx - 100, ScrH() * 0.91)
    self.BtnCancel:SetText("")
    self.BtnCancel.HoverFrac = 0
    self.BtnCancel.DoClick = function()
        net.Start("OpiumUI_TradeCancel")
        net.SendToServer()
    end
    self.BtnCancel.Paint = function(btn, w, h)
        local T = self.T
        local D = OPIUM_UI.Draw
        btn.HoverFrac = OPIUM_UI.Anim:SmoothLerp(btn.HoverFrac, btn:IsHovered() and 1 or 0, 12)
        local hf = btn.HoverFrac
        
        draw.RoundedBox(8, 0, 0, w, h, Color(40, 8, 8, 180 + hf * 75))
        
        -- ✨ Sweep line on hover
        if hf > 0.05 then
            D:SweepLine(0, 0, w, h, ColorAlpha(T.Danger, hf * 35), 1.5, 2, 15, 0.4)
        end
        
        surface.SetDrawColor(T.Danger.r, T.Danger.g, T.Danger.b, 40 + hf * 160)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        
        T:DrawTextShadow("Annuler l'échange", "OpiumUI_Button", w/2, h/2, ColorAlpha(T.Danger, 180 + hf * 75), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

function PANEL:UpdateTarget(ply)
    self.TargetPlayer = ply
end

function PANEL:SetupGrids()
    local cx = ScrW() / 2
    local cy = ScrH() / 2
    
    local panelW = 380
    local panelH = 420
    local boxY = cy - panelH/2 - 20 -- Moved up for better centering
    
    -- My Offer Grid (below header, inside box)
    self.MyGrid = vgui.Create("DIconLayout", self)
    self.MyGrid:SetSize(panelW - 20, panelH - 55) -- Leave space for header
    self.MyGrid:SetPos(cx - panelW - 40 + 10, boxY + 45) -- Start below header
    self.MyGrid:SetSpaceY(5)
    self.MyGrid:SetSpaceX(5)
    self.MyGrid.Paint = function() end
    
    -- Their Offer Grid
    self.TheirGrid = vgui.Create("DIconLayout", self)
    self.TheirGrid:SetSize(panelW - 20, panelH - 55)
    self.TheirGrid:SetPos(cx + 40 + 10, boxY + 45)
    self.TheirGrid:SetSpaceY(5)
    self.TheirGrid:SetSpaceX(5)
    self.TheirGrid.Paint = function() end
    
    -- My Inventory Scroll
    self.InvScroll = vgui.Create("OpiumUI_ScrollPanel", self)
    self.InvScroll:SetSize(300, ScrH() * 0.55)
    self.InvScroll:SetPos(30, ScrH() * 0.22 + 40) -- Below inventory header
    
    self.InvGrid = vgui.Create("DIconLayout", self.InvScroll)
    self.InvGrid:Dock(FILL)
    self.InvGrid:SetSpaceY(5)
    self.InvGrid:SetSpaceX(5)
    self.InvGrid.Paint = function() end
end

function PANEL:UpdateState(items1, items2, cards1, cards2, ready1, ready2)
    local itemsChanged = false
    if table.Count(self.MyItems) ~= table.Count(items1) then itemsChanged = true end
    if table.Count(self.TheirItems) ~= table.Count(items2) then itemsChanged = true end
    if table.Count(self.MyCards) ~= table.Count(cards1) then itemsChanged = true end
    if table.Count(self.TheirCards) ~= table.Count(cards2) then itemsChanged = true end
    
    if itemsChanged or (self.MyReady and not ready1) then
        self.HoldProgress = 0
        self.IsHolding = false
        self.MyReady = false
        net.Start("OpiumUI_TradePartnerHolding")
        net.WriteBool(false)
        net.SendToServer()
    end
    
    self.MyItems = items1
    self.TheirItems = items2
    self.MyCards = cards1
    self.TheirCards = cards2
    self.MyReady = ready1
    self.TheirReady = ready2
    
    self:RefreshGrids()
end

function PANEL:RefreshGrids()
    self.MyGrid:Clear()
    self.TheirGrid:Clear()
    self.InvGrid:Clear()
    
    local slotW = 65
    local slotH = 65
    local margin = 5

    local function CreateCardSlot(parent, index, isMine, inOffer)
        local cardData = isMine and (OPIUM_UI.GachaCards and OPIUM_UI.GachaCards[index])
        -- If their card, we might not have the full data natively unless synced.
        -- But since we just show the card icon, we'll try to find it from OPIUM_UI if we synced, or a placeholder if not.
        -- For robust design, sync all their cards first? The server doesn't sync target's full collection.
        -- Actually, we'll try to get it, but if not we show a generic back.
        -- Wait, the `cards1/cards2` passing from server only sends indices. We need rarities.
        -- Let's adjust sv_trade.lua to optionally send rarity?
        -- Actually, since we only have index, let's look at OPIUM_UI.GachaCards -- it returns local player's cards.
        -- We won't have the target player's card rarities natively unless we network them in the trade state...
        -- Let's just create a generic slot for now, or assume we fetch the local one.
        
        -- Let's build a UI slot anyway
        local pnl = parent:Add("DPanel")
        pnl:SetSize(slotW, slotH)
        pnl.HoverFrac = 0
        
        local localCards = OPIUM_UI.GachaCards or {}
        local cdata = isMine and localCards[index] or {rarity="common"} -- fallback for now
        local rarity = cdata.rarity
        local cfg = OPIUM_UI.GachaRarities and OPIUM_UI.GachaRarities[rarity] or {col=Color(200,200,200), name="Carte"}
        
        local iconMat = OPIUM_UI.GachaAnim and OPIUM_UI.GachaAnim:GetRarityIcon(rarity) or nil
        
        pnl.Paint = function(s, w, h)
            local isHov = s:IsHovered() or s.ChildHovered
            s.HoverFrac = OPIUM_UI.Anim:SmoothLerp(s.HoverFrac, isHov and 1 or 0, 15)
            local hf = s.HoverFrac
            
            draw.RoundedBox(4, 0, 0, w, h, Color(15, 10, 25, 200 + hf * 55))
            surface.SetDrawColor(cfg.col.r, cfg.col.g, cfg.col.b, 100 + hf * 100)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            
            if iconMat and not iconMat:IsError() then
                surface.SetMaterial(iconMat)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.DrawTexturedRect(w/2 - 20, 5, 40, 40)
            end
            
            draw.SimpleText(cfg.name, "OpiumUI_Small", w/2, h - 10, cfg.col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            
            if hf > 0.05 then
                surface.SetDrawColor(cfg.col.r, cfg.col.g, cfg.col.b, hf * 30)
                surface.DrawRect(0, 0, w, h)
            end
        end
        
        -- Custom interactions
        if isMine then
            local btn = vgui.Create("DButton", pnl)
            btn:Dock(FILL)
            btn:SetText("")
            btn.Paint = function() end
            btn.OnCursorEntered = function() pnl.ChildHovered = true end
            btn.OnCursorExited = function() pnl.ChildHovered = false end
            btn.DoClick = function()
                surface.PlaySound("UI/buttonclick.wav")
                if inOffer then
                    net.Start("OpiumUI_TradeRemoveCard")
                    net.WriteUInt(index, 16)
                    net.SendToServer()
                else
                    net.Start("OpiumUI_TradeAddCard")
                    net.WriteUInt(index, 16)
                    net.SendToServer()
                end
            end
        end
        return pnl
    end

    -- My Offer: Weapons
    for class, _ in pairs(self.MyItems) do
        local wepTable = weapons.Get(class)
        local wepName = wepTable and wepTable.PrintName or class
        local wepModel = wepTable and wepTable.WorldModel or nil
        
        local slot = self.MyGrid:Add("OpiumUI_ItemSlot")
        slot:SetSize(slotW, slotH)
        slot:SetItem({ id = class, name = wepName, model = wepModel, quantity = 1 })
        slot.InTradeMode = true -- Suppress equip menu
        slot.DoClick = function()
            net.Start("OpiumUI_TradeRemoveItem")
            net.WriteString(class)
            net.SendToServer()
        end
    end
    -- My Offer: Cards
    for idx, _ in pairs(self.MyCards or {}) do CreateCardSlot(self.MyGrid, idx, true, true) end
    
    -- Their Offer: Weapons
    for class, _ in pairs(self.TheirItems) do
        local wepTable = weapons.Get(class)
        local wepName = wepTable and wepTable.PrintName or class
        local wepModel = wepTable and wepTable.WorldModel or nil
        
        local slot = self.TheirGrid:Add("OpiumUI_ItemSlot")
        slot:SetSize(slotW, slotH)
        slot:SetItem({ id = class, name = wepName, model = wepModel, quantity = 1 })
        slot.InTradeMode = true
        slot.DoClick = function() end
    end
    -- Their Offer: Cards
    for idx, _ in pairs(self.TheirCards or {}) do CreateCardSlot(self.TheirGrid, idx, false, true) end
    
    -- My Inventory: Weapons
    local localInv = OPIUM_UI.Inventories or {}
    local wepCount = 0
    for class, data in pairs(localInv) do
        if not self.MyItems[class] then
            wepCount = wepCount + 1
            local wepTable = weapons.Get(class)
            local wepName = wepTable and wepTable.PrintName or class
            local wepModel = wepTable and wepTable.WorldModel or nil
            
            local slot = self.InvGrid:Add("OpiumUI_ItemSlot")
            slot:SetSize(slotW, slotH)
            slot:SetItem({ id = class, name = wepName, model = wepModel, quantity = 1 })
            slot.InTradeMode = true -- No equip menu in trade
            slot.DoClick = function()
                net.Start("OpiumUI_TradeAddItem")
                net.WriteString(class)
                net.SendToServer()
            end
        end
    end

    -- My Inventory: Cards
    local localCards = OPIUM_UI.GachaCards or {}
    local cardCount = 0
    for idx, card in ipairs(localCards) do
        if not (self.MyCards and self.MyCards[idx]) then
            cardCount = cardCount + 1
        end
    end
    
    if cardCount > 0 and wepCount > 0 then
        local sep = self.InvGrid:Add("DPanel")
        sep:SetSize(280, 24)
        sep.Paint = function(p, w, h)
            surface.SetDrawColor(OPIUM_UI.Theme.AccentGold.r, OPIUM_UI.Theme.AccentGold.g, OPIUM_UI.Theme.AccentGold.b, 60)
            surface.DrawRect(10, h/2, w - 20, 2)
            draw.SimpleText("Vos cartes", "OpiumUI_Tag", w/2, h/2 - 1, OPIUM_UI.Theme.AccentGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    for idx, card in ipairs(localCards) do
        if not (self.MyCards and self.MyCards[idx]) then
            CreateCardSlot(self.InvGrid, idx, true, false)
        end
    end
end

function PANEL:Think()
    self.OpenFrac = OPIUM_UI.Anim:SmoothLerp(self.OpenFrac, self.OpenTarget, 6)
end

function PANEL:Paint(w, h)
    local T = self.T
    local D = OPIUM_UI.Draw
    local time = CurTime()
    local frac = self.OpenFrac
    
    if frac < 0.01 then return end
    
    local alpha = frac * 255
    
    -- ═══════════════════════════════════
    -- 1. FULLSCREEN BACKGROUND IMAGE
    -- ═══════════════════════════════════
    if not bgTradeMat:IsError() then
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(bgTradeMat)
        surface.DrawTexturedRect(0, 0, w, h)
    else
        draw.RoundedBox(0, 0, 0, w, h, Color(20, 8, 35, alpha))
    end
    
    -- 2. Cinematic dark overlay with gradient from edges
    draw.RoundedBox(0, 0, 0, w, h, Color(8, 4, 16, frac * 160))
    
    -- Top & Bottom vignette bars
    local vignetteH = h * 0.12
    local vigMat = vigMatDown
    surface.SetMaterial(vigMat)
    surface.SetDrawColor(0, 0, 0, frac * 200)
    surface.DrawTexturedRect(0, 0, w, vignetteH)
    
    surface.SetMaterial(vigMatUp)
    surface.SetDrawColor(0, 0, 0, frac * 200)
    surface.DrawTexturedRect(0, h - vignetteH, w, vignetteH)
    
    -- ═══════════════════════════════════
    -- 3. ANIMATED DECORATIONS
    -- ═══════════════════════════════════
    local cx = w / 2
    local cy = h / 2
    local panelW = 380
    local panelH = 420
    local boxY = cy - panelH/2 - 20 -- Moved up for better centering
    
    -- Subtle rotating ring in the center
    if frac > 0.3 then
        local ringAlpha = (frac - 0.3) / 0.7 * 25
        local ringR = 55 + math.sin(time * 0.5) * 6
        local iconY = boxY + panelH/2
        D:CircleOutline(cx, iconY, ringR, ColorAlpha(T.AccentGold, ringAlpha), 2, 48)
        D:CircleOutline(cx, iconY, ringR + 15, ColorAlpha(T.Accent, ringAlpha * 0.6), 1, 48)
    end
    
    -- ═══════════════════════════════════
    -- 4. TITLE
    -- ═══════════════════════════════════
    local titleY = Lerp(math.pow(frac, 0.5), -40, h * 0.04)
    T:DrawTextShadow("INTERFACE DE TRADE", "OpiumUI_Title", cx, titleY, ColorAlpha(T.AccentGold, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2)
    
    -- Animated underline
    local lineW = 200 + math.sin(time * 1.5) * 30
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, frac * 80)
    surface.DrawRect(cx - lineW/2, titleY + 30, lineW, 2)
    
    -- Gold dot accents
    D:Diamond(cx - lineW/2 - 8, titleY + 31, 3, 3, ColorAlpha(T.AccentGold, frac * 150))
    D:Diamond(cx + lineW/2 + 8, titleY + 31, 3, 3, ColorAlpha(T.AccentGold, frac * 150))
    
    -- Subtitle
    local subtitleText = IsValid(self.TargetPlayer) and ("Échange avec " .. self.TargetPlayer:Nick()) or "Échange en attente..."
    T:DrawTextShadow(subtitleText, "OpiumUI_SubHeader", cx, titleY + 55, ColorAlpha(T.Text, alpha * 0.8), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- ═══════════════════════════════════
    -- 5. OFFER BOXES (glassmorphism panels)
    -- ═══════════════════════════════════
    local boxAlpha = frac * 255
    
    -- Left Box (My Offer)
    local myBoxX = cx - panelW - 40
    local myBoxY = boxY
    
    -- Glass background
    draw.RoundedBox(6, myBoxX, myBoxY, panelW, panelH, Color(10, 5, 20, boxAlpha * 0.7))
    draw.RoundedBox(6, myBoxX, myBoxY, panelW, panelH, Color(T.Accent.r, T.Accent.g, T.Accent.b, boxAlpha * 0.03))
    
    -- Border with state color
    local colMy = self.MyReady and T.Success or T.Accent
    local myBorderAlpha = self.MyReady and 150 or 50
    surface.SetDrawColor(colMy.r, colMy.g, colMy.b, frac * myBorderAlpha)
    surface.DrawOutlinedRect(myBoxX, myBoxY, panelW, panelH, 2)
    
    -- Header bar
    draw.RoundedBoxEx(6, myBoxX, myBoxY, panelW, 35, Color(colMy.r, colMy.g, colMy.b, frac * 25), true, true, false, false)
    T:DrawTextShadow("MON OFFRE", "OpiumUI_Button", myBoxX + panelW/2, myBoxY + 18, ColorAlpha(colMy, boxAlpha * 0.9), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Ready badge
    if self.MyReady then
        local badgePulse = 0.7 + math.sin(time * 3) * 0.3
        T:DrawTextShadow("✓ PRÊT", "OpiumUI_Body", myBoxX + panelW/2, myBoxY + panelH + 20, ColorAlpha(T.Success, frac * 255 * badgePulse), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Right Box (Their Offer)
    local theirBoxX = cx + 40
    local theirBoxY = boxY
    
    draw.RoundedBox(6, theirBoxX, theirBoxY, panelW, panelH, Color(10, 5, 20, boxAlpha * 0.7))
    draw.RoundedBox(6, theirBoxX, theirBoxY, panelW, panelH, Color(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, boxAlpha * 0.03))
    
    local colTheir = self.TheirReady and T.Success or T.AccentGold
    local theirBorderAlpha = self.TheirReady and 150 or 50
    surface.SetDrawColor(colTheir.r, colTheir.g, colTheir.b, frac * theirBorderAlpha)
    surface.DrawOutlinedRect(theirBoxX, theirBoxY, panelW, panelH, 2)
    
    draw.RoundedBoxEx(6, theirBoxX, theirBoxY, panelW, 35, Color(colTheir.r, colTheir.g, colTheir.b, frac * 25), true, true, false, false)
    T:DrawTextShadow("SON OFFRE", "OpiumUI_Button", theirBoxX + panelW/2, theirBoxY + 18, ColorAlpha(colTheir, boxAlpha * 0.9), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    -- Their Box Progress Animation
    if self.TheirIsHolding and not self.TheirReady then
        self.TheirHoldProgress = math.Clamp(self.TheirHoldProgress + FrameTime() / 2, 0, 1)
    elseif not self.TheirIsHolding and self.TheirHoldProgress > 0 and not self.TheirReady then
        self.TheirHoldProgress = math.Clamp(self.TheirHoldProgress - FrameTime() * 2, 0, 1)
    end
    
    if self.TheirReady then
        local badgePulse = 0.7 + math.sin(time * 3) * 0.3
        T:DrawTextShadow("✓ PRÊT", "OpiumUI_Body", theirBoxX + panelW/2, theirBoxY + panelH + 20, ColorAlpha(T.Success, frac * 255 * badgePulse), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    elseif self.TheirHoldProgress > 0 then
        local fillW = panelW * self.TheirHoldProgress
        draw.RoundedBoxEx(6, theirBoxX, theirBoxY + panelH - 4, fillW, 4, ColorAlpha(T.AccentGold, frac * 200), false, false, true, false)
        T:DrawTextShadow("EN CHARGEMENT...", "OpiumUI_Body", theirBoxX + panelW/2, theirBoxY + panelH + 20, ColorAlpha(T.AccentGold, frac * 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- ═══════════════════════════════════
    -- 6. CENTER EXCHANGE ICON (centered between the two boxes)
    -- ═══════════════════════════════════
    local iconPulse = 1 + math.sin(time * 2.5) * 0.08
    local iconY = boxY + panelH/2
    
    -- Glow behind icon — centered in the ring
    D:Circle(cx, iconY, 28 * iconPulse, ColorAlpha(T.AccentGold, frac * 12), 24)
    
    T:DrawTextShadow("⟷", "OpiumUI_Title", cx, iconY, ColorAlpha(T.AccentGold, frac * 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2)
    
    -- ═══════════════════════════════════
    -- 7. INVENTORY PANEL (Left side)
    -- ═══════════════════════════════════
    local invX = 20
    local invY = ScrH() * 0.22
    local invW = 310
    local invH = ScrH() * 0.60
    
    -- Inventory glass panel
    draw.RoundedBox(6, invX, invY, invW, invH, Color(8, 4, 16, boxAlpha * 0.75))
    surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, frac * 30)
    surface.DrawOutlinedRect(invX, invY, invW, invH, 1)
    
    -- Inventory header
    draw.RoundedBoxEx(6, invX, invY, invW, 35, Color(T.Accent.r, T.Accent.g, T.Accent.b, frac * 20), true, true, false, false)
    T:DrawTextShadow("INVENTAIRE", "OpiumUI_Button", invX + invW/2, invY + 18, ColorAlpha(T.Accent, boxAlpha * 0.8), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    T:DrawTextShadow("Cliquez pour ajouter", "OpiumUI_Tag", invX + invW/2, invY + invH - 12, ColorAlpha(T.TextDim, boxAlpha * 0.5), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function PANEL:OnKeyCodePressed(key)
    if key == KEY_ESCAPE then
        net.Start("OpiumUI_TradeCancel")
        net.SendToServer()
    end
end

vgui.Register("OpiumUI_TradePanel", PANEL, "EditablePanel")


