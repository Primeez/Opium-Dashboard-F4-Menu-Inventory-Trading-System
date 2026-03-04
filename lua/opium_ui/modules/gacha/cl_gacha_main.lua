--[[
    Opium's UI - Gacha/Summon Panel
    Cursed invocation system with animated reveals
]]

-- Automatically load the shop panel
include("opium_ui/modules/gacha/cl_shop_panel.lua")

local PANEL = {}

-- Pre-cached materials
local glowSpriteMat = Material("sprites/light_glow02_add", "smooth")

function PANEL:Init()
    self.T = OPIUM_UI.Theme

    -- Title area container
    self.TopBar = vgui.Create("DPanel", self)
    self.TopBar:Dock(TOP)
    self.TopBar:SetTall(50)
    self.TopBar.Paint = function() end

    -- Title
    self.Title = vgui.Create("DLabel", self.TopBar)
    self.Title:SetText(OPIUM_UI:Lang("gacha_title"))
    self.Title:SetFont("OpiumUI_Header")
    self.Title:SetTextColor(self.T.Text)
    self.Title:Dock(LEFT)
    self.Title:DockMargin(10, 10, 10, 10)
    self.Title:SizeToContents()

    -- Ticket Balance Display (MMO / RPG Currency Style)
    local ticketMat = Material("opium_ui/talisman_ticket.png", "noclamp smooth")
    self.TicketDisplay = vgui.Create("DPanel", self.TopBar)
    self.TicketDisplay:Dock(RIGHT)
    self.TicketDisplay:SetWide(200)
    self.TicketDisplay:DockMargin(10, 0, 40, 0) -- Margin adjusted for placement
    self.TicketDisplay.Paint = function(pnl, w, h)
        local padY = 8
        local boxH = h - padY * 2
        local boxW = w - 20
        local boxX = 20
        local boxY = padY
        local radius = 10

        -- Drop Shadow / Outer glow
        local time = CurTime()
        local glowPulse = math.sin(time * 2) * 20
        surface.SetDrawColor(0, 0, 0, 100 + glowPulse)
        surface.SetMaterial(glowSpriteMat)
        surface.DrawTexturedRect(boxX - 10, boxY - 10, boxW + 20, boxH + 20)

        -- Main Box Background
        draw.RoundedBox(radius, boxX, boxY, boxW, boxH, Color(15, 12, 20, 245))

        -- Inner gradient glow (bottom-up), only covering the lower section
        local gradH = boxH * 0.7
        local gradMat = Material("gui/gradient_up")
        surface.SetMaterial(gradMat)
        surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 20)
        surface.DrawTexturedRect(boxX, boxY + boxH - gradH, boxW, gradH)

        -- Subtle modern outline (open top so it blends upwards)
        surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 60)
        -- Left
        surface.DrawLine(boxX, boxY, boxX, boxY + boxH - radius)
        -- Right
        surface.DrawLine(boxX + boxW - 1, boxY, boxX + boxW - 1, boxY + boxH - radius)
        -- Bottom
        surface.DrawLine(boxX + radius, boxY + boxH - 1, boxX + boxW - radius, boxY + boxH - 1)
        
        -- Outline corners (approximate)
        surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 30)
        OPIUM_UI.Draw:Diamond(boxX + 2, boxY + boxH - 2, 2, 2, surface.GetDrawColor())
        OPIUM_UI.Draw:Diamond(boxX + boxW - 2, boxY + boxH - 2, 2, 2, surface.GetDrawColor())

        -- Ticket Icon
        local iconSize = 48
        local iconX = boxX + 10
        local iconY = h/2 - iconSize/2
        
        if not ticketMat:IsError() then
            -- Subtle glow behind icon
            local iconGlowAlpha = 40 + math.sin(time * 2) * 20
            local glowSize = iconSize * 1.5
            surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, iconGlowAlpha)
            surface.SetMaterial(glowSpriteMat)
            surface.DrawTexturedRect(iconX - (glowSize - iconSize)/2, h/2 - glowSize/2, glowSize, glowSize)
            
            -- Actual Icon
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(ticketMat)
            surface.DrawTexturedRect(iconX, iconY, iconSize, iconSize)
        end

        -- Text Layout
        local textX = iconX + iconSize + 10

        -- Ticket Amount "x 999"
        local tickets = IsValid(LocalPlayer()) and (LocalPlayer().OpiumUI_Tickets or 0) or 0
        local amountText = "x " .. string.Comma(tickets)
        
        -- Amount Value
        self.T:DrawTextShadow(amountText, "OpiumUI_SubHeader", textX, h/2, self.T.AccentGold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2)
    end

    -- Update balance dynamically
    hook.Add("OpiumUI_TicketsUpdated", self.TicketDisplay, function(pnl, amount)
        -- The paint function reads it automatically, we could add a bump animation here
    end)

    -- Floating Top Navigation Items
    self.TopNav = vgui.Create("DPanel", self.TopBar)
    self.TopNav:Dock(LEFT)
    self.TopNav:DockMargin(20, 10, 0, 10)
    self.TopNav:SetWide(400)
    self.TopNav.Paint = function() end

    -- Drop Rates Tooltip Button
    local ratesBtn = vgui.Create("DButton", self.TopNav)
    ratesBtn:SetText("Taux de Drop")
    ratesBtn:SetFont("OpiumUI_SubHeader")
    ratesBtn:SetTextColor(self.T.TextDim)
    ratesBtn:SizeToContents()
    ratesBtn:SetWide(ratesBtn:GetWide() + 20)
    ratesBtn:Dock(LEFT)
    ratesBtn:DockMargin(0, 0, 20, 0)
    ratesBtn.HoverFrac = 0
    ratesBtn.Paint = function(pnl, w, h)
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 15)
        
        local col = pnl:IsHovered() and self.T.AccentGold or self.T.TextDim
        pnl:SetTextColor(col)
        
        local lineW = w * pnl.HoverFrac
        surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 200 * pnl.HoverFrac)
        surface.DrawRect(w/2 - lineW/2, h - 2, lineW, 2)
    end
    ratesBtn.DoClick = function(pnl) end

    -- Shop Button
    local shopBtn = vgui.Create("DButton", self.TopNav)
    shopBtn:SetText("Boutique")
    shopBtn:SetFont("OpiumUI_SubHeader")
    shopBtn:SetTextColor(self.T.AccentGold)
    shopBtn:SizeToContents()
    shopBtn:SetWide(shopBtn:GetWide() + 20)
    shopBtn:Dock(LEFT)
    shopBtn:DockMargin(0, 0, 20, 0)
    shopBtn.HoverFrac = 0
    shopBtn.Paint = function(pnl, w, h)
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 15)
        
        local col = pnl:IsHovered() and self.T.AccentGold or self.T.TextDim
        pnl:SetTextColor(col)
        
        local lineW = w * pnl.HoverFrac
        surface.SetDrawColor(self.T.AccentGold.r, self.T.AccentGold.g, self.T.AccentGold.b, 200 * pnl.HoverFrac)
        surface.DrawRect(w/2 - lineW/2, h - 2, lineW, 2)
    end
    shopBtn.DoClick = function()
        surface.PlaySound("button_click_opium.wav")
        if IsValid(OPIUM_UI.ShopPopup) then
            OPIUM_UI.ShopPopup:Remove()
        end
        
        local T = OPIUM_UI.Theme
        
        local popup = vgui.Create("DFrame")
        popup:SetSize(math.max(900, ScrW() * 0.55), math.max(600, ScrH() * 0.65))
        popup:Center()
        popup:SetTitle("")
        popup:SetDraggable(true)
        popup:ShowCloseButton(false)
        popup:MakePopup()
        popup.Paint = function(pnl, w, h)
            -- Fully transparent, the OpiumUI_ShopPanel will handle its own background with the full gradient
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
        closeBtn:SetPos(popup:GetWide() - 47, 35)
        closeBtn:SetText("")
        closeBtn.HoverFrac = 0
        closeBtn:SetZPos(100)
        closeBtn.Paint = function(pnl, w, h)
            pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 12)
            local hf = pnl.HoverFrac
            
            draw.RoundedBox(6, 0, 0, w, h, Color(30, 15, 45, 150 + hf * 100))
            
            local col = Color(200 + hf * 55, 80 - hf * 40, 80 - hf * 40, 180 + hf * 75)
            local cx, cy = w/2, h/2
            local s = 8
            surface.SetDrawColor(col)
            surface.DrawLine(cx - s, cy - s, cx + s, cy + s)
            surface.DrawLine(cx + s, cy - s, cx - s, cy + s)
            surface.DrawLine(cx - s + 1, cy - s, cx + s + 1, cy + s)
            surface.DrawLine(cx + s + 1, cy - s, cx - s + 1, cy + s)
        end
        closeBtn.DoClick = function()
            popup:Remove()
        end
        
        local shopContent = vgui.Create("OpiumUI_ShopPanel", popup)
        if IsValid(shopContent) then
            shopContent:Dock(FILL)
            shopContent:DockMargin(0, 0, 0, 0)
        end
        
        OPIUM_UI.ShopPopup = popup
    end

    -- Custom Tooltip Layer on main Panel (to draw freely without clipping)
    local oldPaintOver = self.PaintOver or function() end
    self.PaintOver = function(pnl, w, h)
        oldPaintOver(pnl, w, h)
        
        if not IsValid(ratesBtn) then return end
        
        -- Smooth fade for tooltip
        ratesBtn.TooltipAlpha = OPIUM_UI.Anim:SmoothLerp(ratesBtn.TooltipAlpha or 0, ratesBtn:IsHovered() and 1 or 0, 15)
        
        if ratesBtn.TooltipAlpha > 0.01 then
            local alpha = 255 * ratesBtn.TooltipAlpha
            local T = pnl.T
            local purple = Color(180, 100, 255, alpha)
            local bgDark = Color(8, 12, 20, 245 * ratesBtn.TooltipAlpha)
            
            -- Size and positioning
            local tw, th = 320, 280
            local x, y = ratesBtn:LocalToScreen(0, ratesBtn:GetTall() + 10)
            local lx, ly = pnl:ScreenToLocal(x, y)
            
            -- Prevent from going off-screen
            if lx + tw > w then lx = w - tw - 10 end
            
            -- Draw Tooltip Box
            draw.RoundedBox(6, lx, ly, tw, th, bgDark)
            
            -- Purple top border
            surface.SetDrawColor(purple)
            surface.DrawRect(lx, ly, tw, 2)
            surface.SetDrawColor(purple.r, purple.g, purple.b, alpha * 0.2)
            surface.DrawRect(lx, ly + 2, tw, 4)
            
            -- Draw inner contents
            T:DrawTextShadow("TAUX D'OBTENTION", "OpiumUI_StandardHeader", lx + tw/2, ly + 22, ColorAlpha(T.AccentGold, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            
            local gradUpMat = Material("gui/gradient_up")
            
            local function DrawRateLine(idy, rarityID, label, pct, col)
                local bw, bh = tw - 40, 34
                local rx, ry = lx + 20, ly + 38 + (idy - 1) * 38
                
                -- Base background
                draw.RoundedBox(6, rx, ry, bw, bh, Color(12, 8, 24, 220 * ratesBtn.TooltipAlpha))
                
                -- Gradient glow
                surface.SetMaterial(gradUpMat)
                surface.SetDrawColor(col.r, col.g, col.b, 25 * ratesBtn.TooltipAlpha)
                surface.DrawTexturedRect(rx, ry, bw, bh)
                
                -- Border
                surface.SetDrawColor(col.r, col.g, col.b, 100 * ratesBtn.TooltipAlpha)
                surface.DrawOutlinedRect(rx, ry, bw, bh, 1)
                
                -- Left accent line
                draw.RoundedBoxEx(6, rx, ry, 3, bh, ColorAlpha(col, 180 * ratesBtn.TooltipAlpha), true, false, true, false)
                
                -- Icon
                local iconMat = OPIUM_UI.GachaAnim and OPIUM_UI.GachaAnim:GetRarityIcon(rarityID)
                if iconMat and not iconMat:IsError() then
                    surface.SetDrawColor(col.r, col.g, col.b, 200 * ratesBtn.TooltipAlpha)
                    surface.SetMaterial(iconMat)
                    surface.DrawTexturedRect(rx + 10, ry + 5, 24, 24)
                end
                
                -- Texts
                T:DrawTextShadow(label, "OpiumUI_StandardSubHeader", rx + 42, ry + bh/2, ColorAlpha(col, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                T:DrawTextShadow(pct, "OpiumUI_StandardSubHeader", rx + bw - 10, ry + bh/2, ColorAlpha(col, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            
            local rates = OPIUM_UI.Config.Gacha and OPIUM_UI.Config.Gacha.Rates or {common=60, rare=25, epic=10, legend=4, transcendent=1}
            local totalWeight = 0
            for k,v in pairs(rates) do totalWeight = totalWeight + v end
            
            local function GetRatePct(rarity)
                local weight = rates[rarity] or 0
                if totalWeight == 0 then return "0%" end
                local pct = (weight / totalWeight) * 100
                -- Format to 1 decimal place if not a whole number, otherwise no decimals
                if pct == math.floor(pct) then
                    return string.format("%d%%", pct)
                else
                    return string.format("%.1f%%", pct)
                end
            end
            
            DrawRateLine(1, "common",       "Commun",       GetRatePct("common"),       Color(180, 180, 180))
            DrawRateLine(2, "rare",         "Rare",         GetRatePct("rare"),         Color(59, 130, 246))
            DrawRateLine(3, "epic",         "Épique",       GetRatePct("epic"),         Color(138, 43, 226))
            DrawRateLine(4, "legend",       "Légendaire",   GetRatePct("legend"),       Color(255, 185, 50))
            DrawRateLine(5, "transcendent", "Transcendant", GetRatePct("transcendent"), Color(255, 60, 100))
            
            T:DrawTextShadow("Garantie : Objet Épique+", "OpiumUI_Small", lx + tw/2, ly + th - 40, ColorAlpha(T.TextDim, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            T:DrawTextShadow("tous les 10 tirages.", "OpiumUI_Small", lx + tw/2, ly + th - 20, ColorAlpha(T.TextDim, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- Summon area (center)
    self.SummonArea = vgui.Create("DPanel", self)
    self.SummonArea:Dock(FILL)
    self.SummonArea:DockMargin(10, 0, 10, 10)
    self.SummonArea.T = self.T
    self.SummonArea.PulseFrac = 0

    local circleBgMat = Material("opium_ui/gacha/circle_gacha.png", "noclamp smooth")

    self.SummonArea.Paint = function(pnl, w, h)
        local T = pnl.T
        local time = CurTime()

        local cx, cy = w / 2, h / 2
        local baseRadius = math.min(w, h) * 0.32

        -- ═══════════════════════════════════
        -- CURSED ENERGY AURA (outermost pulsating field)
        -- ═══════════════════════════════════
        local auraPulse = math.sin(time * 1.5) * 0.3 + 0.7
        for layer = 3, 1, -1 do
            local auraR = baseRadius + 30 * layer * auraPulse
            local auraAlpha = (4 - layer) * 8 * auraPulse
            draw.RoundedBox(auraR, cx - auraR, cy - auraR, auraR * 2, auraR * 2,
                ColorAlpha(T.Accent, auraAlpha))
        end

        -- ═══════════════════════════════════
        -- ROTATING SEALING RINGS (3 concentric)
        -- ═══════════════════════════════════
        local segments = 64
        for ring = 1, 3 do
            local ringRadius = baseRadius + 8 * ring
            local speed = (ring % 2 == 0) and -1 or 1
            local rotOffset = time * speed * (0.4 + ring * 0.15)
            local ringAlpha = 40 + ring * 20
            local dashLen = ring * 3 + 4

            draw.NoTexture()
            for i = 0, segments - 1 do
                if i % (dashLen * 2) < dashLen then
                    local a1 = rotOffset + (i / segments) * math.pi * 2
                    local a2 = rotOffset + ((i + 1) / segments) * math.pi * 2
                    local x1, y1 = cx + math.cos(a1) * ringRadius, cy + math.sin(a1) * ringRadius
                    local x2, y2 = cx + math.cos(a2) * ringRadius, cy + math.sin(a2) * ringRadius
                    surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, ringAlpha)
                    surface.DrawLine(x1, y1, x2, y2)
                end
            end
        end

        -- ═══════════════════════════════════
        -- CURSED ENERGY PARTICLES (orbiting)
        -- ═══════════════════════════════════
        draw.NoTexture()
        for i = 1, 12 do
            local orbitR = baseRadius + 15 + math.sin(time * 0.8 + i * 2.5) * 20
            local angle = time * (0.5 + i * 0.08) + (i * math.pi * 2 / 12)
            local px = cx + math.cos(angle) * orbitR
            local py = cy + math.sin(angle) * orbitR
            local particleAlpha = 100 + math.sin(time * 3 + i) * 60
            local particleSize = 2 + math.sin(time * 2 + i * 0.5) * 1.5

            -- Particle glow
            draw.RoundedBox(particleSize + 3, px - particleSize - 3, py - particleSize - 3,
                (particleSize + 3) * 2, (particleSize + 3) * 2,
                ColorAlpha(T.AccentGold, particleAlpha * 0.3))

            -- Particle core
            draw.RoundedBox(particleSize, px - particleSize, py - particleSize,
                particleSize * 2, particleSize * 2,
                ColorAlpha(T.AccentGold, particleAlpha))
        end

        -- ═══════════════════════════════════
        -- DARK VORTEX (inner background)
        -- ═══════════════════════════════════
        for v = 5, 1, -1 do
            local vR = baseRadius - 5 + v * 3
            local vAlpha = 200 + v * 10
            draw.RoundedBox(vR, cx - vR, cy - vR, vR * 2, vR * 2,
                Color(8, 4, 20, vAlpha))
        end

        -- Inner dark circle
        draw.RoundedBox(baseRadius - 8, cx - baseRadius + 8, cy - baseRadius + 8,
            (baseRadius - 8) * 2, (baseRadius - 8) * 2, Color(12, 6, 25, 240))

        -- ═══════════════════════════════════
        -- CHARACTER IMAGE (center, dramatic)
        -- ═══════════════════════════════════
        if not circleBgMat:IsError() then
            local imgPulse = math.sin(time * 1.2) * 0.05 + 1
            local imgSize = baseRadius * 2.1 * imgPulse
            local maskRadius = baseRadius - 8 -- align with inner dark circle
            
            -- STENCIL MASK
            render.ClearStencil()
            render.SetStencilEnable(true)
            
            render.SetStencilWriteMask(255)
            render.SetStencilTestMask(255)
            render.SetStencilReferenceValue(1)
            
            render.SetStencilFailOperation(STENCIL_KEEP)
            render.SetStencilZFailOperation(STENCIL_KEEP)
            render.SetStencilPassOperation(STENCIL_REPLACE)
            render.SetStencilCompareFunction(STENCIL_ALWAYS)
            
            -- Draw mask shape (circle)
            local poly = {}
            local segs = 64
            for i = 0, segs - 1 do
                local a = math.rad((i / segs) * -360)
                table.insert(poly, { x = cx + math.sin(a) * maskRadius, y = cy + math.cos(a) * maskRadius })
            end
            
            -- Only write to stencil, not to screen
            render.OverrideColorWriteEnable(true, false)
            draw.NoTexture()
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawPoly(poly)
            render.OverrideColorWriteEnable(false, false)
            
            -- Draw Image only where mask is drawn
            render.SetStencilCompareFunction(STENCIL_EQUAL)
            
            surface.SetDrawColor(255, 255, 255, 70 + auraPulse * 30)
            surface.SetMaterial(circleBgMat)
            surface.DrawTexturedRect(cx - imgSize / 2, cy - imgSize / 2, imgSize, imgSize)
            
            render.SetStencilEnable(false)
        end

        -- ═══════════════════════════════════
        -- INNER GLOW RING (around image)
        -- ═══════════════════════════════════
        local innerRingR = baseRadius - 5
        local innerSegments = 48
        local innerRot = -time * 0.3
        for i = 0, innerSegments - 1 do
            local a1 = innerRot + (i / innerSegments) * math.pi * 2
            local a2 = innerRot + ((i + 1) / innerSegments) * math.pi * 2
            local brightness = math.sin(a1 * 3 + time * 2) * 0.5 + 0.5
            local x1, y1 = cx + math.cos(a1) * innerRingR, cy + math.sin(a1) * innerRingR
            local x2, y2 = cx + math.cos(a2) * innerRingR, cy + math.sin(a2) * innerRingR
            surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 40 + brightness * 80)
            surface.DrawLine(x1, y1, x2, y2)
        end

        -- ═══════════════════════════════════
        -- GACHA TITLE TEXT (bottom)
        -- ═══════════════════════════════════
        local textAlpha = 120 + math.sin(time * 1.5) * 40
        T:DrawTextShadow("Tentez de tirer le gros lot", "OpiumUI_GachaTitle", cx, cy + baseRadius + 35,
            ColorAlpha(T.AccentGold, textAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- ═══════════════════════════════════
        -- SUMMONING ACTIVATION OVERLAY
        -- ═══════════════════════════════════
        if pnl.Summoning then
            local sumElapsed = time - (pnl.SummonStart or time)
            local intensity = math.min(sumElapsed / 2, 1)


            -- Converging energy bolts
            for i = 1, 16 do
                local angle = (i / 16) * math.pi * 2 + time * 2
                local dist = math.max(10, 200 * (1 - intensity))
                local px = cx + math.cos(angle) * dist
                local py = cy + math.sin(angle) * dist
                draw.RoundedBox(3, px - 3, py - 3, 6, 6,
                    ColorAlpha(T.AccentGold, intensity * 200))
            end

        end
    end

    -- Buttons area (top, buttons on opposite sides)
    self.BtnArea = vgui.Create("DPanel", self)
    self.BtnArea:Dock(BOTTOM)       -- ← TOP au lieu de BOTTOM
    self.BtnArea:SetTall(100)     -- ← hauteur de la zone (augmente = plus grand)
    self.BtnArea:DockMargin(80, 10, 80, 100)  -- ← marges (gauche, haut, droite, bas)
    self.BtnArea.Paint = function() end

    -- Helper: create a gacha summon button (pure code-drawn, no images)
    local function CreateSummonButton(parent, label, cost, accentColor, rarityID)
        local btn = vgui.Create("DPanel", parent)
        btn.T = OPIUM_UI.Theme
        btn.HoverFrac = 0
        btn.Label = label
        btn.Cost = cost
        btn.Accent = accentColor
        btn.PressAnim = 0
        btn.RarityID = rarityID or "common"

        btn.OnMousePressed = function(pnl, keyCode)
            if keyCode == MOUSE_LEFT then
                pnl.PressAnim = 1
                if pnl.DoClick then pnl:DoClick() end
            end
        end

        btn.OnCursorEntered = function(pnl) pnl.Hovered = true end
        btn.OnCursorExited = function(pnl) pnl.Hovered = false end

        btn.Think = function(pnl)
            pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl.Hovered and 1 or 0, 12)
            pnl.PressAnim = OPIUM_UI.Anim:SmoothLerp(pnl.PressAnim, 0, 8)
        end

        btn.Paint = function(pnl, w, h)
            DisableClipping(true)
            local T = pnl.T
            local time = CurTime()
            local hf = pnl.HoverFrac
            local accent = pnl.Accent
            local press = pnl.PressAnim or 0
            
            -- Scale animation
            local scale = 1 + hf * 0.05 - press * 0.03
            local sw, sh = w * scale, h * scale
            local sx, sy = (w - sw) / 2, (h - sh) / 2
            
            -- ========== MAIN BODY ==========
            -- Outer clean glow (using sprite material instead of duped boxes)
            local glowPulse = math.sin(time * 2.5) * 0.3 + 0.7
            local glowAlpha = (15 + hf * 60) * glowPulse
            surface.SetDrawColor(accent.r, accent.g, accent.b, glowAlpha)
            surface.SetMaterial(glowSpriteMat)
            -- the glow material spreads out from the center, so we draw it larger than the button
            local gsX, gsY = sx - 30, sy - 30
            local gsW, gsH = sw + 60, sh + 60
            surface.DrawTexturedRect(gsX, gsY, gsW, gsH)
            
            -- Dark base
            draw.RoundedBox(10, sx, sy, sw, sh, Color(T.Background.r, T.Background.g, T.Background.b, 240))
            
            -- Inner gradient glow (bottom-up)
            local gradMat = Material("gui/gradient_up")
            surface.SetMaterial(gradMat)
            surface.SetDrawColor(accent.r, accent.g, accent.b, 20 + hf * 30)
            surface.DrawTexturedRect(sx, sy, sw, sh)
            
            -- Top highlight line
            draw.RoundedBoxEx(10, sx, sy, sw, 3, ColorAlpha(accent, 120 + hf * 135), true, true, false, false)
            
            -- Animated border
            local borderAlpha = 60 + hf * 120 + math.sin(time * 3) * 20
            surface.SetDrawColor(accent.r, accent.g, accent.b, borderAlpha)
            surface.DrawOutlinedRect(sx + 1, sy + 1, sw - 2, sh - 2, 1)
            
            -- Inner accent frame (double border effect)
            surface.SetDrawColor(accent.r, accent.g, accent.b, 15 + hf * 25)
            surface.DrawOutlinedRect(sx + 4, sy + 4, sw - 8, sh - 8, 1)
            
            -- ========== ENERGY PARTICLES ==========
            if hf > 0.05 then
                draw.NoTexture()
                for i = 1, 6 do
                    local px = sx + math.sin(time * 2 + i * 1.2) * (sw * 0.35) + sw / 2
                    local py = sy + math.cos(time * 1.5 + i * 0.9) * (sh * 0.25) + sh / 2
                    local ps = 2 + math.sin(time * 4 + i) * 1
                    local pa = hf * (100 + math.sin(time * 3 + i) * 50)
                    draw.RoundedBox(ps, px - ps, py - ps, ps * 2, ps * 2,
                        Color(accent.r, accent.g, accent.b, pa))
                end
            end

            -- ========== RARITY ICON (top center) ==========
            local cx = w / 2
            local iconMat = OPIUM_UI.GachaAnim and OPIUM_UI.GachaAnim:GetRarityIcon(pnl.RarityID)
            if iconMat and not iconMat:IsError() then
                local iconSize = 40 + hf * 6
                local iconX = cx - iconSize / 2
                local iconY = sy - 25
                local pulse = math.sin(time * 3) * 0.5 + 0.5
                
                -- Glow behind icon
                surface.SetDrawColor(accent.r, accent.g, accent.b, 40 + hf * 60 + pulse * 20)
                surface.SetMaterial(iconMat)
                surface.DrawTexturedRect(iconX - 4, iconY - 4, iconSize + 8, iconSize + 8)
                
                -- Icon
                surface.SetDrawColor(255, 255, 255, 200 + hf * 55)
                surface.SetMaterial(iconMat)
                surface.DrawTexturedRect(iconX, iconY, iconSize, iconSize)
            end
            
            -- ========== LABEL ==========
            local labelY = sy + sh * 0.52
            local labelCol = T:LerpColor(hf, T.Text, accent)
            T:DrawTextShadow(pnl.Label, "OpiumUI_SubHeader", cx, labelY, labelCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2)
            
            -- ========== COST ==========
            local costY = sy + sh * 0.78
            local costText = "x" .. pnl.Cost
            T:DrawTextShadow(costText, "OpiumUI_Body", cx, costY, ColorAlpha(T.TextDim, 150 + hf * 105), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            
            -- ========== SIDE ACCENT LINES ==========
            local lineAlpha = 40 + hf * 80
            local lineLen = 15 + hf * 10
            surface.SetDrawColor(accent.r, accent.g, accent.b, lineAlpha)
            -- Left
            surface.DrawLine(sx + 8, sy + sh / 2 - lineLen, sx + 8, sy + sh / 2 + lineLen)
            surface.DrawLine(sx + 10, sy + sh / 2 - lineLen + 3, sx + 10, sy + sh / 2 + lineLen - 3)
            -- Right
            surface.DrawLine(sx + sw - 8, sy + sh / 2 - lineLen, sx + sw - 8, sy + sh / 2 + lineLen)
            surface.DrawLine(sx + sw - 10, sy + sh / 2 - lineLen + 3, sx + sw - 10, sy + sh / 2 + lineLen - 3)
            
            DisableClipping(false)
        end

        return btn
    end

    -- Summon x1 button (LEFT) - common rarity icon
    self.SummonBtn = CreateSummonButton(self.BtnArea,
        OPIUM_UI:Lang("gacha_summon"), 1,
        OPIUM_UI.Theme.Accent, "common")
    self.SummonBtn:Dock(LEFT)
    self.SummonBtn:SetWide(220)
    self.SummonBtn:DockMargin(0, 5, 0, 5)
    self.SummonBtn.DoClick = function()
        self:DoSummon(1)
    end

    -- Summon x10 button (RIGHT) - transcendent rarity icon
    self.SummonBtn10 = CreateSummonButton(self.BtnArea,
        OPIUM_UI:Lang("gacha_summon_10"), 10,
        OPIUM_UI.Theme.AccentGold, "transcendent")
    self.SummonBtn10:Dock(RIGHT)
    self.SummonBtn10:SetWide(220)
    self.SummonBtn10:DockMargin(0, 5, 0, 5)
    self.SummonBtn10.DoClick = function()
        self:DoSummon(10)
    end
end

function PANEL:DoSummon(count)
    -- Check ticket balance locally first
    local tickets = IsValid(LocalPlayer()) and (LocalPlayer().OpiumUI_Tickets or 0) or 0
    if tickets < count then
        surface.PlaySound("button_click_opium.wav")
        if DarkRP and DarkRP.notify then
            DarkRP.notify(LocalPlayer(), 1, 4, "Pas assez de Talismans !")
        end
        return
    end

    if self.NextSummon and CurTime() < self.NextSummon then
        if DarkRP and DarkRP.notify then
            DarkRP.notify(LocalPlayer(), 1, 4, "Veuillez patienter avant la prochaine invocation.")
        end
        return
    end
    self.NextSummon = CurTime() + 3

    -- Prevent double-clicking during animation
    if self.Summoning then return end
    self.Summoning = true

    -- Trigger the summoning circle buildup animation
    self.SummonArea.Summoning = true
    self.SummonArea.SummonStart = CurTime()

    surface.PlaySound("ambient/energy/weld1.wav")

    -- Send request to server
    net.Start("OpiumUI_GachaSummon")
    net.WriteUInt(count, 8)
    net.SendToServer()
end

function PANEL:PerformLayout(w, h)
    if IsValid(self.TopNav) then
        self.TopNav:SetWide(math.max(400, w * 0.5))
    end
end

function PANEL:Paint(w, h)
    -- Transparent background
end

vgui.Register("OpiumUI_GachaPanel", PANEL, "DPanel")

-- Receive the real results from the server
net.Receive("OpiumUI_GachaResult", function()
    local count = net.ReadUInt(8)
    if count == 0 then
        -- Error occurred (e.g., too fast, or server didn't think we had enough tickets)
        local err = net.ReadString()
        if IsValid(OPIUM_UI.Menu) and IsValid(OPIUM_UI.Menu.ContentArea) then
            for _, child in ipairs(OPIUM_UI.Menu.ContentArea:GetChildren()) do
                if child:GetName() == "OpiumUI_GachaPanel" then
                    child.Summoning = false
                    child.SummonArea.Summoning = false
                end
            end
        end
        return
    end

    local results = {}
    for i = 1, count do
        table.insert(results, { rarity = net.ReadString(), name = "Objet Inconnu" }) -- Note: Server currently only sends rarity, animate might need names
    end
    
    -- Inject Transcendent Override if command was used
    if OPIUM_UI and OPIUM_UI.TestForceTranscendent then
        -- Only replace the first card with Transcendent so we don't get 10 of them
        if #results > 0 then
            results[1] = { rarity = "transcendent", name = "Gojo Satoru" }
        end
    end

    -- Find the open Gacha panel and trigger the animation
    if IsValid(OPIUM_UI.Menu) and IsValid(OPIUM_UI.Menu.ContentArea) then
        for _, child in ipairs(OPIUM_UI.Menu.ContentArea:GetChildren()) do
            if child:GetName() == "OpiumUI_GachaPanel" then
                -- Wait for the buildup animation to finish (about 2.2 seconds total, we already started it)
                local elapsed = CurTime() - (child.SummonArea.SummonStart or CurTime())
                local remaining = math.max(0.1, 2.2 - elapsed)
                
                timer.Simple(remaining, function()
                    if not IsValid(child) then return end
                    OPIUM_UI.GachaAnim:Play(results)

                    -- Reset summoning state after animation starts
                    timer.Simple(0.5, function()
                        if not IsValid(child) then return end
                        child.Summoning = false
                        child.SummonArea.Summoning = false
                    end)
                end)
            end
        end
    end
end)




