local PANEL = {}

local bgTradeMat = Material("opium_ui/trade/bg_pink_trade.png", "noclamp smooth")
local vigMatDown = Material("gui/gradient_down")
local vigMatUp = Material("gui/gradient_up")

local _tradeReadyBg = Color(12, 35, 15, 240)
local _tradeNormalBg = Color(18, 10, 30, 240)
local _tradeCancelBg = Color(35, 12, 12, 240)
local _tradeOverlayCol = Color(8, 4, 16, 0)
local _tradeFallbackBg = Color(20, 8, 35, 0)
local _tradeGlassCol = Color(10, 5, 20, 0)
local _tradeGlassAccentCol = Color(0, 0, 0, 0)
local _tradeCardCol = Color(15, 10, 25, 200)

function PANEL:Init()
    self.T = OPIUM_UI.Theme
    self.D = OPIUM_UI.Draw

    self:SetSize(ScrW(), ScrH())
    self:SetPos(0, 0)
    self:MakePopup()
    self:SetKeyboardInputEnabled(false) 
    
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
    
    self.OpenFrac = 0
    self.OpenTarget = 1
    
    net.Start("OpiumUI_InvSync")
    net.SendToServer()
    
    self:SetupLayout()
    self:SetupGrids()
    
    self:RefreshGrids()
end

function PANEL:SetupLayout()
    local cx = ScrW() / 2
    local cy = ScrH() / 2
    
    self.TitleLabel = vgui.Create("DLabel", self)
    self.TitleLabel:SetText(OPIUM_UI:Lang("trade_interface"))
    self.TitleLabel:SetFont("OpiumUI_Title")
    self.TitleLabel:SetColor(Color(0,0,0,0)) 
    self.TitleLabel:SetSize(0,0)
    self.TitleLabel:SetVisible(false)
    
    self.Subtitle = vgui.Create("DLabel", self)
    self.Subtitle:SetText(OPIUM_UI:Lang("trade_waiting") or "Échange en attente...")
    self.Subtitle:SetFont("OpiumUI_SubHeader")
    self.Subtitle:SetColor(Color(0,0,0,0))
    self.Subtitle:SetSize(0,0)
    self.Subtitle:SetVisible(false)
    
    self.BtnConfirm = vgui.Create("DButton", self)
    self.BtnConfirm:SetSize(360, 60)
    self.BtnConfirm:SetPos(cx - 180, ScrH() * 0.84)
    self.BtnConfirm:SetText("")
    self.BtnConfirm.HoverFrac = 0
    
    self.BtnConfirm.OnMousePressed = function(btn, key)
        if key == MOUSE_LEFT then
            self.IsHolding = true
            surface.PlaySound("button_click_opium.wav")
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
        
        if self.IsHolding and not self.MyReady then
            self.HoldProgress = math.Clamp(self.HoldProgress + FrameTime() / 2, 0, 1)
            if self.HoldProgress >= 1 then
                self.MyReady = true
                net.Start("OpiumUI_TradeHoldStart")
                net.SendToServer()
                surface.PlaySound("button_click_opium.wav")
            end
        elseif not self.IsHolding and self.HoldProgress > 0 and not self.MyReady then
            self.HoldProgress = math.Clamp(self.HoldProgress - FrameTime() * 2, 0, 1)
        end
        
        local isReady = self.MyReady
        local baseColor = isReady and _tradeReadyBg or _tradeNormalBg
        local borderColor = isReady and T.Success or T.AccentGold
        local glowColor = isReady and T.Success or T.AccentGold
        
        local glowAlpha = (15 + hf * 30) * self.OpenFrac
        for i = 1, 3 do
            local expand = i * 3
            draw.RoundedBox(8, -expand, -expand, w + expand*2, h + expand*2, ColorAlpha(glowColor, glowAlpha / i))
        end
        
        draw.RoundedBox(8, 0, 0, w, h, baseColor)
        
        local D = OPIUM_UI.Draw
        local shimmerAlpha = isReady and 12 or (8 + hf * 6)
        local shimmerColor = ColorAlpha(T.Accent, shimmerAlpha)
        local shimmerSpeed = isReady and 0.4 or 0.25
        D:Shimmer(0, 0, w, h, shimmerColor, shimmerSpeed, 25, 55, 0.6)
        
        if self.HoldProgress > 0 then
            local fillW = (w - 6) * self.HoldProgress
            draw.RoundedBox(6, 3, 3, fillW, h - 6, ColorAlpha(glowColor, 120))
            
            local tipX = 3 + fillW
            surface.SetDrawColor(glowColor.r, glowColor.g, glowColor.b, 200)
            surface.DrawRect(tipX - 2, 5, 4, h - 10)
        end
        
        surface.SetDrawColor(borderColor.r, borderColor.g, borderColor.b, 80 + hf * 175)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        
        local lineAlpha = 15 + hf * 30
        surface.SetDrawColor(borderColor.r, borderColor.g, borderColor.b, lineAlpha)
        surface.DrawRect(20, 3, w - 40, 1)
        surface.DrawRect(20, h - 4, w - 40, 1)
        
        local text = isReady and (OPIUM_UI:Lang("trade_ready") or "✓ PRÊT") or (self.IsHolding and (OPIUM_UI:Lang("trade_hold") or "MAINTENIR...") or (OPIUM_UI:Lang("trade_hold_confirm") or "⟐ MAINTENIR POUR CONFIRMER ⟐"))
        local textCol = (isReady or self.IsHolding) and T.AccentGold or T.Text
        T:DrawTextShadow(text, "OpiumUI_Body", w/2, h/2, ColorAlpha(textCol, 200 + hf * 55), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    self.BtnCancel = vgui.Create("DButton", self)
    self.BtnCancel:SetSize(220, 45)
    self.BtnCancel:SetPos(cx - 110, ScrH() * 0.84 + 75)
    self.BtnCancel:SetText("")
    self.BtnCancel.HoverFrac = 0
    self.BtnCancel.DoClick = function()
        surface.PlaySound("button_click_opium.wav")
        net.Start("OpiumUI_TradeCancel")
        net.SendToServer()
    end
    self.BtnCancel.Paint = function(btn, w, h)
        local T = self.T
        local D = OPIUM_UI.Draw
        btn.HoverFrac = OPIUM_UI.Anim:SmoothLerp(btn.HoverFrac, btn:IsHovered() and 1 or 0, 15)
        local hf = btn.HoverFrac
        
        draw.RoundedBox(8, 0, 0, w, h, _tradeCancelBg)
        surface.SetDrawColor(T.Danger.r, T.Danger.g, T.Danger.b, 60 + hf * 140)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        
        if hf > 0.05 then
            D:SweepLine(0, 0, w, h, ColorAlpha(T.Danger, hf * 30), 1.5, 2, 12, 0.4)
        end
        
        T:DrawTextShadow(OPIUM_UI:Lang("trade_cancel_btn") or "✕ ANNULER", "OpiumUI_Button", w/2, h/2, ColorAlpha(T.Danger, 200 + hf * 55), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    self.BtnCancel:SetCursor("hand")
end

function PANEL:UpdateTarget(ply)
    self.TargetPlayer = ply
end

function PANEL:SetupGrids()
    local cx = ScrW() / 2
    local cy = ScrH() / 2
    
    local panelW = 380
    local panelH = 420
    local boxY = cy - panelH/2 - 20 
    
    self.MyGrid = vgui.Create("DIconLayout", self)
    self.MyGrid:SetSize(panelW - 20, panelH - 55) 
    self.MyGrid:SetPos(cx - panelW - 40 + 10, boxY + 45) 
    self.MyGrid:SetSpaceY(5)
    self.MyGrid:SetSpaceX(5)
    
    self.TheirGrid = vgui.Create("DIconLayout", self)
    self.TheirGrid:SetSize(panelW - 20, panelH - 55)
    self.TheirGrid:SetPos(cx + 40 + 10, boxY + 45)
    self.TheirGrid:SetSpaceY(5)
    self.TheirGrid:SetSpaceX(5)
    
    self.InvScroll = vgui.Create("OpiumUI_ScrollPanel", self)
    self.InvScroll:SetSize(300, ScrH() * 0.55)
    self.InvScroll:SetPos(30, ScrH() * 0.22 + 40) 
    
    self.InvGrid = vgui.Create("DIconLayout", self.InvScroll)
    self.InvGrid:Dock(FILL)
    self.InvGrid:SetSpaceY(5)
    self.InvGrid:SetSpaceX(5)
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

    local function CreateCardSlot(parent, index, isMine, inOffer, knownRarity)
        local cardData = isMine and (OPIUM_UI.GachaCards and OPIUM_UI.GachaCards[index])
        
        local pnl = parent:Add("DPanel")
        pnl:SetSize(slotW, slotH)
        pnl.HoverFrac = 0
        
        local localCards = OPIUM_UI.GachaCards or {}
        local cdata = isMine and localCards[index] or {rarity = knownRarity or "common"} 
        local rarity = cdata.rarity
        local cfg = OPIUM_UI.GachaRarities and OPIUM_UI.GachaRarities[rarity] or {col=Color(200,200,200), name="Carte"}
        
        local iconMat = OPIUM_UI.GachaAnim and OPIUM_UI.GachaAnim:GetRarityIcon(rarity) or nil
        
        pnl.Paint = function(s, w, h)
            local isHov = s:IsHovered() or s.HoverState or s.ChildHovered
            s.HoverFrac = OPIUM_UI.Anim:SmoothLerp(s.HoverFrac, isHov and 1 or 0, 15)
            local hf = s.HoverFrac
            
            draw.RoundedBox(4, 0, 0, w, h, _tradeCardCol)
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
        
        if isMine then
            pnl.OnCursorEntered = function(s) s.HoverState = true end
            pnl.OnCursorExited = function(s) s.HoverState = false end
            pnl.OnMousePressed = function(s, key)
                if key == MOUSE_LEFT then
                    surface.PlaySound("button_click_opium.wav")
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
            pnl:SetCursor("hand")
        end
        return pnl
    end

    for class, _ in pairs(self.MyItems) do
        local wepTable = weapons.Get(class)
        local wepName = wepTable and wepTable.PrintName or class
        local wepModel = wepTable and wepTable.WorldModel or nil
        
        local slot = self.MyGrid:Add("OpiumUI_ItemSlot")
        slot:SetSize(slotW, slotH)
        slot:SetItem({ id = class, name = wepName, model = wepModel, quantity = 1 })
        slot.InTradeMode = true 
        slot.DoClick = function()
            net.Start("OpiumUI_TradeRemoveItem")
            net.WriteString(class)
            net.SendToServer()
        end
    end
    
    for idx, rarity in pairs(self.MyCards or {}) do CreateCardSlot(self.MyGrid, idx, true, true, rarity) end
    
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
    
    for idx, rarity in pairs(self.TheirCards or {}) do CreateCardSlot(self.TheirGrid, idx, false, true, rarity) end
    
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
            slot.InTradeMode = true 
            slot.DoClick = function()
                net.Start("OpiumUI_TradeAddItem")
                net.WriteString(class)
                net.SendToServer()
            end
        end
    end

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
            draw.SimpleText(OPIUM_UI:Lang("trade_your_cards"), "OpiumUI_Body", w/2, h/2 - 1, OPIUM_UI.Theme.AccentGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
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
    
    if not bgTradeMat:IsError() then
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(bgTradeMat)
        surface.DrawTexturedRect(0, 0, w, h)
    else
        _tradeFallbackBg.a = alpha
        draw.RoundedBox(0, 0, 0, w, h, _tradeFallbackBg)
    end
    
    _tradeOverlayCol.a = frac * 160
    draw.RoundedBox(0, 0, 0, w, h, _tradeOverlayCol)
    
    local vignetteH = h * 0.12
    local vigMat = vigMatDown
    surface.SetMaterial(vigMat)
    surface.SetDrawColor(0, 0, 0, frac * 200)
    surface.DrawTexturedRect(0, 0, w, vignetteH)
    
    surface.SetMaterial(vigMatUp)
    surface.SetDrawColor(0, 0, 0, frac * 200)
    surface.DrawTexturedRect(0, h - vignetteH, w, vignetteH)
    
    local cx = w / 2
    local cy = h / 2
    local panelW = 380
    local panelH = 420
    local boxY = cy - panelH/2 - 20 
    
    if frac > 0.3 then
        local ringAlpha = (frac - 0.3) / 0.7 * 25
        local ringR = 55 + math.sin(time * 0.5) * 6
        local iconY = boxY + panelH/2
        D:CircleOutline(cx, iconY, ringR, ColorAlpha(T.AccentGold, ringAlpha), 2, 48)
        D:CircleOutline(cx, iconY, ringR + 15, ColorAlpha(T.Accent, ringAlpha * 0.6), 1, 48)
    end
    
    local titleY = Lerp(math.pow(frac, 0.5), -40, h * 0.04)
    T:DrawTextShadow(OPIUM_UI:Lang("trade_interface"), "OpiumUI_Title", cx, titleY, ColorAlpha(T.AccentGold, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2)
    
    local lineW = 200 + math.sin(time * 1.5) * 30
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, frac * 80)
    surface.DrawRect(cx - lineW/2, titleY + 30, lineW, 2)
    
    D:Diamond(cx - lineW/2 - 8, titleY + 31, 3, 3, ColorAlpha(T.AccentGold, frac * 150))
    D:Diamond(cx + lineW/2 + 8, titleY + 31, 3, 3, ColorAlpha(T.AccentGold, frac * 150))
    
    local subtitleText = IsValid(self.TargetPlayer) and string.format(OPIUM_UI:Lang("trade_with") or "Échange avec %s", self.TargetPlayer:Nick()) or (OPIUM_UI:Lang("trade_waiting") or "Échange en attente...")
    T:DrawTextShadow(subtitleText, "OpiumUI_SubHeader", cx, titleY + 55, ColorAlpha(T.Text, alpha * 0.8), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    local boxAlpha = frac * 255
    
    local myBoxX = cx - panelW - 40
    local myBoxY = boxY
    
    _tradeGlassCol.a = boxAlpha * 0.7
    draw.RoundedBox(6, myBoxX, myBoxY, panelW, panelH, _tradeGlassCol)
    _tradeGlassAccentCol.r = T.Accent.r; _tradeGlassAccentCol.g = T.Accent.g; _tradeGlassAccentCol.b = T.Accent.b; _tradeGlassAccentCol.a = boxAlpha * 0.03
    draw.RoundedBox(6, myBoxX, myBoxY, panelW, panelH, _tradeGlassAccentCol)
    
    local colMy = self.MyReady and T.Success or T.Accent
    local myBorderAlpha = self.MyReady and 150 or 50
    surface.SetDrawColor(colMy.r, colMy.g, colMy.b, frac * myBorderAlpha)
    surface.DrawOutlinedRect(myBoxX, myBoxY, panelW, panelH, 2)
    
    draw.RoundedBoxEx(6, myBoxX, myBoxY, panelW, 35, Color(colMy.r, colMy.g, colMy.b, frac * 25), true, true, false, false)
    T:DrawTextShadow(OPIUM_UI:Lang("trade_my_offer"), "OpiumUI_Button", myBoxX + panelW/2, myBoxY + 18, ColorAlpha(colMy, boxAlpha * 0.9), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    if self.MyReady then
        local badgePulse = 0.7 + math.sin(time * 3) * 0.3
        T:DrawTextShadow(OPIUM_UI:Lang("trade_ready") or "✓ PRÊT", "OpiumUI_Body", myBoxX + panelW/2, myBoxY + panelH + 20, ColorAlpha(T.Success, frac * 255 * badgePulse), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    local theirBoxX = cx + 40
    local theirBoxY = boxY
    
    _tradeGlassCol.a = boxAlpha * 0.7
    draw.RoundedBox(6, theirBoxX, theirBoxY, panelW, panelH, _tradeGlassCol)
    _tradeGlassAccentCol.r = T.AccentGold.r; _tradeGlassAccentCol.g = T.AccentGold.g; _tradeGlassAccentCol.b = T.AccentGold.b; _tradeGlassAccentCol.a = boxAlpha * 0.03
    draw.RoundedBox(6, theirBoxX, theirBoxY, panelW, panelH, _tradeGlassAccentCol)
    
    local colTheir = self.TheirReady and T.Success or T.AccentGold
    local theirBorderAlpha = self.TheirReady and 150 or 50
    surface.SetDrawColor(colTheir.r, colTheir.g, colTheir.b, frac * theirBorderAlpha)
    surface.DrawOutlinedRect(theirBoxX, theirBoxY, panelW, panelH, 2)
    
    draw.RoundedBoxEx(6, theirBoxX, theirBoxY, panelW, 35, Color(colTheir.r, colTheir.g, colTheir.b, frac * 25), true, true, false, false)
    T:DrawTextShadow(OPIUM_UI:Lang("trade_their_offer"), "OpiumUI_Button", theirBoxX + panelW/2, theirBoxY + 18, ColorAlpha(colTheir, boxAlpha * 0.9), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    
    if self.TheirIsHolding and not self.TheirReady then
        self.TheirHoldProgress = math.Clamp(self.TheirHoldProgress + FrameTime() / 2, 0, 1)
    elseif not self.TheirIsHolding and self.TheirHoldProgress > 0 and not self.TheirReady then
        self.TheirHoldProgress = math.Clamp(self.TheirHoldProgress - FrameTime() * 2, 0, 1)
    end
    
    if self.TheirReady then
        local badgePulse = 0.7 + math.sin(time * 3) * 0.3
        T:DrawTextShadow(OPIUM_UI:Lang("trade_ready") or "✓ PRÊT", "OpiumUI_Body", theirBoxX + panelW/2, theirBoxY + panelH + 20, ColorAlpha(T.Success, frac * 255 * badgePulse), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    elseif self.TheirHoldProgress > 0 then
        local fillW = panelW * self.TheirHoldProgress
        draw.RoundedBoxEx(6, theirBoxX, theirBoxY + panelH - 4, fillW, 4, ColorAlpha(T.AccentGold, frac * 200), false, false, true, false)
        T:DrawTextShadow(OPIUM_UI:Lang("trade_loading"), "OpiumUI_Body", theirBoxX + panelW/2, theirBoxY + panelH + 20, ColorAlpha(T.AccentGold, frac * 150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    local iconPulse = 1 + math.sin(time * 2.5) * 0.08
    local iconY = boxY + panelH/2
    
    D:Circle(cx, iconY, 28 * iconPulse, ColorAlpha(T.AccentGold, frac * 12), 24)
    
    T:DrawTextShadow("⟷", "OpiumUI_Title", cx, iconY, ColorAlpha(T.AccentGold, frac * 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2)
    
    local invX = 20
    local invY = ScrH() * 0.22
    local invW = 310
    local invH = ScrH() * 0.60
    
    _tradeGlassCol.a = boxAlpha * 0.75
    draw.RoundedBox(6, invX, invY, invW, invH, _tradeGlassCol)
    surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, frac * 30)
    surface.DrawOutlinedRect(invX, invY, invW, invH, 1)
    
    draw.RoundedBoxEx(6, invX, invY, invW, 35, Color(T.Accent.r, T.Accent.g, T.Accent.b, frac * 20), true, true, false, false)
    T:DrawTextShadow(OPIUM_UI:Lang("inv_inventory_hdr"), "OpiumUI_Button", invX + invW/2, invY + 18, ColorAlpha(T.Accent, boxAlpha * 0.8), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    T:DrawTextShadow(OPIUM_UI:Lang("trade_click_add"), "OpiumUI_Body", invX + invW/2, invY + invH - 12, ColorAlpha(T.TextDim, boxAlpha * 0.5), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function PANEL:OnKeyCodePressed(key)
    if key == KEY_ESCAPE then
        net.Start("OpiumUI_TradeCancel")
        net.SendToServer()
    end
end

vgui.Register("OpiumUI_TradePanel", PANEL, "EditablePanel")

for _, pnl in ipairs(vgui.GetWorldPanel():GetChildren()) do
    if pnl:GetName() == "OpiumUI_TradePanel" then
        pnl:Remove()
    end
end
if IsValid(OPIUM_UI.TradeMenu) then
    OPIUM_UI.TradeMenu:Remove()
    OPIUM_UI.TradeMenu = nil
end
