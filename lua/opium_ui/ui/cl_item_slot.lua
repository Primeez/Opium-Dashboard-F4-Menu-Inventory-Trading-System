local PANEL = {}

local gradUpMat = Material("gui/gradient_up")
local gradDownMat = Material("gui/gradient_down")

local _slotBaseBg = Color(10, 6, 18, 250)
local _slotInnerGlow = Color(255, 255, 255, 6)
local _slotIconCol = Color(255, 255, 255, 220)
local _slotMenuBg = Color(15, 8, 25, 0)
local _slotNameCol = Color(255, 255, 255, 0)

function PANEL:Init()
    self.T = OPIUM_UI.Theme
    self.SlotIndex = 0
    self.Item = nil 
    self.HoverFrac = 0
    self.IsHovered = false
    self.InTradeMode = false 
end

function PANEL:SetSlotIndex(index)
    self.SlotIndex = index
end

function PANEL:SetItem(item)
    self.Item = item

    if IsValid(self.ModelPanel) then
        self.ModelPanel:Remove()
        self.ModelPanel = nil
    end

    self._needsModelRefresh = true
    self:InvalidateLayout()
end

function PANEL:OnCursorEntered()
    self.IsHovered = true
    OPIUM_UI:PlayHoverSound()
end

function PANEL:OnCursorExited()
    self.IsHovered = false
end

function PANEL:Think()
    self.HoverFrac = OPIUM_UI.Anim:SmoothLerp(self.HoverFrac, self.IsHovered and 1 or 0, 12)
end

function PANEL:OnMousePressed(keyCode)
    if not self.Item then return end
    
    if keyCode == MOUSE_LEFT then
        if self.DoClick then
            self:DoClick()
            return
        end
    end
    
    if keyCode == MOUSE_RIGHT then
        if self.DoRightClick then
            self:DoRightClick()
            return
        end
    end
    
    if self.InTradeMode then return end
    
    if keyCode == MOUSE_RIGHT or keyCode == MOUSE_LEFT then
        surface.PlaySound("button_click_opium.wav")
        
        if IsValid(OPIUM_UI._ContextMenu) then
            OPIUM_UI._ContextMenu:Remove()
        end
        
        local menu = vgui.Create("DPanel")
        menu:SetSize(180, 50) 
        menu:MakePopup()
        menu:MoveToFront()
        
        local mx, my = gui.MousePos()
        menu:SetPos(mx, my)
        
        menu.Options = {}
        menu.OpenFrac = 0
        menu.TargetH = 0
        
        menu.Paint = function(pnl, w, h)
            pnl.OpenFrac = OPIUM_UI.Anim:SmoothLerp(pnl.OpenFrac, 1, 15)
            local hf = pnl.OpenFrac
            local T = OPIUM_UI.Theme
            
            _slotMenuBg.a = 230 * hf
            draw.RoundedBox(6, 0, 0, w, h, _slotMenuBg)
            surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 60 * hf)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end
        
        menu.Think = function(pnl)
            if not pnl.CreationTime then pnl.CreationTime = CurTime() end
            if CurTime() - pnl.CreationTime < 0.2 then return end 
            
            if input.IsMouseDown(MOUSE_LEFT) or input.IsMouseDown(MOUSE_RIGHT) then
                local cx, cy = pnl:CursorPos()
                if cx < 0 or cy < 0 or cx > pnl:GetWide() or cy > pnl:GetTall() then
                    
                    timer.Simple(0, function() if IsValid(pnl) then pnl:Remove() end end)
                end
            end
        end

        local function AddOption(text, color, onClick)
            local btn = vgui.Create("DButton", menu)
            btn:Dock(TOP)
            btn:SetTall(36)
            btn:SetText("")
            btn.HoverFrac = 0
            btn.Paint = function(pnl, w, h)
                pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 15)
                local hf = pnl.HoverFrac
                
                if hf > 0.01 then
                    draw.RoundedBox(4, 2, 2, w-4, h-4, ColorAlpha(color, 25 * hf))
                    surface.SetDrawColor(color.r, color.g, color.b, 60 * hf)
                    surface.DrawRect(2, 2, 2, h-4)
                end
                
                draw.SimpleText(text, "OpiumUI_Small", 15, h/2, ColorAlpha(color, 180 + hf * 75), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            btn.DoClick = function()
                surface.PlaySound("button_click_opium.wav")
                onClick()
                menu:Remove()
            end
            table.insert(menu.Options, btn)
            menu.TargetH = #menu.Options * 36 + 10
            
            menu:DockPadding(0, 5, 0, 5)
            menu:SetTall(menu.TargetH)
        end
        
        local equipText = OPIUM_UI:Lang("inv_equip") or "S'Équiper (%s)"
        AddOption(string.format(equipText, self.Item.name), OPIUM_UI.Theme.AccentGold, function()
            net.Start("OpiumUI_InvEquipWeapon")
            net.WriteString(self.Item.id)
            net.SendToServer()
        end)
        
        AddOption(OPIUM_UI:Lang("close") or "Fermer", OPIUM_UI.Theme.TextDim, function() end)
        
        local sw, sh = ScrW(), ScrH()
        if mx + menu:GetWide() > sw then menu:SetPos(sw - menu:GetWide(), my) end
        if my + menu:GetTall() > sh then menu:SetPos(menu:GetX(), sh - menu:GetTall()) end
        
        OPIUM_UI._ContextMenu = menu
    end
end

function PANEL:PerformLayout(w, h)
    if w <= 0 or h <= 0 then return end

    if self._needsModelRefresh then
        self._needsModelRefresh = false

        if IsValid(self.ModelPanel) then
            self.ModelPanel:Remove()
            self.ModelPanel = nil
        end

        if self.Item and self.Item.model and self.Item.model ~= "" then
            self.ModelPanel = vgui.Create("SpawnIcon", self)
            self.ModelPanel:SetModel(self.Item.model)
            self.ModelPanel:SetMouseInputEnabled(false)
            self.ModelPanel.PaintOver = function() end
        end
    end

    if IsValid(self.ModelPanel) then
        local iconSize = math.min(w, h) - 16
        self.ModelPanel:SetSize(iconSize, iconSize)
        self.ModelPanel:SetPos(w/2 - iconSize/2, h/2 - iconSize/2)
    end
end

function PANEL:Paint(w, h)
    local T = self.T
    local hf = self.HoverFrac
    
    local ex = math.floor(hf * 4) 

    draw.RoundedBox(4, -ex, -ex, w + ex*2, h + ex*2, _slotBaseBg)
    
    surface.SetMaterial(gradUpMat)
    surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 6 + hf * 8)
    surface.DrawTexturedRect(-ex, -ex, w + ex*2, h + ex*2)
    
    surface.SetMaterial(gradDownMat)
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 3 + hf * 5)
    surface.DrawTexturedRect(-ex, -ex, w + ex*2, h + ex*2)

    local borderAlpha = 25 + hf * 60
    surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, borderAlpha)
    surface.DrawOutlinedRect(-ex, -ex, w + ex*2, h + ex*2, 1)

    if hf > 0.01 then
        local gold = self.Item and (self.Item.rarityColor or T.AccentGold) or T.AccentGold
        
        for i = 1, 2 do
            local expand = ex + i * 2
            surface.SetDrawColor(gold.r, gold.g, gold.b, hf * 30 / i)
            surface.DrawOutlinedRect(-expand, -expand, w + expand*2, h + expand*2, 1)
        end
        
        surface.SetDrawColor(gold.r, gold.g, gold.b, hf * 200)
        surface.DrawOutlinedRect(-ex, -ex, w + ex*2, h + ex*2, 2)
        
        _slotInnerGlow.a = hf * 6
        draw.RoundedBox(4, -ex+2, -ex+2, w+ex*2-4, h+ex*2-4, _slotInnerGlow)
    end
    
    if self.Item then
        if not self.Item.model and self.Item.icon then
            _slotIconCol.a = 220 + hf * 35
            surface.SetDrawColor(_slotIconCol)
            surface.SetMaterial(self.Item.icon)
            local iconPad = w * 0.18 - (hf * 2)
            surface.DrawTexturedRect(iconPad, iconPad, w - iconPad * 2, h - iconPad * 2)
        end
    end
end

function PANEL:PaintOver(w, h)
    local T = self.T
    local hf = self.HoverFrac
    local ex = math.floor(hf * 4)

    if self.Item then
        
        if self.HoverFrac > 0.1 then
            local infoBoxH = 22
            
            surface.SetDrawColor(8, 4, 16, hf * 230)
            surface.DrawRect(-ex, h + ex - infoBoxH, w + ex*2, infoBoxH)
            
            surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, hf * 200)
            surface.DrawRect(-ex, h + ex - infoBoxH, w + ex*2, 1)
            
            local pName = self.Item.name or "Objet"
            surface.SetFont("OpiumUI_Small")
            local maxW = (w + ex*2) - 8
            if surface.GetTextSize(pName) > maxW then
                local len = string.len(pName)
                while len > 0 do
                    local testName = string.sub(pName, 1, len) .. ".."
                    if surface.GetTextSize(testName) <= maxW then
                        pName = testName
                        break
                    end
                    len = len - 1
                end
            end
            
            _slotNameCol.a = hf * 255
            draw.SimpleText(pName, "OpiumUI_Small", w/2, h + ex - infoBoxH/2, _slotNameCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        if self.Item.quantity and self.Item.quantity > 1 then
            draw.SimpleText("x" .. self.Item.quantity, "OpiumUI_Body", w + ex - 6, -ex + 10, T.AccentGold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
end

vgui.Register("OpiumUI_ItemSlot", PANEL, "DPanel")
