--[[
    Opium's UI - Info Panel
    Crystal Shard Skill Tree layout
    3D player model centered with stat shards orbiting around it
]]

local PANEL = {}

-- Load HP shard background image
local hpBgMat = Material("opium_ui/information/button_hp.png", "noclamp smooth")

-- Load Armor shard background image
local armorBgMat = Material("opium_ui/information/button_armor.png", "noclamp smooth")

-- Load Money shard background image
local moneyBgMat = Material("opium_ui/information/button_money.png", "noclamp smooth")

-- Load Salary shard background image
local salaryBgMat = Material("opium_ui/information/button_salary.png", "noclamp smooth")

-- ═══════════════════════════════════
-- Themed Input Popup (replaces Derma_StringRequest)
-- ═══════════════════════════════════
local function OpiumInputPopup(title, desc, default, onConfirm)
    -- Remove existing popup
    if IsValid(OPIUM_UI._InfoPopup) then OPIUM_UI._InfoPopup:Remove() end

    local T = OPIUM_UI.Theme
    local popW, popH = 360, 170

    local bg = vgui.Create("DFrame")
    bg:SetSize(ScrW(), ScrH())
    bg:SetPos(0, 0)
    bg:SetTitle("")
    bg:ShowCloseButton(false)
    bg:SetDraggable(false)
    bg:MakePopup()
    bg:SetKeyboardInputEnabled(true)
    bg:SetMouseInputEnabled(true)
    bg.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 150))
    end

    local frame = vgui.Create("DPanel", bg)
    frame:SetSize(popW, popH)
    frame:Center()
    frame.Paint = function(pnl, w, h)
        local T = OPIUM_UI.Theme
        -- Glass card
        draw.RoundedBox(8, 0, 0, w, h, Color(T.Background.r, T.Background.g, T.Background.b, 240))
        -- Inner light
        draw.RoundedBoxEx(8, 0, 0, w, h * 0.4, Color(T.Surface.r, T.Surface.g, T.Surface.b, 25), true, true, false, false)
        -- Corner accent bars
        local bl = 25
        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 50)
        surface.DrawRect(0, 0, bl, 1) surface.DrawRect(0, 0, 1, bl)
        surface.DrawRect(w - bl, 0, bl, 1) surface.DrawRect(w - 1, 0, 1, bl)
        surface.DrawRect(0, h - 1, bl, 1) surface.DrawRect(0, h - bl, 1, bl)
        surface.DrawRect(w - bl, h - 1, bl, 1) surface.DrawRect(w - 1, h - bl, 1, bl)
        -- Border
        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 20)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end

    -- Title
    local lbl = vgui.Create("DLabel", frame)
    lbl:SetText(title)
    lbl:SetFont("OpiumUI_SubHeader")
    lbl:SetTextColor(T.AccentGold)
    lbl:Dock(TOP)
    lbl:DockMargin(20, 12, 20, 0)
    lbl:SetContentAlignment(5)

    -- Description
    local descLbl = vgui.Create("DLabel", frame)
    descLbl:SetText(desc)
    descLbl:SetFont("OpiumUI_Small")
    descLbl:SetTextColor(T.TextDim)
    descLbl:Dock(TOP)
    descLbl:DockMargin(20, 4, 20, 0)
    descLbl:SetContentAlignment(5)

    -- Text entry
    local entry = vgui.Create("DTextEntry", frame)
    entry:Dock(TOP)
    entry:DockMargin(30, 8, 30, 0)
    entry:SetTall(28)
    entry:SetText(default or "")
    entry:SetFont("OpiumUI_Body")
    entry:SetTextColor(T.Text)
    entry:SetCursorColor(T.AccentGold)
    entry:SetHighlightColor(Color(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 80))
    entry.Paint = function(pnl, w, h)
        local T = OPIUM_UI.Theme
        draw.RoundedBox(4, 0, 0, w, h, Color(T.Background.r, T.Background.g, T.Background.b, 200))
        pnl:DrawTextEntryText(T.Text, T.AccentGold, T.Text)
        -- Bottom accent line
        local focused = pnl:HasFocus()
        local lineAlpha = focused and 180 or 40
        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, lineAlpha)
        surface.DrawRect(2, h - 2, w - 4, 1)
    end
    entry.OnEnter = function()
        if onConfirm then onConfirm(entry:GetText()) end
        bg:Remove()
    end

    -- Buttons row
    local btnRow = vgui.Create("DPanel", frame)
    btnRow:Dock(TOP)
    btnRow:DockMargin(30, 8, 30, 0)
    btnRow:SetTall(30)
    btnRow.Paint = function() end

    -- Confirm button
    local confirmBtn = vgui.Create("DButton", btnRow)
    confirmBtn:SetText("")
    confirmBtn:Dock(LEFT)
    confirmBtn:SetWide(140)
    confirmBtn.HoverFrac = 0
    confirmBtn.Paint = function(pnl, w, h)
        local T = OPIUM_UI.Theme
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 10)
        local hf = pnl.HoverFrac
        draw.RoundedBox(4, 0, 0, w, h, Color(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 30 + hf * 50))
        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 60 + hf * 120)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("Confirmer", "OpiumUI_Small", w/2, h/2, ColorAlpha(T.AccentGold, 180 + hf * 75), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    confirmBtn.DoClick = function()
        surface.PlaySound("button_click_opium.wav")
        if onConfirm then onConfirm(entry:GetText()) end
        bg:Remove()
    end

    -- Cancel button
    local cancelBtn = vgui.Create("DButton", btnRow)
    cancelBtn:SetText("")
    cancelBtn:Dock(RIGHT)
    cancelBtn:SetWide(140)
    cancelBtn.HoverFrac = 0
    cancelBtn.Paint = function(pnl, w, h)
        local T = OPIUM_UI.Theme
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 10)
        local hf = pnl.HoverFrac
        draw.RoundedBox(4, 0, 0, w, h, Color(T.Surface.r, T.Surface.g, T.Surface.b, 40 + hf * 40))
        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 30 + hf * 60)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText("Annuler", "OpiumUI_Small", w/2, h/2, ColorAlpha(T.TextDim, 150 + hf * 105), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    cancelBtn.DoClick = function()
        surface.PlaySound("button_click_opium.wav")
        bg:Remove()
    end

    -- Focus entry
    timer.Simple(0.05, function()
        if IsValid(entry) then
            entry:RequestFocus()
            entry:SelectAllText()
        end
    end)

    OPIUM_UI._InfoPopup = bg
end

-- Big font for the info title
surface.CreateFont("OpiumUI_InfoTitle", {
    font = "Poppins",
    size = 42,
    weight = 800,
    antialias = true,
    extended = true,
})

--- Draw a crystal shard shape (angled parallelogram) using DrawPoly
-- @param shardAngle: tilt angle in degrees (positive = lean right)
local function DrawCrystalShard(x, y, w, h, shardAngle, fillColor, borderColor, glowColor)
    local D = OPIUM_UI.Draw
    local skew = math.tan(math.rad(shardAngle or 8)) * h

    local poly = {
        { x = x + skew,     y = y },           -- top-left
        { x = x + w + skew, y = y },           -- top-right
        { x = x + w,        y = y + h },       -- bottom-right
        { x = x,            y = y + h },       -- bottom-left
    }

    -- Glow behind shard
    if glowColor then
        for glow = 3, 1, -1 do
            local glowPoly = {}
            for _, v in ipairs(poly) do
                glowPoly[#glowPoly + 1] = { x = v.x, y = v.y }
            end
            -- Expand slightly
            glowPoly[1].x = glowPoly[1].x - glow
            glowPoly[1].y = glowPoly[1].y - glow
            glowPoly[2].x = glowPoly[2].x + glow
            glowPoly[2].y = glowPoly[2].y - glow
            glowPoly[3].x = glowPoly[3].x + glow
            glowPoly[3].y = glowPoly[3].y + glow
            glowPoly[4].x = glowPoly[4].x - glow
            glowPoly[4].y = glowPoly[4].y + glow

            draw.NoTexture()
            surface.SetDrawColor(ColorAlpha(glowColor, (4 - glow) * 8))
            surface.DrawPoly(glowPoly)
        end
    end

    -- Fill
    draw.NoTexture()
    surface.SetDrawColor(fillColor)
    surface.DrawPoly(poly)

    -- Internal gradient overlay (dark at bottom)
    for row = 0, h - 1 do
        local frac = row / h
        local rowSkew = skew * (1 - frac)
        local a = frac * 40
        surface.SetDrawColor(0, 0, 0, a)
        surface.DrawRect(x + rowSkew, y + row, w, 1)
    end

    -- Border lines
    if borderColor then
        surface.SetDrawColor(borderColor)
        for i = 1, #poly do
            local p1 = poly[i]
            local p2 = poly[i % #poly + 1]
            surface.DrawLine(p1.x, p1.y, p2.x, p2.y)
        end
    end

    return poly
end

--- Draw a stat inside a crystal shard
local function DrawShardStat(T, x, y, w, h, skewAngle, label, value, barFrac, barColor, accentColor)
    local time = CurTime()
    local skew = math.tan(math.rad(skewAngle or 8)) * h
    local midSkew = skew * 0.5

    -- Label
    T:DrawTextShadow(label, "OpiumUI_Body", x + midSkew + 12, y + 4, T.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    -- Value
    T:DrawTextShadow(value, "OpiumUI_SubHeader", x + midSkew + 12, y + 38, accentColor or T.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    -- Progress bar (if provided) — shard style (skewed)
    if barFrac then
        local barX = x + 10
        local barY = y + h - 20
        local barW = w - 20
        local barH = 8
        local barSkew = math.tan(math.rad(skewAngle or 6)) * barH

        -- Bar bg (parallelogram)
        draw.NoTexture()
        surface.SetDrawColor(0, 0, 0, 140)
        surface.DrawPoly({
            { x = barX + barSkew,          y = barY },
            { x = barX + barW + barSkew,   y = barY },
            { x = barX + barW,             y = barY + barH },
            { x = barX,                    y = barY + barH },
        })

        -- Bar fill (parallelogram, clipped to barFrac)
        local fillW = barW * barFrac
        if fillW > 1 then
            local fillSkewEnd = barSkew * (1 - barFrac)
            draw.NoTexture()
            surface.SetDrawColor(barColor.r, barColor.g, barColor.b, 220)
            surface.DrawPoly({
                { x = barX + barSkew,              y = barY },
                { x = barX + fillW + fillSkewEnd,  y = barY },
                { x = barX + fillW,                y = barY + barH },
                { x = barX,                        y = barY + barH },
            })

            -- Bright edge highlight at fill end
            surface.SetDrawColor(barColor.r, barColor.g, barColor.b, 255)
            surface.DrawLine(barX + fillW + fillSkewEnd, barY, barX + fillW, barY + barH)
        end

        -- Border outline
        surface.SetDrawColor(ColorAlpha(barColor, 60))
        surface.DrawLine(barX + barSkew, barY, barX + barW + barSkew, barY)
        surface.DrawLine(barX + barW + barSkew, barY, barX + barW, barY + barH)
        surface.DrawLine(barX + barW, barY + barH, barX, barY + barH)
        surface.DrawLine(barX, barY + barH, barX + barSkew, barY)
    end
end

--- Draw a curved sealing arc from shard to center (matches sealing circles)
local function DrawConnectionLine(sx, sy, ex, ey, color, progress)
    local time = CurTime()
    local D = OPIUM_UI.Draw

    -- Curved path: use a control point offset perpendicular to the line
    local mx = (sx + ex) / 2
    local my = (sy + ey) / 2
    local dx = ex - sx
    local dy = ey - sy
    local len = math.sqrt(dx * dx + dy * dy)
    -- Perpendicular offset for the curve (30% of distance)
    local perpX = -dy / len * len * 0.15
    local perpY =  dx / len * len * 0.15
    local cpx = mx + perpX
    local cpy = my + perpY

    -- Draw curved line as segments (quadratic bezier)
    local steps = 24
    local prevX, prevY
    for i = 0, steps do
        local t = i / steps
        if t > progress then break end

        -- Quadratic bezier: B(t) = (1-t)^2*P0 + 2*(1-t)*t*CP + t^2*P1
        local u = 1 - t
        local lx = u * u * sx + 2 * u * t * cpx + t * t * ex
        local ly = u * u * sy + 2 * u * t * cpy + t * t * ey

        if prevX then
            -- Fade alpha toward middle of curve
            local fadeAlpha = math.sin(t * math.pi) * (color.a or 50)
            -- Subtle pulse animation
            local pulse = 0.8 + math.sin(time * 2 + t * 10) * 0.2

            surface.SetDrawColor(color.r, color.g, color.b, fadeAlpha * pulse)
            surface.DrawLine(prevX, prevY, lx, ly)

            -- Small tick marks every few segments (sealing circle style)
            if i % 6 == 0 and i > 0 and i < steps then
                local nx = -(ly - prevY)
                local ny = (lx - prevX)
                local nLen = math.sqrt(nx * nx + ny * ny)
                if nLen > 0.1 then
                    nx, ny = nx / nLen * 4, ny / nLen * 4
                    local T = OPIUM_UI.Theme
                    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, fadeAlpha * 0.6)
                    surface.DrawLine(lx - nx, ly - ny, lx + nx, ly + ny)
                end
            end
        end

        prevX, prevY = lx, ly
    end

    -- Glowing diamond at the shard end
    D:Diamond(sx, sy, 3, 3, ColorAlpha(color, 100 * progress))
    D:DiamondOutline(sx, sy, 5, 5, ColorAlpha(color, 40 * progress), 1)
end


function PANEL:Init()
    self.T = OPIUM_UI.Theme
    self.AnimFracs = {
        hp = 0,
        armor = 0,
        money = 0,
    }

    -- Hover fractions for shard scale animation
    self.ShardHover = { 0, 0, 0, 0 }

    -- 3D Model Panel (centered)
    self.ModelPanel = vgui.Create("DModelPanel", self)
    self.ModelPanel:SetFOV(36)
    self.ModelPanel:SetAnimated(true)
    self.ModelPanel:SetCamPos(Vector(80, 0, 55))
    self.ModelPanel:SetLookAt(Vector(0, 0, 38))

    -- Set model
    local ply = LocalPlayer()
    if IsValid(ply) then
        self.ModelPanel:SetModel(ply:GetModel())
    end

    self.ModelPanel.LayoutEntity = function(pnl, ent)
        ent:SetAngles(Angle(0, pnl.LastAngle or 45, 0))
    end

    -- Drag to rotate
    self.ModelPanel.LastAngle = 45
    self.ModelPanel.Dragging = false
    self.ModelPanel.DragStartX = 0

    self.ModelPanel.OnMousePressed = function(pnl, keyCode)
        if keyCode == MOUSE_LEFT then
            pnl.Dragging = true
            pnl.DragStartX = gui.MouseX()
        end
    end

    self.ModelPanel.OnMouseReleased = function(pnl, keyCode)
        if keyCode == MOUSE_LEFT then
            pnl.Dragging = false
        end
    end

    self.ModelPanel.Think = function(pnl)
        if pnl.Dragging then
            local mx = gui.MouseX()
            local diff = mx - pnl.DragStartX
            pnl.LastAngle = (pnl.LastAngle or 45) + diff * 0.5
            pnl.DragStartX = mx
        end

        -- Update model if player changed
        local ply = LocalPlayer()
        if IsValid(ply) then
            if pnl:GetModel() ~= ply:GetModel() then
                pnl:SetModel(ply:GetModel())
            end
            
            -- Sync bodygroups and skin from player
            local ent = pnl:GetEntity()
            if IsValid(ent) then
                if ent:GetSkin() ~= ply:GetSkin() then
                    ent:SetSkin(ply:GetSkin())
                end
                for i = 0, ply:GetNumBodyGroups() - 1 do
                    if ent:GetBodygroup(i) ~= ply:GetBodygroup(i) then
                        ent:SetBodygroup(i, ply:GetBodygroup(i))
                    end
                end
            end
        end
    end

    -- Decorations over the model (PaintOver keeps the 3D model rendering intact)
    self.ModelPanel.PaintOver = function(pnl, w, h)
        local T = OPIUM_UI.Theme
        local D = OPIUM_UI.Draw
        local time = CurTime()

        -- Subtle circular platform (small)
        local cx, cy = w / 2, h * 0.88
        D:CircleOutline(cx, cy, w * 0.12, ColorAlpha(T.Accent, 15), 1, 32)
        D:CircleOutline(cx, cy, w * 0.14, ColorAlpha(T.AccentGold, 8), 1, 32)

        -- Animated inner ring (small)
        local ringAlpha = 10 + math.sin(time * 1.5) * 5
        D:CircleOutline(cx, cy, w * 0.08, ColorAlpha(T.Accent, ringAlpha), 1, 24)
    end

    -- Button to go to cosmetics (Right side)
    self.BtnCosmetics = vgui.Create("DButton", self)
    self.BtnCosmetics:SetZPos(100)
    self.BtnCosmetics:SetText("")
    self.BtnCosmetics.HoverFrac = 0
    self.BtnCosmetics.Paint = function(pnl, w, h)
        local T = OPIUM_UI.Theme
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 15)
        local hf = pnl.HoverFrac
        
        -- Text "Personnage"
        local textColor = T:LerpColor(hf, T.TextDim, T.Text)
        draw.SimpleText("Personnage", "OpiumUI_Small", w - 45, h/2, textColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        
        -- Thick Arrow Triangle to the right
        local ax, ay = w - 20, h/2
        local size = 10
        local arrowColor = T:LerpColor(hf, T.TextDim, T.AccentGold)
        local arrowAlpha = 150 + hf * 105
        
        draw.NoTexture()
        surface.SetDrawColor(arrowColor.r, arrowColor.g, arrowColor.b, arrowAlpha)
        surface.DrawPoly({
            { x = ax - size, y = ay - size },
            { x = ax + size, y = ay },
            { x = ax - size, y = ay + size }
        })
    end
    self.BtnCosmetics.DoClick = function()
        surface.PlaySound("button_click_opium.wav")
        if IsValid(self:GetParent()) and self:GetParent().GoToCosmetics then
            self:GetParent():GoToCosmetics()
        else
            local p = self:GetParent()
            while IsValid(p) do
                if p.GoToCosmetics then
                    p:GoToCosmetics()
                    break
                end
                p = p:GetParent()
            end
        end
    end

    -- ═══════════════════════════════════
    -- BOTTOM ACTION BAR
    -- ═══════════════════════════════════
    self.BottomBar = vgui.Create("DPanel", self)
    self.BottomBar:SetZPos(50)
    self.BottomBar.Paint = function() end

    -- Action buttons container (left)
    self.ActionGrid = vgui.Create("DPanel", self.BottomBar)
    self.ActionGrid.Paint = function() end

    local actionDefs = {
        { label = "Changer Nom RP",    icon = "N", action = function()
            OpiumInputPopup("Nom RP", "Entrez votre nouveau nom RP :", LocalPlayer():Nick(), function(text)
                if text and #text > 0 then
                    RunConsoleCommand("darkrp", "rpname", text)
                end
            end)
        end },
        { label = "Identite",     icon = "ID", action = function()
            local ply = LocalPlayer()
            local name = ply:Nick()
            local job = (ply.getDarkRPVar and ply:getDarkRPVar("job")) or "N/A"
            RunConsoleCommand("say", "/me presente son identite : " .. name .. " - " .. job)
        end },
        { label = "Give Money",         icon = "$+", action = function()
            local ply = LocalPlayer()
            local tr = ply:GetEyeTrace()
            if IsValid(tr.Entity) and tr.Entity:IsPlayer() and tr.Entity:GetPos():DistToSqr(ply:GetPos()) < 40000 then
                OpiumInputPopup("Give Money", "Montant a donner :", "100", function(text)
                    local amt = tonumber(text)
                    if amt and amt > 0 then
                        RunConsoleCommand("darkrp", "give", amt)
                    end
                end)
            else
                if DarkRP and DarkRP.notify then
                    DarkRP.notify(ply, 1, 4, "Aucun joueur n'est en face de vous")
                end
            end
        end },
        { label = "Drop Money",         icon = "$", action = function()
            OpiumInputPopup("Drop Money", "Montant a jeter :", "100", function(text)
                local amt = tonumber(text)
                if amt and amt > 0 then
                    RunConsoleCommand("darkrp", "dropmoney", amt)
                end
            end)
        end },
        { label = "Drop Weapon",        icon = "W", action = function()
            RunConsoleCommand("darkrp", "dropweapon")
        end },
        { label = "Sell All Doors",     icon = "D", action = function()
            RunConsoleCommand("darkrp", "sellalldoors")
        end },
    }

    self.ActionBtns = {}
    for i, def in ipairs(actionDefs) do
        local btn = vgui.Create("DButton", self.ActionGrid)
        btn:SetText("")
        btn.HoverFrac = 0
        btn.PressFrac = 0
        btn.Def = def
        btn.BtnIndex = i
        btn.Paint = function(pnl, w, h)
            local T = OPIUM_UI.Theme
            local D = OPIUM_UI.Draw
            pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 10)
            pnl.PressFrac = OPIUM_UI.Anim:SmoothLerp(pnl.PressFrac, 0, 6)
            local hf = pnl.HoverFrac
            local pf = pnl.PressFrac
            local time = CurTime()

            -- Press squeeze
            local scale = 1 - pf * 0.04
            local sw, sh = w * scale, h * scale
            local sx, sy = (w - sw) / 2, (h - sh) / 2

            -- ── Glass card base ──
            draw.RoundedBox(6, sx, sy, sw, sh, Color(T.Background.r + 8, T.Background.g + 5, T.Background.b + 12, 210 + hf * 40))
            
            -- Inner light layer (top half, gives glass feel)
            draw.RoundedBoxEx(6, sx, sy, sw, sh * 0.45,
                Color(T.Surface.r, T.Surface.g, T.Surface.b, 30 + hf * 20), true, true, false, false)

            -- ── Animated accent underline ──
            local lineW = sw * (0.3 + hf * 0.5)
            local lineX = sx + (sw - lineW) / 2
            draw.RoundedBox(1, lineX, sy + sh - 2, lineW, 2,
                ColorAlpha(T.AccentGold, 60 + hf * 180))
            -- Glow under the line
            if hf > 0.05 then
                draw.RoundedBox(2, lineX - 2, sy + sh - 4, lineW + 4, 4,
                    ColorAlpha(T.AccentGold, hf * 20))
            end

            -- ── Border ──
            surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 18 + hf * 40)
            surface.DrawOutlinedRect(sx, sy, sw, sh, 1)

            -- ── Label (centered) ──
            local labelCol = T:LerpColor(hf, T.TextDim, Color(255, 255, 255))
            draw.SimpleText(pnl.Def.label, "OpiumUI_Small", sx + sw / 2, sy + sh / 2 - 1, labelCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- ── Micro sparkles on hover ──
            if hf > 0.3 then
                for sp = 1, 3 do
                    local spX = sx + math.sin(time * 1.5 + sp * 2.1 + pnl.BtnIndex) * (sw * 0.3) + sw / 2
                    local spY = sy + math.cos(time * 2 + sp * 1.7) * (sh * 0.2) + sh / 2
                    local spA = hf * (40 + math.sin(time * 4 + sp) * 20)
                    draw.RoundedBox(1, spX - 1, spY - 1, 2, 2, ColorAlpha(T.AccentGold, spA))
                end
            end
        end
        btn.OnMousePressed = function(pnl, keyCode)
            if keyCode == MOUSE_LEFT then
                pnl.PressFrac = 1
                surface.PlaySound("button_click_opium.wav")
                def.action()
            end
        end
        self.ActionBtns[i] = btn
    end

    -- ═══════════════════════════════════
    -- STAFF ONLINE (right side, frameless with scroll)
    -- ═══════════════════════════════════
    self.StaffPanel = vgui.Create("DPanel", self)
    self.StaffPanel:SetZPos(50)
    self.StaffPanel.Paint = function(pnl, w, h)
        local T = OPIUM_UI.Theme
        local D = OPIUM_UI.Draw

        -- Title
        draw.SimpleText("Staff en ligne", "OpiumUI_Body", 8, 6, T.AccentGold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        -- Separator line under title
        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 35)
        surface.DrawRect(8, 22, w * 0.4, 1)
        D:Diamond(8 + w * 0.4 + 4, 23, 2, 2, ColorAlpha(T.AccentGold, 70))

        -- Decorative corner accent bars (simulating a partial frame)
        local barLen = 20
        local a = 50
        -- Top-left corner
        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, a)
        surface.DrawRect(0, 0, barLen, 1) -- horizontal
        surface.DrawRect(0, 0, 1, barLen) -- vertical
        -- Top-right corner
        surface.DrawRect(w - barLen, 0, barLen, 1)
        surface.DrawRect(w - 1, 0, 1, barLen)
        -- Bottom-left corner
        surface.DrawRect(0, h - 1, barLen, 1)
        surface.DrawRect(0, h - barLen, 1, barLen)
        -- Bottom-right corner
        surface.DrawRect(w - barLen, h - 1, barLen, 1)
        surface.DrawRect(w - 1, h - barLen, 1, barLen)
    end

    -- Scrollable staff list
    self.StaffScroll = vgui.Create("DScrollPanel", self.StaffPanel)
    self.StaffScroll.Paint = function() end

    -- Custom scrollbar style
    local sbar = self.StaffScroll:GetVBar()
    sbar:SetWide(2)
    sbar.Paint = function() end
    sbar.btnUp.Paint = function() end
    sbar.btnDown.Paint = function() end
    sbar.btnGrip.Paint = function(s, w, h)
        local T = OPIUM_UI.Theme
        draw.RoundedBox(1, 0, 0, w, h, ColorAlpha(T.AccentGold, 50))
    end

    -- Staff list is rebuilt in Think
    self.StaffRefreshTime = 0
end

function PANEL:Think()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local maxHP = ply:GetMaxHealth()
    local targetHP = maxHP > 0 and (ply:Health() / maxHP) or 0
    local targetArmor = ply:Armor() / 100

    self.AnimFracs.hp = OPIUM_UI.Anim:SmoothLerp(self.AnimFracs.hp, math.Clamp(targetHP, 0, 1), 8)
    self.AnimFracs.armor = OPIUM_UI.Anim:SmoothLerp(self.AnimFracs.armor, math.Clamp(targetArmor, 0, 1), 8)

    -- Update shard hover fractions
    if self.ShardHover and self.ShardPositions then
        local mx, my = self:ScreenToLocal(gui.MouseX(), gui.MouseY())
        for i, s in ipairs(self.ShardPositions) do
            local inside = mx >= s.x and mx <= s.x + s.w and my >= s.y and my <= s.y + s.h
            local target = inside and 1 or 0
            self.ShardHover[i] = OPIUM_UI.Anim:SmoothLerp(self.ShardHover[i] or 0, target, 10)
        end
    end

    -- Refresh staff list every 2 seconds
    if CurTime() > (self.StaffRefreshTime or 0) then
        self.StaffRefreshTime = CurTime() + 2
        if IsValid(self.StaffScroll) then
            self.StaffScroll:Clear()
            local T = OPIUM_UI.Theme
            local staffFound = false
            for _, p in ipairs(player.GetAll()) do
                if p:IsSuperAdmin() or p:IsAdmin() then
                    staffFound = true
                    local row = vgui.Create("DPanel", self.StaffScroll)
                    row:Dock(TOP)
                    row:SetTall(18)
                    row:DockMargin(0, 0, 0, 2)
                    local pRef = p
                    row.Paint = function(rpnl, rw, rh)
                        local T = OPIUM_UI.Theme
                        local time = CurTime()
                        if not IsValid(pRef) then return end
                        local isSA = pRef:IsSuperAdmin()
                        local rankCol = isSA and T.AccentGold or T.Accent

                        -- Green dot
                        local dotP = math.sin(time * 3) * 0.3 + 0.7
                        draw.RoundedBox(2, 0, rh/2 - 2, 4, 4, Color(80, 220, 120, 160 * dotP))

                        -- Name
                        draw.SimpleText(pRef:Nick(), "OpiumUI_Small", 10, rh/2, T.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    end
                end
            end
            if not staffFound then
                local empty = vgui.Create("DPanel", self.StaffScroll)
                empty:Dock(TOP)
                empty:SetTall(18)
                empty.Paint = function(rpnl, rw, rh)
                    draw.SimpleText("Aucun staff", "OpiumUI_Small", 0, rh/2, OPIUM_UI.Theme.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
            end
        end
    end
end

function PANEL:PerformLayout(w, h)
    -- Center the model panel
    local modelW = math.min(w * 0.45, 360)
    local modelH = h * 0.65
    local modelX = (w - modelW) / 2
    local modelY = (h - modelH) / 2 - 15

    self.ModelPanel:SetPos(modelX, modelY)
    self.ModelPanel:SetSize(modelW, modelH)

    -- Position Cosmetics button
    local btnW, btnH = 250, 60
    self.BtnCosmetics:SetSize(btnW, btnH)
    self.BtnCosmetics:SetPos(w - btnW - 10, h / 2 - btnH / 2 - 30)

    -- Bottom bar — centered, compact (buttons only)
    local barH = 95
    local gridGap = 5
    local cols = 3
    local rows = 2
    local cellH = (barH - gridGap) / rows
    local cellW = 130
    local gridW = cellW * cols + gridGap * (cols - 1)
    local barX = (w - gridW) / 2
    local barY = h - barH - 8

    self.BottomBar:SetPos(barX, barY)
    self.BottomBar:SetSize(gridW, barH)

    -- Action buttons (3×2 grid)
    self.ActionGrid:SetPos(0, 0)
    self.ActionGrid:SetSize(gridW, barH)

    for i, btn in ipairs(self.ActionBtns or {}) do
        local col = (i - 1) % cols
        local row = math.floor((i - 1) / cols)
        btn:SetPos(col * (cellW + gridGap), row * (cellH + gridGap))
        btn:SetSize(cellW, cellH)
    end

    -- Staff panel (right side, with accent bars)
    local staffW = 180
    local staffH = barH + 30
    self.StaffPanel:SetPos(w - staffW - 25, h - staffH - 8)
    self.StaffPanel:SetSize(staffW, staffH)
    self.StaffScroll:SetPos(4, 26)
    self.StaffScroll:SetSize(staffW - 8, staffH - 30)
end

function PANEL:Paint(w, h)
    local T = self.T
    local D = OPIUM_UI.Draw
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local time = CurTime()

    -- ═══════════════════════════════════
    -- TITLE HEADER (left-aligned) + SERVER INFO (right side)
    -- ═══════════════════════════════════
    local titleText = "PROFIL DU PERSONNAGE"
    local titleFont = "OpiumUI_InfoTitle"
    local titleX = 30
    local titleY = 35
    
    -- Shadow + gold text (left aligned)
    T:DrawTextShadow(titleText, titleFont, titleX, titleY, T.AccentGold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2)
    
    -- Animated underline under the title
    surface.SetFont(titleFont)
    local twTitle = surface.GetTextSize(titleText) or 200
    local lineW = twTitle + math.sin(time * 1.5) * 20
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 60)
    surface.DrawRect(titleX, titleY + 22, lineW, 2)
    
    -- Diamond accents
    D:Diamond(titleX - 8, titleY + 23, 3, 3, ColorAlpha(T.AccentGold, 120))
    D:Diamond(titleX + lineW + 8, titleY + 23, 3, 3, ColorAlpha(T.AccentGold, 120))
    
    -- Subtle fading side lines
    for col = 0, 60 do
        local a = (1 - col / 60) * 30
        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, a)
        surface.DrawRect(titleX + lineW + 15 + col, titleY + 22, 1, 2)
    end

    -- ═══════════════════════════════════
    -- SERVER INFO (right side)
    -- ═══════════════════════════════════
    local infoX = w - 55
    local infoStartY = 12
    local lineSpacing = 18
    
    local mapName = game.GetMap and game.GetMap() or "N/A"
    local curPlayers = #player.GetAll()
    local maxPlayers = game.MaxPlayers and game.MaxPlayers() or "?"
    local rpName = ply:Nick() or "N/A"
    local jobName = (ply.getDarkRPVar and ply:getDarkRPVar("job")) or "N/A"
    local curTime = os.date("%H:%M")
    
    local serverInfo = {
        { label = "Map",      value = mapName },
        { label = "Joueurs",  value = curPlayers .. " / " .. maxPlayers },
        { label = "Pseudo",   value = rpName },
        { label = "Job",      value = jobName },
        { label = "Heure",    value = curTime },
    }
    
    for i, info in ipairs(serverInfo) do
        local iy = infoStartY + (i - 1) * lineSpacing
        
        -- Value (right aligned, bright)
        T:DrawTextShadow(info.value, "OpiumUI_Small", infoX, iy, T.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        
        -- Label (dim, left of value)
        surface.SetFont("OpiumUI_Small")
        local valW = select(1, surface.GetTextSize(info.value)) or 60
        T:DrawTextShadow(info.label .. " : ", "OpiumUI_Small", infoX - valW - 5, iy, T.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        
        -- Small accent dot
        D:Diamond(infoX - valW - 12, iy + 6, 2, 2, ColorAlpha(T.Accent, 80))
    end

    -- ═══════════════════════════════════
    -- SHARD POSITIONS (around the center model)
    -- ═══════════════════════════════════
    local centerX = w / 2
    local centerY = h / 2 - 15

    local shardW = math.min(w * 0.20, 250)
    local shardH = 100
    local margin = 15

    -- Shard positions: {x, y, skewAngle}
    local shards = {
        -- Top-left (HP) — closer to model
        { x = margin + 100, y = centerY - shardH - 100, angle = 6 },
        -- Top-right (Armor) — closer to model
        { x = w - shardW - margin - 125, y = centerY - shardH - 90, angle = -6 },
        -- Bottom-left (Money) — closer to model
        { x = margin + 50, y = centerY + 120, angle = 6 },
        -- Bottom-right (Salary) — closer to model
        { x = w - shardW - margin - 120, y = centerY + 80, angle = -6 },
    }

    -- Store positions for hover detection in Think()
    self.ShardPositions = {}
    for i, s in ipairs(shards) do
        self.ShardPositions[i] = { x = s.x, y = s.y, w = shardW, h = shardH }
    end

    -- Apply hover scale to each shard
    for i, s in ipairs(shards) do
        local hf = (self.ShardHover and self.ShardHover[i]) or 0
        if hf > 0.01 then
            local scale = 1 + hf * 0.10  -- 10% max scale
            local newW = shardW * scale
            local newH = shardH * scale
            s.x = s.x - (newW - shardW) / 2
            s.y = s.y - (newH - shardH) / 2
            s._w = newW
            s._h = newH
        else
            s._w = shardW
            s._h = shardH
        end
    end

    -- ═══════════════════════════════════
    -- CONNECTION LINES (shard → center)
    -- ═══════════════════════════════════
    for i, s in ipairs(shards) do
        local shardCX = s.x + s._w / 2
        local shardCY = s.y + s._h / 2

        DrawConnectionLine(
            shardCX, shardCY,
            centerX, centerY,
            ColorAlpha(T.Accent, 50), 1
        )
    end

    -- ═══════════════════════════════════
    -- HP SHARD (top-left)
    -- ═══════════════════════════════════
    local hp = ply:Health()
    local maxHP = ply:GetMaxHealth()
    local s = shards[1]

    DrawCrystalShard(s.x, s.y, s._w, s._h, s.angle,
        Color(20, 10, 40, 220),
        ColorAlpha(T.Success, 80),
        T.Success)

    -- HP background image (inside shard, subtle)
    if not hpBgMat:IsError() then
        local skew = math.tan(math.rad(s.angle)) * s._h
        local imgPoly = {
            { x = s.x + skew,          y = s.y,         u = 0.1, v = 0.1 },
            { x = s.x + s._w + skew,   y = s.y,         u = 0.9, v = 0.1 },
            { x = s.x + s._w,          y = s.y + s._h,  u = 0.9, v = 0.9 },
            { x = s.x,                  y = s.y + s._h,  u = 0.1, v = 0.9 },
        }
        surface.SetDrawColor(255, 255, 255, 64)
        surface.SetMaterial(hpBgMat)
        surface.DrawPoly(imgPoly)
    end

    DrawShardStat(T, s.x, s.y, s._w, s._h, s.angle,
        OPIUM_UI:Lang("info_hp"),
        hp .. " / " .. maxHP,
        self.AnimFracs.hp,
        T.Success,
        T.Success)

    -- ═══════════════════════════════════
    -- ARMOR SHARD (top-right)
    -- ═══════════════════════════════════
    local armor = ply:Armor()
    s = shards[2]
    local armorColor = Color(100, 160, 255)

    DrawCrystalShard(s.x, s.y, s._w, s._h, s.angle,
        Color(20, 10, 40, 220),
        ColorAlpha(armorColor, 40),
        armorColor)

    -- Armor background image (inside shard, subtle)
    if not armorBgMat:IsError() then
        local skew = math.tan(math.rad(s.angle)) * s._h
        local imgPoly = {
            { x = s.x + skew,          y = s.y,         u = 0.1, v = 0.1 },
            { x = s.x + s._w + skew,   y = s.y,         u = 0.9, v = 0.1 },
            { x = s.x + s._w,          y = s.y + s._h,  u = 0.9, v = 0.9 },
            { x = s.x,                  y = s.y + s._h,  u = 0.1, v = 0.9 },
        }
        surface.SetDrawColor(255, 255, 255, 64)
        surface.SetMaterial(armorBgMat)
        surface.DrawPoly(imgPoly)
    end

    DrawShardStat(T, s.x, s.y, s._w, s._h, s.angle,
        OPIUM_UI:Lang("info_armor"),
        tostring(armor),
        self.AnimFracs.armor,
        armorColor,
        armorColor)

    -- ═══════════════════════════════════
    -- MONEY SHARD (bottom-left)
    -- ═══════════════════════════════════
    local money = "N/A"
    if ply.getDarkRPVar then
        local m = ply:getDarkRPVar("money")
        if m then
            money = DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(m) or ("$" .. string.Comma(m))
        end
    end
    s = shards[3]

    DrawCrystalShard(s.x, s.y, s._w, s._h, s.angle,
        Color(20, 10, 40, 220),
        ColorAlpha(T.AccentGold, 80),
        T.AccentGold)

    -- Money background image (inside shard, subtle)
    if not moneyBgMat:IsError() then
        local skew = math.tan(math.rad(s.angle)) * s._h
        local imgPoly = {
            { x = s.x + skew,          y = s.y,         u = 0.05, v = 0.1 },
            { x = s.x + s._w + skew,   y = s.y,         u = 0.95, v = 0.1 },
            { x = s.x + s._w,          y = s.y + s._h,  u = 0.95, v = 0.9 },
            { x = s.x,                 y = s.y + s._h,  u = 0.05, v = 0.9 },
        }
        surface.SetDrawColor(255, 255, 255, 64)
        surface.SetMaterial(moneyBgMat)
        surface.DrawPoly(imgPoly)
    end

    DrawShardStat(T, s.x, s.y, s._w, s._h, s.angle,
        OPIUM_UI:Lang("info_money"),
        money,
        nil, nil,
        T.AccentGold)

    -- ═══════════════════════════════════
    -- SALARY SHARD (bottom-right)
    -- ═══════════════════════════════════
    local salary = "N/A"
    if ply.getDarkRPVar then
        local sal = ply:getDarkRPVar("salary")
        if sal then
            salary = DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(sal) or ("$" .. string.Comma(sal))
        end
    end
    s = shards[4]

    DrawCrystalShard(s.x, s.y, s._w, s._h, s.angle,
        Color(20, 10, 40, 220),
        ColorAlpha(T.Accent, 64),
        T.Accent)

    -- Salary background image (inside shard, subtle)
    if not salaryBgMat:IsError() then
        local skew = math.tan(math.rad(s.angle)) * s._h
        local imgPoly = {
            { x = s.x + skew,          y = s.y,         u = 0.15, v = 0.15 },
            { x = s.x + s._w + skew,   y = s.y,         u = 0.85, v = 0.15 },
            { x = s.x + s._w,          y = s.y + s._h,  u = 0.85, v = 0.95 },
            { x = s.x,                  y = s.y + s._h,  u = 0.15, v = 0.95 },
        }
        surface.SetDrawColor(255, 255, 255, 64)
        surface.SetMaterial(salaryBgMat)
        surface.DrawPoly(imgPoly)
    end

    DrawShardStat(T, s.x, s.y, s._w, s._h, s.angle,
        OPIUM_UI:Lang("info_salary"),
        salary,
        nil, nil,
        T.Accent)

    -- (Action buttons and staff panel are handled as VGUI elements in Init/PerformLayout)
end

vgui.Register("OpiumUI_InfoContent", PANEL, "DPanel")


-- ══════════════════════════════════════════════════════════════
-- Main Sliding Container for Info & Character
-- ══════════════════════════════════════════════════════════════
local WRAPPER = {}

function WRAPPER:Init()
    self.SlideFrac = 0 -- 0 = Info, 1 = Cosmetics
    self.TargetFrac = 0

    self.InfoView = vgui.Create("OpiumUI_InfoContent", self)
    self.CharView = vgui.Create("OpiumUI_CharacterPanel", self)
    
    -- Inject the back button into CharView
    if IsValid(self.CharView) then
        self.CharView.BtnBack = vgui.Create("DButton", self.CharView)
        self.CharView.BtnBack:SetZPos(100)
        self.CharView.BtnBack:SetText("")
        self.CharView.BtnBack.HoverFrac = 0
        self.CharView.BtnBack.Paint = function(pnl, w, h)
            local T = OPIUM_UI.Theme
            pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 15)
            local hf = pnl.HoverFrac
            
            -- Thick Arrow Triangle to the left
            local ax, ay = 20, h/2
            local size = 10
            local arrowColor = T:LerpColor(hf, T.TextDim, T.AccentGold)
            local arrowAlpha = 150 + hf * 105
            
            draw.NoTexture()
            surface.SetDrawColor(arrowColor.r, arrowColor.g, arrowColor.b, arrowAlpha)
            surface.DrawPoly({
                { x = ax + size, y = ay - size },
                { x = ax - size, y = ay },
                { x = ax + size, y = ay + size }
            })
            
            -- Text "Retour"
            local textColor = T:LerpColor(hf, T.TextDim, T.Text)
            draw.SimpleText("Retour", "OpiumUI_Header", 45, h/2, textColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        self.CharView.BtnBack.DoClick = function()
            surface.PlaySound("button_click_opium.wav")
            self.TargetFrac = 0
        end
    end
end

function WRAPPER:GoToCosmetics()
    self.TargetFrac = 1
end

function WRAPPER:Think()
    if math.abs(self.SlideFrac - self.TargetFrac) < 0.005 then
        if self.SlideFrac ~= self.TargetFrac then
            self.SlideFrac = self.TargetFrac
            self:InvalidateLayout()
        end
    else
        self.SlideFrac = self.SlideFrac + (self.TargetFrac - self.SlideFrac) * FrameTime() * 8
        self:InvalidateLayout()
    end

    -- Clip panels when off-screen to prevent text overflow
    if IsValid(self.InfoView) then
        self.InfoView:SetVisible(self.SlideFrac < 0.98)
    end
    if IsValid(self.CharView) then
        self.CharView:SetVisible(self.SlideFrac > 0.02)
    end
    
    -- Fade out/disable the buttons during transition to avoid overlaps
    if IsValid(self.InfoView) and IsValid(self.InfoView.BtnCosmetics) then
        self.InfoView.BtnCosmetics:SetVisible(self.SlideFrac < 0.5)
    end
    if IsValid(self.CharView) and IsValid(self.CharView.BtnBack) then
        self.CharView.BtnBack:SetVisible(self.SlideFrac > 0.5)
    end
end

function WRAPPER:PerformLayout(w, h)
    local offset = w * self.SlideFrac
    
    if IsValid(self.InfoView) then
        self.InfoView:SetPos(-offset, 0)
        self.InfoView:SetSize(w, h)
    end

    if IsValid(self.CharView) then
        self.CharView:SetPos(w - offset, 0)
        self.CharView:SetSize(w, h)
        
        if IsValid(self.CharView.BtnBack) then
            self.CharView.BtnBack:SetSize(200, 60)
            -- Positioned lower to avoid clashing with the "Personnalisation" title
            self.CharView.BtnBack:SetPos(10, 50)
        end
    end
end

function WRAPPER:Paint(w, h)
    -- Must be purely transparent or else Garry's Mod draws a bright white box!
end

vgui.Register("OpiumUI_InfoPanel", WRAPPER, "DPanel")




