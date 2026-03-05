local PANEL = {}

local SHARD_IMAGES = {
    Material("opium_ui/jobs/sukuna_job_shard.png", "smooth mips"),
    Material("opium_ui/jobs/mahito_job_shard.png", "smooth mips"),
    Material("opium_ui/jobs/maki_job_shard.png", "smooth mips"),
    Material("opium_ui/jobs/megumi_job_shard.png", "smooth mips"),
    Material("opium_ui/jobs/yuta_job_shard.png", "smooth mips"),
    Material("opium_ui/jobs/kasumi_miwa_shard.png", "smooth mips"),
    Material("opium_ui/jobs/nobara_job_shard.png", "smooth mips"),
    Material("opium_ui/jobs/itadori_two_job_shard.png", "smooth mips"),
    Material("opium_ui/jobs/toji_job_shard.png", "smooth mips"),
    Material("opium_ui/jobs/suguru_job_shard.png", "smooth mips"),
}

function PANEL:Init()
    self.T = OPIUM_UI.Theme
    self.Job = nil
    self.TeamIndex = nil
    self.HoverFrac = 0
    self.IsHovered = false
    self.IsCurrentJob = false
    self.CardIndex = 1
    self.CenterScale = 1
    self.DistFromCenter = 0

    self:SetCursor("hand")
    
    self.StarBtn = vgui.Create("DButton", self)
    self.StarBtn:SetText("")
    self.StarBtn:SetSize(48, 48)
    self.StarBtn:NoClipping(true)
    self.StarBtn.IsFavorite = false
    self.StarBtn.HoverFrac = 0
    self.StarBtn.Paint = function(pnl, w, h)
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 10)
        
        if pnl.HoverFrac < 0.005 then pnl.HoverFrac = 0 end
        if pnl.HoverFrac > 0.995 then pnl.HoverFrac = 1 end
        
        local hf = pnl.HoverFrac
        
        local time = CurTime()
        local iconSize = 32 + (hf * 8) 
        local cx, cy = w/2, h/2
        
        if hf > 0.05 then
            local glowSize = iconSize * 1.8
            local glowAlpha = hf * 150
            surface.SetDrawColor(OPIUM_UI.Theme.AccentGold.r, OPIUM_UI.Theme.AccentGold.g, OPIUM_UI.Theme.AccentGold.b, glowAlpha)
            surface.SetMaterial(Material("sprites/light_glow02_add", "smooth"))
            surface.DrawTexturedRect(cx - glowSize/2, cy - glowSize/2, glowSize, glowSize)
        end
        
        local col = pnl.IsFavorite and OPIUM_UI.Theme.AccentGold or Color(150, 150, 150, 200)
        local iconSize = 40 + (hf * 8)
        if hf > 0.01 then
            col = Color(
                math.min(col.r + 50 * hf, 255),
                math.min(col.g + 50 * hf, 255),
                math.min(col.b + 50 * hf, 255),
                col.a + 55 * hf
            )
        end
        
        surface.SetMaterial(Material("opium_ui/fav_opium.png", "smooth mips"))
        surface.SetDrawColor(col)
        
        local drawX = math.floor(cx - iconSize/3)
        local drawY = math.floor(cy - iconSize/2)
        surface.DrawTexturedRect(drawX, drawY, iconSize, iconSize)
    end
    self.StarBtn.DoClick = function(pnl)
        surface.PlaySound("button_click_opium.wav")
        if not self.Job then return end
        
        local savedFavorites = {}
        local cookieStr = cookie.GetString("opium_ui_job_favorites", "[]")
        if cookieStr then
            savedFavorites = util.JSONToTable(cookieStr) or {}
        end
        
        if pnl.IsFavorite then
            table.RemoveByValue(savedFavorites, self.Job.command)
            pnl.IsFavorite = false
        else
            table.insert(savedFavorites, self.Job.command)
            pnl.IsFavorite = true
        end
        
        cookie.Set("opium_ui_job_favorites", util.TableToJSON(savedFavorites))
    end
end

function PANEL:SetJob(job, teamIndex)
    self.Job = job
    self.TeamIndex = teamIndex
    self.IsCurrentJob = (LocalPlayer():Team() == teamIndex)

    if IsValid(self.StarBtn) and job then
        local cookieStr = cookie.GetString("opium_ui_job_favorites", "[]")
        local savedFavorites = util.JSONToTable(cookieStr) or {}
        self.StarBtn.IsFavorite = table.HasValue(savedFavorites, job.command)
    end

    local idx = teamIndex or 1
    local imgIndex = ((idx - 1) % #SHARD_IMAGES) + 1
    self.BgMat = SHARD_IMAGES[imgIndex]

    local tooltipText = job.description or OPIUM_UI:Lang("jobs_no_description")
    self.TooltipLines = {}
    surface.SetFont("OpiumUI_Small")
    
    local lines = string.Explode("\n", tooltipText)
    local maxWidth = 240
    for _, rawLine in ipairs(lines) do
        local words = string.Explode(" ", rawLine)
        local line = ""
        for _, word in ipairs(words) do
            local testLine = line == "" and word or (line .. " " .. word)
            local w = surface.GetTextSize(testLine)
            if w > maxWidth then
                if line == "" then
                    table.insert(self.TooltipLines, word)
                else
                    table.insert(self.TooltipLines, line)
                    line = word
                end
            else
                line = testLine
            end
        end
        if line ~= "" then table.insert(self.TooltipLines, line) end
    end
    
    if #self.TooltipLines > 5 then
        self.TooltipLines[5] = self.TooltipLines[5] .. "..."
        for i=6, #self.TooltipLines do self.TooltipLines[i] = nil end
    end

    local models = job.model
    if istable(models) then
        self.Model = models[1]
    else
        self.Model = models
    end

    if self.Model then
        self.ModelPanel = vgui.Create("DModelPanel", self)
        self.ModelPanel:SetModel(self.Model)
        self.ModelPanel:SetFOV(34)
        self.ModelPanel:SetMouseInputEnabled(false)
        self.ModelPanel:SetPaintedManually(true)
        self.ModelPanel.LayoutEntity = function() end 
        
        self.LastModelDraw = 0
    end
end

function PANEL:PerformLayout(w, h)
    if IsValid(self.ModelPanel) then
        self.ModelPanel:SetPos(w * 0.15, h * 0.10)
        self.ModelPanel:SetSize(w * 0.84, h * 0.78)
        
        self.ModelPanel:SetCamPos(Vector(75, -5, 58))
        self.ModelPanel:SetLookAt(Vector(0, 0, 45))
    end
    
    if IsValid(self.StarBtn) then
        self.StarBtn:SetPos(w - 45, -12) 
    end
end

function PANEL:OnCursorEntered()
    self.IsHovered = true
    OPIUM_UI:PlayHoverSound()
end

function PANEL:OnCursorExited()
    self.IsHovered = false
end

function PANEL:OnMousePressed(keyCode)
    if keyCode ~= MOUSE_LEFT then return end
    if not self.Job or not self.TeamIndex then return end
    if self.IsCurrentJob then return end
    
    self:OpenJobConfirmation()
end

function PANEL:Think()
    local target = self.IsHovered and 1 or 0
    self.HoverFrac = OPIUM_UI.Anim:SmoothLerp(self.HoverFrac, target, 8)

    if self.TeamIndex then
        self.IsCurrentJob = (LocalPlayer():Team() == self.TeamIndex)
    end
end

function PANEL:Paint(w, h)
    
    if not self:IsVisible() then return end
    
    local T = self.T
    local job = self.Job
    if not job then return end
    local time = CurTime()
    local hf = self.HoverFrac
    local jobColor = job.color or T.Accent
    local centerScale = self.CenterScale or 1
    local dist = self.DistFromCenter or 0

    local skewAngle = 3  
    local skew = math.tan(math.rad(skewAngle)) * h
    local pad = math.abs(skew) + 8

    local sx, sy = pad, 4
    local sw, sh = w - pad * 2, h - 8
    skew = math.tan(math.rad(skewAngle)) * sh

    if not self.ShardPoly or self.OldW ~= w or self.OldH ~= h then
        self.OldW = w
        self.OldH = h
        self.ShardPoly = {
            { x = sx + skew,      y = sy },
            { x = sx + sw + skew, y = sy },
            { x = sx + sw,        y = sy + sh },
            { x = sx,             y = sy + sh },
        }
    end
    local poly = self.ShardPoly

    local auraCol = self.IsCurrentJob and T.Success or jobColor

    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)

    draw.NoTexture()
    surface.SetDrawColor(12, 6, 24, 240)
    surface.DrawPoly(poly)

    surface.SetDrawColor(T.Background.r, T.Background.g, T.Background.b, 245)
    surface.DrawPoly(poly)

    local gradMat = Material("gui/gradient")
    surface.SetMaterial(gradMat)
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 8)
    surface.DrawPoly(poly)

    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)

    local bb_x, bb_y, bb_w, bb_h = sx, sy, sw + skew, sh

    if self.BgMat and not self.BgMat:IsError() then
        surface.SetMaterial(self.BgMat)
        surface.SetDrawColor(255, 255, 255, 80 + hf * 80)
        surface.DrawTexturedRect(bb_x, bb_y, bb_w, bb_h)
    end

    local gradDown = Material("vgui/gradient_down")
    surface.SetMaterial(gradDown)
    surface.SetDrawColor(jobColor.r, jobColor.g, jobColor.b, 60)
    surface.DrawTexturedRect(bb_x, bb_y, bb_w, bb_h)

    if not self.BgPatternLines or self.BgOldW ~= w then
        self.BgOldW = w
        self.BgPatternLines = {}
        local step = 14
        for x = -bb_h, bb_w + bb_h, step do
            table.insert(self.BgPatternLines, { x1 = bb_x + x, y1 = bb_y, x2 = bb_x + x - bb_h, y2 = bb_y + bb_h })
        end
    end

    local maxC = math.max(jobColor.r, jobColor.g, jobColor.b)
    local boost = maxC < 80 and (80 - maxC) or 0
    local patR = math.Clamp(jobColor.r + boost, 0, 255)
    local patG = math.Clamp(jobColor.g + boost, 0, 255)
    local patB = math.Clamp(jobColor.b + boost, 0, 255)
    
    local alphaBase = 6 + (255 - maxC) / 255 * 10
    surface.SetDrawColor(patR, patG, patB, alphaBase + hf * 12)
    
    for i = 1, #self.BgPatternLines do
        local ln = self.BgPatternLines[i]
        surface.DrawLine(ln.x1, ln.y1, ln.x2, ln.y2)
    end

    if IsValid(self.ModelPanel) then
        
        local isImportant = hf > 0.1 or centerScale > 0.9
        
        if isImportant then
            self.ModelPanel:PaintManual()
            self.LastModelDraw = time
        else
            
            if time - (self.LastModelDraw or 0) > 0.15 then
                self.ModelPanel:PaintManual()
                self.LastModelDraw = time
            else
                
                self.ModelPanel:PaintManual() 
            end
        end
    end

    local gradUp = Material("vgui/gradient_up")
    
    local baseR, baseG, baseB = jobColor.r * 0.15, jobColor.g * 0.15, jobColor.b * 0.15
    surface.SetMaterial(gradUp)
    surface.SetDrawColor(baseR, baseG, baseB, 240 + hf * 15)
    surface.DrawTexturedRect(bb_x, sy + sh * 0.35, bb_w, sh * 0.65)
    
    surface.SetDrawColor(T.Background.r, T.Background.g, T.Background.b, 255)
    surface.DrawTexturedRect(bb_x, sy + sh * 0.65, bb_w, sh * 0.35)

    render.SetStencilEnable(false)

    local borderAlpha = 60 + hf * 80
    surface.SetDrawColor(auraCol.r, auraCol.g, auraCol.b, borderAlpha)
    for i = 1, #poly do
        local p1 = poly[i]
        local p2 = poly[i % #poly + 1]
        surface.DrawLine(p1.x, p1.y, p2.x, p2.y)
    end

    local bracketLen = 20 + hf * 10
    local bracketThick = 2
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 80 + hf * 100)
    
    local tl = poly[1]
    local tr = poly[2]
    local bl = poly[4]
    
    local tl_to_tr_x = (tr.x - tl.x) / sw
    local tl_to_tr_y = (tr.y - tl.y) / sw
    local tl_to_bl_x = (bl.x - tl.x) / sh
    local tl_to_bl_y = (bl.y - tl.y) / sh

    for i = 0, bracketThick - 1 do
        
        surface.DrawLine(tl.x + tl_to_bl_x * i, tl.y + tl_to_bl_y * i, tl.x + tl_to_bl_x * i + tl_to_tr_x * bracketLen, tl.y + tl_to_bl_y * i + tl_to_tr_y * bracketLen)
        
        surface.DrawLine(tl.x + tl_to_tr_x * i, tl.y + tl_to_tr_y * i, tl.x + tl_to_tr_x * i + tl_to_bl_x * bracketLen, tl.y + tl_to_tr_y * i + tl_to_bl_y * bracketLen)
    end

    local br = poly[3]
    local br_to_bl_x = (bl.x - br.x) / sw
    local br_to_bl_y = (bl.y - br.y) / sw
    local br_to_tr_x = (tr.x - br.x) / sh
    local br_to_tr_y = (tr.y - br.y) / sh

    for i = 0, bracketThick - 1 do
        
        surface.DrawLine(br.x + br_to_tr_x * i, br.y + br_to_tr_y * i, br.x + br_to_tr_x * i + br_to_bl_x * bracketLen, br.y + br_to_tr_y * i + br_to_bl_y * bracketLen)
        
        surface.DrawLine(br.x + br_to_bl_x * i, br.y + br_to_bl_y * i, br.x + br_to_bl_x * i + br_to_tr_x * bracketLen, br.y + br_to_bl_y * i + br_to_tr_y * bracketLen)
    end

    surface.SetDrawColor(auraCol.r, auraCol.g, auraCol.b, 50 + hf * 100)
    surface.DrawLine(tl.x + 4, tl.y + 1, tr.x - 4, tr.y + 1)

    if hf > 0.02 then
        draw.NoTexture()
        for i = 1, 5 do
            local fx = (math.sin(time * 0.4 + i * 1.2) * 0.5 + 0.5)
            local fy = (math.cos(time * 0.3 + i * 1.6) * 0.5 + 0.5) * 0.5
            local px = sx + fx * sw + skew * (1 - fy)
            local py = sy + fy * sh
            local pa = hf * (45 + math.sin(time * 3 + i) * 25)
            local ps = 1.5 + math.sin(time * 2 + i) * 0.5
            draw.RoundedBox(ps, px - ps, py - ps, ps * 2, ps * 2,
                ColorAlpha(T.AccentGold, pa))
        end
    end

    local cx = sx + sw / 2 + skew * 0.3
    local infoY = sy + sh * 0.64
    local maxTextW = sw * 0.85

    local jobName = job.name or "Unknown"
    local nameFont = "OpiumUI_SubHeader"
    
    if not self.CachedJobName or self.OldMaxTextW ~= maxTextW then
        self.OldMaxTextW = maxTextW
        surface.SetFont(nameFont)
        local rawName = job.name or "Unknown"
        local nameW = surface.GetTextSize(rawName)
        
        if nameW > maxTextW then
            local truncated = rawName
            while nameW > maxTextW and #truncated > 3 do
                truncated = string.sub(truncated, 1, #truncated - 1)
                nameW = surface.GetTextSize(truncated .. "..")
            end
            self.CachedJobName = truncated .. ".."
        else
            self.CachedJobName = rawName
        end
    end
    
    local dJobName = self.CachedJobName

    local nameCol = Color(255, 255, 255, 210 + hf * 45)
    local shadow = Color(0, 0, 0, 220)
    for _, o in ipairs({{-1,0},{1,0},{0,-1},{0,1},{-1,-1},{1,1}}) do
        draw.SimpleText(dJobName, nameFont,
            cx + o[1], infoY + o[2], shadow,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    draw.SimpleText(dJobName, nameFont,
        cx, infoY, nameCol,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    if OPIUM_UI.Config.Jobs.ShowSalary then
        local s = DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(job.salary) or tostring(job.salary or 0)
        draw.SimpleText(s, "OpiumUI_Body", cx, infoY + 25,
            ColorAlpha(T.AccentGold, 160 + hf * 95), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    if OPIUM_UI.Config.Jobs.ShowMaxPlayers and job.max and job.max > 0 then
        local count = team.NumPlayers(self.TeamIndex) or 0
        local countY = OPIUM_UI.Config.Jobs.ShowSalary and (infoY + 45) or (infoY + 25)
        draw.SimpleText(count .. "/" .. job.max, "OpiumUI_Body", cx, countY,
            ColorAlpha(T.TextDim, 120), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    if self.IsCurrentJob then
        local tagText = OPIUM_UI:Lang("jobs_current")
        
        if not self.TagTw then
            surface.SetFont("OpiumUI_Body")
            self.TagTw = surface.GetTextSize(tagText)
        end
        local tw = self.TagTw
        local tagSkew = 2
        local tagX = cx - tw / 2 - 8
        local tagY = sy + 10

        draw.NoTexture()
        surface.SetDrawColor(T.Success.r, T.Success.g, T.Success.b, 180)
        
        if not self.TagPoly or self.OldCx ~= cx then
            self.OldCx = cx
            self.TagPoly = {
                { x = tagX + tagSkew, y = tagY },
                { x = tagX + tw + 16 + tagSkew, y = tagY },
                { x = tagX + tw + 16, y = tagY + 20 },
                { x = tagX, y = tagY + 20 },
            }
        end
        surface.DrawPoly(self.TagPoly)
        
        draw.SimpleText(tagText, "OpiumUI_Body", cx, tagY + 10,
            Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

function PANEL:PaintOver(w, h)

    local hf = self.HoverFrac
    if hf > 0.01 and self.TooltipLines then
        DisableClipping(true)
        local T = self.T
        local alpha = hf * 255
        surface.SetFont("OpiumUI_Small")
        local _, th = surface.GetTextSize("A")
        if th == 0 then th = 22 end

        local cx = w / 2 + 20
        local padding = 12
        local boxW = 260
        local boxH = (#self.TooltipLines * th) + (padding * 2)
        local boxY = -boxH - 15

        if not self.TTCurW or self.TTCurW ~= w or not self.TooltipData then
            self.TTCurW = w
            
            local screenX, screenY = self:LocalToScreen(cx, boxY)
            local frameX, frameY = 0, 0
            local frameW, frameH = ScrW(), ScrH()
            
            if IsValid(OPIUM_UI.Menu) then
                frameX, frameY = OPIUM_UI.Menu:LocalToScreen(0, 0)
                frameW, frameH = OPIUM_UI.Menu:GetSize()
                
                if screenY < frameY then
                    boxY = h + 15 
                end
            end

            local arrowSize = 8
            local arrowPoly = {}
            if boxY > 0 then
                arrowPoly = {
                    { x = cx - arrowSize, y = boxY },
                    { x = cx + arrowSize, y = boxY },
                    { x = cx, y = boxY - arrowSize }
                }
            else
                arrowPoly = {
                    { x = cx - arrowSize, y = boxY + boxH },
                    { x = cx + arrowSize, y = boxY + boxH },
                    { x = cx, y = boxY + boxH + arrowSize }
                }
            end

            local skew = 3
            local sx = cx - boxW / 2 - skew / 2
            
            local screenSx = self:LocalToScreen(sx, 0)
            if IsValid(OPIUM_UI.Menu) then
                if screenSx < frameX + 10 then
                    sx = sx + (frameX + 10 - screenSx)
                    cx = sx + boxW / 2 + skew / 2
                elseif screenSx + boxW > frameX + frameW - 10 then
                    sx = sx - ((screenSx + boxW) - (frameX + frameW - 10))
                    cx = sx + boxW / 2 + skew / 2
                end
            end

            local boxPoly = {
                { x = sx + skew, y = boxY },
                { x = sx + boxW + skew, y = boxY },
                { x = sx + boxW, y = boxY + boxH },
                { x = sx, y = boxY + boxH }
            }

            self.TooltipData = {
                boxPoly = boxPoly,
                arrowPoly = arrowPoly,
                boxY = boxY,
                cx = cx
            }
        end

        local tData = self.TooltipData

        local clipX, clipY, clipW, clipH
        if IsValid(OPIUM_UI.Menu) and IsValid(OPIUM_UI.Menu.ContentArea) then
            clipX, clipY = OPIUM_UI.Menu.ContentArea:LocalToScreen(0, 0)
            clipW, clipH = OPIUM_UI.Menu.ContentArea:GetSize()
            render.SetScissorRect(clipX, clipY, clipX + clipW, clipY + clipH, true)
        end

        draw.NoTexture()
        surface.SetDrawColor(12, 6, 24, alpha * 0.95)
        surface.DrawPoly(tData.boxPoly)

        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, alpha * 0.6)
        for i = 1, #tData.boxPoly do
            local p1 = tData.boxPoly[i]
            local p2 = tData.boxPoly[i % #tData.boxPoly + 1]
            surface.DrawLine(p1.x, p1.y, p2.x, p2.y)
        end

        draw.NoTexture()
        surface.SetDrawColor(12, 6, 24, alpha * 0.95)
        surface.DrawPoly(tData.arrowPoly)

        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, alpha * 0.6)
        surface.DrawLine(tData.arrowPoly[1].x, tData.arrowPoly[1].y, tData.arrowPoly[3].x, tData.arrowPoly[3].y)
        surface.DrawLine(tData.arrowPoly[2].x, tData.arrowPoly[2].y, tData.arrowPoly[3].x, tData.arrowPoly[3].y)

        for i, line in ipairs(self.TooltipLines) do
            local lineY = tData.boxY + padding + (i - 1) * th
            draw.SimpleText(line, "OpiumUI_Small", tData.cx, lineY, ColorAlpha(T.Text, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
        
        if IsValid(OPIUM_UI.Menu) and IsValid(OPIUM_UI.Menu.ContentArea) then
            render.SetScissorRect(0, 0, 0, 0, false)
        end
        DisableClipping(false)
    end
end

function PANEL:OpenJobConfirmation()
    local job = self.Job
    local teamIdx = self.TeamIndex
    surface.PlaySound("button_click_opium.wav")

    if IsValid(OPIUM_UI._JobConfirm) then OPIUM_UI._JobConfirm:Remove() end

    local T = OPIUM_UI.Theme
    local sw, sh = ScrW(), ScrH()
    local popW, popH = math.min(sw * 0.55, 680), math.min(sh * 0.65, 480)

    local bg = vgui.Create("DFrame")
    bg:SetSize(sw, sh)
    bg:SetPos(0, 0)
    bg:SetTitle("")
    bg:ShowCloseButton(false)
    bg:SetDraggable(false)
    bg:MakePopup()
    bg.Paint = function(pnl, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 180))
    end

    local cx, cy = sw / 2 - popW / 2, sh / 2 - popH / 2
    local card = vgui.Create("DPanel", bg)
    card:SetSize(popW, popH)
    card:SetPos(cx, cy)
    card.TargetY = cy
    card.CurrentY = cy
    card.Think = function(pnl)
        if math.abs(pnl.CurrentY - pnl.TargetY) < 0.5 then
            if pnl.CurrentY ~= pnl.TargetY then 
                pnl.CurrentY = pnl.TargetY
                pnl:SetPos(cx, pnl.CurrentY) 
            end
            return
        end
        pnl.CurrentY = pnl.CurrentY + (pnl.TargetY - pnl.CurrentY) * FrameTime() * 8
        pnl:SetPos(cx, pnl.CurrentY)
    end
    card.Paint = function(pnl, w, h)
        local T = OPIUM_UI.Theme
        local time = CurTime()

        draw.RoundedBox(8, 0, 0, w, h, Color(0, 0, 0, 255))
        draw.RoundedBox(8, 0, 0, w, h, Color(T.Background.r, T.Background.g, T.Background.b, 245))

        local gradMat = Material("gui/gradient")
        surface.SetMaterial(gradMat)
        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 8)
        surface.DrawTexturedRect(0, 0, w, h)

        if not pnl.BgPatternLines or pnl.BgOldW ~= w then
            pnl.BgOldW = w
            pnl.BgPatternLines = {}
            local step = 14
            for x = -h, w + h, step do
                table.insert(pnl.BgPatternLines, { x1 = x, y1 = 0, x2 = x - h, y2 = h })
            end
        end

        local jobColor = job.color or T.Accent
        local maxC = math.max(jobColor.r, jobColor.g, jobColor.b)
        local boost = maxC < 80 and (80 - maxC) or 0
        local patR = math.Clamp(jobColor.r + boost, 0, 255)
        local patG = math.Clamp(jobColor.g + boost, 0, 255)
        local patB = math.Clamp(jobColor.b + boost, 0, 255)
        
        local alphaBase = 6 + (255 - maxC) / 255 * 15
        surface.SetDrawColor(patR, patG, patB, alphaBase)
        
        for i = 1, #pnl.BgPatternLines do
            local ln = pnl.BgPatternLines[i]
            surface.DrawLine(ln.x1, ln.y1, ln.x2, ln.y2)
        end

        draw.NoTexture() 
        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 8)
        for i = 1, 12 do
            local px = (math.sin(time * 0.3 + i * 1.7) * 0.5 + 0.5) * w
            local py = (math.cos(time * 0.2 + i * 2.3) * 0.5 + 0.5) * h
            surface.DrawRect(px, py, 2, 2)
        end

        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 25)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end

    local modelW = popW * 0.4
    local modelPanel = vgui.Create("DModelPanel", card)
    modelPanel:SetPos(10, 30)
    modelPanel:SetSize(modelW - 20, popH - 80)

    local models = job.model
    local mdl = istable(models) and models[1] or models
    if mdl then
        modelPanel:SetModel(mdl)
        modelPanel:SetFOV(36)
        modelPanel:SetCamPos(Vector(80, 0, 45))
        modelPanel:SetLookAt(Vector(0, 0, 35))
        modelPanel.LayoutEntity = function(_, ent)
            if IsValid(ent) then
                ent:SetAngles(Angle(0, ent:GetAngles().y + 0.5, 0))
            end
        end
    end
    
    if istable(models) and #models > 1 then
        local selectorBtn = vgui.Create("DButton", card)
        selectorBtn:SetSize(32, 32)
        selectorBtn:SetPos(modelW - 45, 30)
        selectorBtn:SetText("")
        selectorBtn.HoverFrac = 0
        selectorBtn.Paint = function(pnl, w, h)
            pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 10)
            local hf = pnl.HoverFrac
            draw.RoundedBox(4, 0, 0, w, h, Color(0, 0, 0, 100 + hf * 50))
            if pnl:IsHovered() then
                surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 255)
            else
                surface.SetDrawColor(200, 200, 200, 200)
            end
            surface.SetMaterial(Material("icon16/user_suit.png"))
            surface.DrawTexturedRect(8, 8, 16, 16)
        end
        selectorBtn.DoClick = function()
            surface.PlaySound("button_click_opium.wav")
            local sH = 100
            
            if IsValid(bg.ModelSelectorPanel) then
                bg.ModelSelectorPanel.IsClosing = true
                
                bg.ModelSelectorPanel.TargetY = cy + popH - sH - 20
                card.TargetY = cy
                return
            end

            card.TargetY = cy - (sH / 2) - 10
            
            local spanel = vgui.Create("DPanel", bg)
            spanel:SetSize(popW, sH)
            
            spanel.CurrentY = cy + popH - sH - 20
            spanel:SetPos(cx, spanel.CurrentY)
            spanel:MoveToBack()
            spanel.TargetY = card.TargetY + popH + 10
            
            spanel.Think = function(pnl)
                if math.abs(pnl.CurrentY - pnl.TargetY) < 0.5 then
                    if pnl.CurrentY ~= pnl.TargetY then 
                        pnl.CurrentY = pnl.TargetY
                        pnl:SetPos(cx, pnl.CurrentY) 
                    end
                    if pnl.IsClosing then pnl:Remove() end
                    return
                end
                
                pnl.CurrentY = pnl.CurrentY + (pnl.TargetY - pnl.CurrentY) * FrameTime() * 8
                pnl:SetPos(cx, pnl.CurrentY)
            end
            spanel.Paint = function(pnl, w, h)
                draw.RoundedBox(8, 0, 0, w, h, Color(T.Background.r, T.Background.g, T.Background.b, 245))
                surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 40)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end
            
            local scroll = vgui.Create("DScrollPanel", spanel)
            scroll:Dock(FILL)
            scroll:DockMargin(10, 10, 10, 10)
            local sbar = scroll:GetVBar()
            sbar:SetWide(0)
            
            local layout = vgui.Create("DIconLayout", scroll)
            layout:Dock(FILL)
            layout:SetSpaceX(8)
            layout:SetSpaceY(8)
            
            for _, m in ipairs(models) do
                local icon = layout:Add("SpawnIcon")
                icon:SetSize(64, 64)
                icon:SetModel(m)
                icon.DoClick = function()
                    surface.PlaySound("button_click_opium.wav")
                    modelPanel:SetModel(m)
                    card.SelectedModel = m
                end
            end
            
            bg.ModelSelectorPanel = spanel
        end
    end

    local infoX = modelW + 10
    local infoW = popW - modelW - 25
    local infoH = popH - 70 

    local infoScroll = vgui.Create("DScrollPanel", card)
    infoScroll:SetPos(infoX, 15)
    infoScroll:SetSize(infoW, infoH)
    infoScroll.Paint = function() end

    local isbar = infoScroll:GetVBar()
    isbar:SetWide(3)
    isbar.Paint = function() end
    isbar.btnUp.Paint = function() end
    isbar.btnDown.Paint = function() end
    isbar.btnGrip.Paint = function(s, w, h)
        local T = OPIUM_UI.Theme
        draw.RoundedBox(2, 0, 0, w, h, ColorAlpha(T.AccentGold, 50))
    end

    local jobName = vgui.Create("DLabel", infoScroll)
    jobName:Dock(TOP)
    jobName:DockMargin(0, 0, 0, 6)
    jobName:SetFont("OpiumUI_SubHeader")
    jobName:SetTextColor(T.AccentGold)
    jobName:SetText(job.name or "Unknown")
    jobName:SizeToContents()

    local descPanel = vgui.Create("DLabel", infoScroll)
    descPanel:Dock(TOP)
    descPanel:DockMargin(0, 0, 8, 0)
    descPanel:SetFont("OpiumUI_Small")
    descPanel:SetTextColor(T.TextDim)
    descPanel:SetWrap(true)
    descPanel:SetAutoStretchVertical(true)
    descPanel:SetText(job.description or OPIUM_UI:Lang("jobs_no_description"))

    local sep1 = vgui.Create("DPanel", infoScroll)
    sep1:Dock(TOP)
    sep1:DockMargin(0, 10, 0, 10)
    sep1:SetTall(1)
    sep1.Paint = function(pnl, w, h)
        local T = OPIUM_UI.Theme
        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 30)
        surface.DrawRect(0, 0, w, h)
    end

    local salaryText = OPIUM_UI:Lang("jobs_salary_format")
    local salaryVal
    if DarkRP and DarkRP.formatMoney then
        salaryVal = DarkRP.formatMoney(job.salary or 0)
    else
        salaryVal = "$" .. tostring(job.salary or 0)
    end
    salaryText = string.format(salaryText, salaryVal)
    local salaryLbl = vgui.Create("DLabel", infoScroll)
    salaryLbl:Dock(TOP)
    salaryLbl:DockMargin(0, 0, 0, 4)
    salaryLbl:SetFont("OpiumUI_Body")
    salaryLbl:SetTextColor(T.Text)
    salaryLbl:SetText(salaryText)
    salaryLbl:SizeToContents()

    local maxLbl = vgui.Create("DLabel", infoScroll)
    maxLbl:Dock(TOP)
    maxLbl:DockMargin(0, 0, 0, 8)
    maxLbl:SetFont("OpiumUI_Small")
    maxLbl:SetTextColor(T.TextDim)
    local count = team.NumPlayers(teamIdx) or 0
    maxLbl:SetText(string.format(OPIUM_UI:Lang("jobs_players_count"), count, (job.max or "?")))
    maxLbl:SizeToContents()

    local sep2 = vgui.Create("DPanel", infoScroll)
    sep2:Dock(TOP)
    sep2:DockMargin(0, 2, 0, 8)
    sep2:SetTall(1)
    sep2.Paint = function(pnl, w, h)
        local T = OPIUM_UI.Theme
        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 20)
        surface.DrawRect(0, 0, w, h)
    end

    local weaponsTitle = vgui.Create("DLabel", infoScroll)
    weaponsTitle:Dock(TOP)
    weaponsTitle:DockMargin(0, 0, 0, 6)
    weaponsTitle:SetFont("OpiumUI_Body")
    weaponsTitle:SetTextColor(T.AccentGold)
    weaponsTitle:SetText(OPIUM_UI:Lang("jobs_equipment"))
    weaponsTitle:SizeToContents()

    local weapons = job.weapons or {}
    if #weapons > 0 then
        for _, wep in ipairs(weapons) do
            local row = vgui.Create("DPanel", infoScroll)
            row:Dock(TOP)
            row:SetTall(18)
            row:DockMargin(0, 0, 0, 1)
            local wepName = wep
            local swepTable = list.Get("Weapon") and list.Get("Weapon")[wep]
            if swepTable and swepTable.PrintName then
                wepName = swepTable.PrintName
            end
            row.Paint = function(rpnl, rw, rh)
                local T = OPIUM_UI.Theme
                draw.RoundedBox(1, 2, rh/2 - 1, 3, 3, ColorAlpha(T.AccentGold, 100))
                draw.SimpleText(wepName, "OpiumUI_Small", 10, rh/2, T.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    else
        local noWep = vgui.Create("DPanel", infoScroll)
        noWep:Dock(TOP)
        noWep:SetTall(18)
        noWep.Paint = function(rpnl, rw, rh)
            draw.SimpleText(OPIUM_UI:Lang("jobs_no_weapons"), "OpiumUI_Small", 0, rh/2, OPIUM_UI.Theme.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local btnH = 36
    local btnW = 160
    local btnY = popH - btnH - 15

    local confirmBtn = vgui.Create("DButton", card)
    confirmBtn:SetText("")
    confirmBtn:SetPos(popW / 2 - btnW - 10, btnY)
    confirmBtn:SetSize(btnW, btnH)
    confirmBtn.HoverFrac = 0
    confirmBtn.Paint = function(pnl, w, h)
        local T = OPIUM_UI.Theme
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 10)
        local hf = pnl.HoverFrac
        draw.RoundedBox(6, 0, 0, w, h, Color(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 25 + hf * 55))
        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 60 + hf * 140)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        
        local lineW = w * (0.4 + hf * 0.5)
        draw.RoundedBox(1, (w - lineW)/2, h - 2, lineW, 2, ColorAlpha(T.AccentGold, 100 + hf * 155))
        draw.SimpleText(OPIUM_UI:Lang("confirm"), "OpiumUI_Body", w/2, h/2, ColorAlpha(T.AccentGold, 200 + hf * 55), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    confirmBtn.DoClick = function()
        surface.PlaySound("button_click_opium.wav")
        
        if card.SelectedModel and DarkRP and DarkRP.setPreferredJobModel then
            DarkRP.setPreferredJobModel(teamIdx, card.SelectedModel)
        end
        
        RunConsoleCommand("darkrp", job.command)
        
        bg:Remove()
        
        timer.Simple(0.1, function()
            if IsValid(OPIUM_UI.Menu) then
                OPIUM_UI.Menu:Remove()
                OPIUM_UI.Menu = nil
            end
        end)
    end

    local cancelBtn = vgui.Create("DButton", card)
    cancelBtn:SetText("")
    cancelBtn:SetPos(popW / 2 + 10, btnY)
    cancelBtn:SetSize(btnW, btnH)
    cancelBtn.HoverFrac = 0
    cancelBtn.Paint = function(pnl, w, h)
        local T = OPIUM_UI.Theme
        pnl.HoverFrac = OPIUM_UI.Anim:SmoothLerp(pnl.HoverFrac, pnl:IsHovered() and 1 or 0, 10)
        local hf = pnl.HoverFrac
        draw.RoundedBox(6, 0, 0, w, h, Color(T.Surface.r, T.Surface.g, T.Surface.b, 30 + hf * 40))
        surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 25 + hf * 60)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        draw.SimpleText(OPIUM_UI:Lang("cancel"), "OpiumUI_Body", w/2, h/2, ColorAlpha(T.TextDim, 150 + hf * 105), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    cancelBtn.DoClick = function()
        surface.PlaySound("button_click_opium.wav")
        bg:Remove()
    end

    OPIUM_UI._JobConfirm = bg
end

vgui.Register("OpiumUI_JobCard", PANEL, "DPanel")
