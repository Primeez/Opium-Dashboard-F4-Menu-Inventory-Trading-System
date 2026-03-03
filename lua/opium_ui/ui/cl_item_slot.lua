--[[
    Opium's UI - Item Slot
    Individual inventory slot with hover tooltip
    Premium glassmorphism design with smooth gradients
]]

local PANEL = {}

-- Pre-cached materials (avoid Material() in Paint)
local gradUpMat = Material("gui/gradient_up")
local gradDownMat = Material("gui/gradient_down")

function PANEL:Init()
    self.T = OPIUM_UI.Theme
    self.SlotIndex = 0
    self.Item = nil -- { name, icon, quantity, rarity }
    self.HoverFrac = 0
    self.IsHovered = false
    self.InTradeMode = false -- When true, suppress equip menu
end

function PANEL:SetSlotIndex(index)
    self.SlotIndex = index
end

function PANEL:SetItem(item)
    self.Item = item

    if IsValid(self.ModelPanel) then
        self.ModelPanel:Remove()
    end

    if item and item.model and item.model ~= "" then
        self.ModelPanel = vgui.Create("SpawnIcon", self)
        self.ModelPanel:SetPos(10, 10)
        self.ModelPanel:SetSize(self:GetWide() - 20, self:GetTall() - 20)
        self.ModelPanel:SetModel(item.model)
        self.ModelPanel:SetMouseInputEnabled(false)
        self.ModelPanel.PaintOver = function() end
    end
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
    
    -- Left click: DoClick takes priority
    if keyCode == MOUSE_LEFT then
        if self.DoClick then
            self:DoClick()
            return
        end
    end
    
    -- Right click: DoRightClick takes priority, then trade context menu if in trade mode
    if keyCode == MOUSE_RIGHT then
        if self.DoRightClick then
            self:DoRightClick()
            return
        end
    end
    
    -- In trade mode, suppress the equip context menu entirely
    if self.InTradeMode then return end
    
    -- Regular inventory context menu (only when NOT in trade mode)
    if keyCode == MOUSE_RIGHT or keyCode == MOUSE_LEFT then
        surface.PlaySound("button_click_opium.wav")
        
        -- Custom OpiumUI Context Menu
        if IsValid(OPIUM_UI._ContextMenu) then
            OPIUM_UI._ContextMenu:Remove()
        end
        
        local menu = vgui.Create("DPanel")
        menu:SetSize(180, 50) -- Will grow based on options
        menu:MakePopup()
        menu:MoveToFront()
        
        -- Position at cursor
        local mx, my = gui.MousePos()
        menu:SetPos(mx, my)
        
        menu.Options = {}
        menu.OpenFrac = 0
        menu.TargetH = 0
        
        menu.Paint = function(pnl, w, h)
            pnl.OpenFrac = OPIUM_UI.Anim:SmoothLerp(pnl.OpenFrac, 1, 15)
            local hf = pnl.OpenFrac
            local T = OPIUM_UI.Theme
            
            draw.RoundedBox(6, 0, 0, w, h, Color(15, 8, 25, 230 * hf))
            surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 60 * hf)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end
        
        menu.Think = function(pnl)
            if not pnl.CreationTime then pnl.CreationTime = CurTime() end
            if CurTime() - pnl.CreationTime < 0.2 then return end -- Prevent instant close
            
            if input.IsMouseDown(MOUSE_LEFT) or input.IsMouseDown(MOUSE_RIGHT) then
                local cx, cy = pnl:CursorPos()
                if cx < 0 or cy < 0 or cx > pnl:GetWide() or cy > pnl:GetTall() then
                    -- Delay tiny bit so click registers on other things if needed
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
            
            -- Padding
            menu:DockPadding(0, 5, 0, 5)
            menu:SetTall(menu.TargetH)
        end
        
        -- Add items
        AddOption("S'Équiper (" .. self.Item.name .. ")", OPIUM_UI.Theme.AccentGold, function()
            net.Start("OpiumUI_InvEquipWeapon")
            net.WriteString(self.Item.id)
            net.SendToServer()
        end)
        
        AddOption("Fermer", OPIUM_UI.Theme.TextDim, function() end)
        
        -- Ensure it stays on screen
        local sw, sh = ScrW(), ScrH()
        if mx + menu:GetWide() > sw then menu:SetPos(sw - menu:GetWide(), my) end
        if my + menu:GetTall() > sh then menu:SetPos(menu:GetX(), sh - menu:GetTall()) end
        
        OPIUM_UI._ContextMenu = menu
    end
end

function PANEL:PerformLayout(w, h)
    if IsValid(self.ModelPanel) then
        local iconSize = math.min(w, h) - 16
        self.ModelPanel:SetSize(iconSize, iconSize)
        self.ModelPanel:SetPos(w/2 - iconSize/2, h/2 - iconSize/2)
    end
end

function PANEL:Paint(w, h)
    local T = self.T
    local hf = self.HoverFrac
    
    local ex = math.floor(hf * 4) -- Reduced expansion for cleaner look

    -- Smooth dark base
    draw.RoundedBox(4, -ex, -ex, w + ex*2, h + ex*2, Color(10, 6, 18, 250))
    
    -- Subtle gradient overlay (bottom accent glow)
    surface.SetMaterial(gradUpMat)
    surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 6 + hf * 8)
    surface.DrawTexturedRect(-ex, -ex, w + ex*2, h + ex*2)
    
    -- Second gradient layer (top-down, subtler)
    surface.SetMaterial(gradDownMat)
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 3 + hf * 5)
    surface.DrawTexturedRect(-ex, -ex, w + ex*2, h + ex*2)

    -- Clean border
    local borderAlpha = 25 + hf * 60
    surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, borderAlpha)
    surface.DrawOutlinedRect(-ex, -ex, w + ex*2, h + ex*2, 1)

    -- Hover: gold glow border
    if hf > 0.01 then
        local gold = self.Item and (self.Item.rarityColor or T.AccentGold) or T.AccentGold
        
        -- Soft outer glow
        for i = 1, 2 do
            local expand = ex + i * 2
            surface.SetDrawColor(gold.r, gold.g, gold.b, hf * 30 / i)
            surface.DrawOutlinedRect(-expand, -expand, w + expand*2, h + expand*2, 1)
        end
        
        -- Bright border
        surface.SetDrawColor(gold.r, gold.g, gold.b, hf * 200)
        surface.DrawOutlinedRect(-ex, -ex, w + ex*2, h + ex*2, 2)
        
        -- Inner light wash
        draw.RoundedBox(4, -ex+2, -ex+2, w+ex*2-4, h+ex*2-4, Color(255, 255, 255, hf * 6))
    end
    
    -- ═══════════════════════════════════
    -- ITEM CONTENT
    -- ═══════════════════════════════════
    if self.Item then
        if not self.Item.model and self.Item.icon then
            surface.SetDrawColor(Color(255, 255, 255, 220 + hf * 35))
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
        -- Only show name on hover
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
            
            draw.SimpleText(pName, "OpiumUI_Small", w/2, h + ex - infoBoxH/2, Color(255,255,255, hf * 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        -- Quantity
        if self.Item.quantity and self.Item.quantity > 1 then
            draw.SimpleText("x" .. self.Item.quantity, "OpiumUI_Body", w + ex - 6, -ex + 10, T.AccentGold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
end

vgui.Register("OpiumUI_ItemSlot", PANEL, "DPanel")




