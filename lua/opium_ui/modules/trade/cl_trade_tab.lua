--[[
    Opium's UI - Trade Tab
    The "Trade" section in the F4 Menu to see server players and incoming trade requests.
    Masterclass JJK-styled with animated player cards and premium request banner.
]]

local PANEL = {}

function PANEL:Init()
    self.T = OPIUM_UI.Theme
    self.D = OPIUM_UI.Draw

    self:DockPadding(20, 20, 20, 20)
    self.Paint = function() end -- Transparent to show F4 frame
    
    -- ═══════════════════════════════════
    -- REQUEST BANNER (gold animated border)
    -- ═══════════════════════════════════
    self.RequestBanner = vgui.Create("DPanel", self)
    self.RequestBanner:Dock(TOP)
    self.RequestBanner:SetTall(90)
    self.RequestBanner:DockMargin(0, 0, 0, 20)
    self.RequestBanner.PulseTime = 0
    self.RequestBanner.Paint = function(pnl, w, h)
        pnl.PulseTime = pnl.PulseTime + FrameTime()
        
        local T = self.T
        local pulse = math.sin(pnl.PulseTime * 3) * 0.5 + 0.5
        
        -- Background gradient
        draw.RoundedBox(8, 0, 0, w, h, Color(20, 10, 40, 245))
        draw.RoundedBox(8, 0, 0, w, h, Color(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 5 + pulse * 10))
        
        -- Animated gold border
        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 60 + pulse * 140)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        
        -- Left accent bar
        draw.RoundedBox(2, 0, 8, 4, h - 16, ColorAlpha(T.AccentGold, 200 + pulse * 55))
        
        -- Glow behind accent bar
        surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 30 + pulse * 40)
        surface.DrawRect(0, 8, 8, h - 16)
        
        -- Title
        T:DrawTextShadow("⟐ NOUVELLE DEMANDE D'ÉCHANGE", "OpiumUI_Body", 25, 28, T.AccentGold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2)
        
        -- Sender name
        local senderText = "Utilisateur inconnu souhaite échanger avec vous."
        if OPIUM_UI.TradeRequests and OPIUM_UI.TradeRequests[1] and IsValid(OPIUM_UI.TradeRequests[1]) then
            senderText = OPIUM_UI.TradeRequests[1]:Nick() .. " souhaite échanger avec vous."
        end
        T:DrawTextShadow(senderText, "OpiumUI_Small", 25, 58, T.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Accept Button
    local btnAccept = vgui.Create("DButton", self.RequestBanner)
    btnAccept:Dock(RIGHT)
    btnAccept:SetWide(160)
    btnAccept:DockMargin(10, 12, 15, 12)
    btnAccept:SetText("")
    btnAccept.HoverFrac = 0
    btnAccept.Paint = function(btn, w, h)
        local T = self.T
        btn.HoverFrac = OPIUM_UI.Anim:SmoothLerp(btn.HoverFrac, btn:IsHovered() and 1 or 0, 12)
        local hf = btn.HoverFrac
        
        draw.RoundedBox(6, 0, 0, w, h, Color(15, 50, 15, 200 + hf * 55))
        
        -- ✨ Shimmer sweep on the accept button
        local D = OPIUM_UI.Draw
        D:Shimmer(0, 0, w, h, ColorAlpha(T.Success, 8 + hf * 8), 0.3, 20, 45, 0.5)
        
        surface.SetDrawColor(T.Success.r, T.Success.g, T.Success.b, 60 + hf * 195)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        
        T:DrawTextShadow("✓ Accepter", "OpiumUI_Button", w/2, h/2, ColorAlpha(T.Success, 200 + hf * 55), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    btnAccept.DoClick = function()
        local sender = OPIUM_UI.TradeRequests[1]
        
        if #OPIUM_UI.TradeRequests > 0 then
            table.remove(OPIUM_UI.TradeRequests, 1)
        end
        
        if #OPIUM_UI.TradeRequests == 0 then
            OPIUM_UI.TradeRequestActive = false
        end
        
        -- Update navbar badge
        if IsValid(OPIUM_UI.Menu) and IsValid(OPIUM_UI.Menu.Navbar) then
            OPIUM_UI.Menu.Navbar:SetTabBadge("trade", #OPIUM_UI.TradeRequests)
        end
        
        net.Start("OpiumUI_TradeAccept")
        net.SendToServer()
        
        if IsValid(OPIUM_UI.TradeMenu) then OPIUM_UI.TradeMenu:Remove() end
        OPIUM_UI.TradeMenu = vgui.Create("OpiumUI_TradePanel")
        OPIUM_UI.TradeMenu:UpdateTarget(sender)
        
        if IsValid(OPIUM_UI.Menu) then
            OPIUM_UI.Menu:AnimClose()
        end
    end
    
    -- Decline Button
    local btnDecline = vgui.Create("DButton", self.RequestBanner)
    btnDecline:Dock(RIGHT)
    btnDecline:SetWide(140)
    btnDecline:DockMargin(0, 12, 0, 12)
    btnDecline:SetText("")
    btnDecline.HoverFrac = 0
    btnDecline.Paint = function(btn, w, h)
        local T = self.T
        btn.HoverFrac = OPIUM_UI.Anim:SmoothLerp(btn.HoverFrac, btn:IsHovered() and 1 or 0, 12)
        local hf = btn.HoverFrac
        
        draw.RoundedBox(6, 0, 0, w, h, Color(45, 10, 10, 180 + hf * 75))
        
        -- ✨ Sweep line on hover
        if hf > 0.05 then
            local D = OPIUM_UI.Draw
            D:SweepLine(0, 0, w, h, ColorAlpha(T.Danger, hf * 30), 1.5, 2, 12, 0.4)
        end
        
        surface.SetDrawColor(T.Danger.r, T.Danger.g, T.Danger.b, 40 + hf * 160)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
        
        T:DrawTextShadow("✕ Refuser", "OpiumUI_Button", w/2, h/2, ColorAlpha(T.Danger, 180 + hf * 75), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    btnDecline.DoClick = function()
        if #OPIUM_UI.TradeRequests > 0 then
            table.remove(OPIUM_UI.TradeRequests, 1)
        end
        
        if #OPIUM_UI.TradeRequests == 0 then
            OPIUM_UI.TradeRequestActive = false
        end
        
        -- Update navbar badge
        if IsValid(OPIUM_UI.Menu) and IsValid(OPIUM_UI.Menu.Navbar) then
            OPIUM_UI.Menu.Navbar:SetTabBadge("trade", #OPIUM_UI.TradeRequests)
        end
        net.Start("OpiumUI_TradeDecline")
        net.SendToServer()
    end
    
    -- ═══════════════════════════════════
    -- SECTION HEADER
    -- ═══════════════════════════════════
    local headerPanel = vgui.Create("DPanel", self)
    headerPanel:Dock(TOP)
    headerPanel:SetTall(40)
    headerPanel:DockMargin(0, 0, 0, 15)
    headerPanel.Paint = function(pnl, w, h)
        local T = self.T
        T:DrawTextShadow("JOUEURS SUR LE SERVEUR", "OpiumUI_SubHeader", 0, h/2, T.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Decorative line
        surface.SetFont("OpiumUI_SubHeader")
        local tw = surface.GetTextSize("JOUEURS SUR LE SERVEUR")
        local lineW = w - tw - 20
        if lineW > 20 then
            for col = 0, lineW do
                local frac = col / lineW
                local a = (1 - frac) * 40
                surface.SetDrawColor(ColorAlpha(T.AccentGold, a))
                surface.DrawRect(tw + 15 + col, h/2, 1, 1)
            end
        end
    end
    
    -- ScrollPanel for players
    self.PlayerList = vgui.Create("OpiumUI_ScrollPanel", self)
    self.PlayerList:Dock(FILL)
    
    self:RefreshPlayers()
    
    self.Timer = CurTime()
    
    hook.Add("OpiumUI_TradeRequestReceived", self, function()
        if IsValid(self) then
            self:RefreshPlayers()
        end
    end)
end

function PANEL:OnRemove()
    hook.Remove("OpiumUI_TradeRequestReceived", self)
end

function PANEL:Think()
    if CurTime() > self.Timer + 3 then
        self:RefreshPlayers()
        self.Timer = CurTime()
    end
    
    local showBanner = OPIUM_UI.TradeRequestActive and OPIUM_UI.TradeRequests and #OPIUM_UI.TradeRequests > 0 and IsValid(OPIUM_UI.TradeRequests[1])
    if IsValid(self.RequestBanner) and self.RequestBanner:IsVisible() ~= showBanner then
        self.RequestBanner:SetVisible(showBanner)
        self:InvalidateLayout()
    end
    
    -- Cleanup invalid requests
    if showBanner and not IsValid(OPIUM_UI.TradeRequests[1]) then
        table.remove(OPIUM_UI.TradeRequests, 1)
        if #OPIUM_UI.TradeRequests == 0 then
            OPIUM_UI.TradeRequestActive = false
        end
    end
end

function PANEL:RefreshPlayers()
    self.PlayerList:Clear()
    
    local localPly = LocalPlayer()
    local found = false
    
    for _, ply in ipairs(player.GetAll()) do
        if ply ~= localPly then
            found = true
            
            local pnl = self.PlayerList:Add("DPanel")
            pnl:Dock(TOP)
            pnl:SetTall(75)
            pnl:DockMargin(0, 0, 10, 8)
            pnl.HoverFrac = 0
            
            pnl.Paint = function(s, w, h)
                local T = self.T
                s.HoverFrac = OPIUM_UI.Anim:SmoothLerp(s.HoverFrac, s:IsHovered() and 1 or 0, 12)
                local hf = s.HoverFrac
                
                -- Base glass panel
                draw.RoundedBox(6, 0, 0, w, h, Color(12, 6, 25, 230))
                draw.RoundedBox(6, 0, 0, w, h, Color(25, 15, 50, hf * 120))
                
                -- Left accent bar with glow
                local barColor = T.AccentGold
                draw.RoundedBox(2, 0, 6, 4, h - 12, ColorAlpha(barColor, 60 + hf * 195))
                
                -- Glow spread behind bar
                if hf > 0.01 then
                    surface.SetDrawColor(barColor.r, barColor.g, barColor.b, hf * 25)
                    surface.DrawRect(0, 6, 12, h - 12)
                end
                
                -- Border
                surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, 15 + hf * 80)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
                
                -- Avatar background ring
                draw.RoundedBox(4, 12, 12, 52, 52, Color(0, 0, 0, 200))
                surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 20 + hf * 60)
                surface.DrawOutlinedRect(11, 11, 54, 54, 1)
                
                -- Player Name
                T:DrawTextShadow(ply:Nick(), "OpiumUI_Body", 80, h/2 - 8, T.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                
                -- Job
                local jobName = "Citoyen"
                local jobColor = Color(200,200,200)
                if ply.getJobTable then
                    local job = ply:getJobTable()
                    if job then
                        jobName = job.name
                        jobColor = job.color or jobColor
                    end
                end
                T:DrawTextShadow(jobName, "OpiumUI_Body", 80, h/2 + 16, ColorAlpha(jobColor, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            
            -- Avatar
            local avatar = vgui.Create("AvatarImage", pnl)
            avatar:SetSize(46, 46)
            avatar:SetPos(15, 15)
            avatar:SetPlayer(ply, 64)
            
            -- Trade Button
            OPIUM_UI.TradeWaitingOutbox = OPIUM_UI.TradeWaitingOutbox or {}
            
            local btnTrade = vgui.Create("DButton", pnl)
            btnTrade:Dock(RIGHT)
            btnTrade:SetWide(190)
            btnTrade:DockMargin(15, 12, 15, 12)
            btnTrade:SetText("")
            btnTrade.HoverFrac = 0
            
            local isWaiting = false
            if OPIUM_UI.TradeWaitingOutbox[ply] and CurTime() < OPIUM_UI.TradeWaitingOutbox[ply] then
                isWaiting = true
            end
            btnTrade.IsWaiting = isWaiting
            
            btnTrade.Paint = function(btn, w, h)
                local T = self.T
                btn.HoverFrac = OPIUM_UI.Anim:SmoothLerp(btn.HoverFrac, btn:IsHovered() and 1 or 0, 12)
                local hf = btn.HoverFrac
                
                local bgColor = btn.IsWaiting and Color(30, 25, 15, 200) or Color(20, 12, 8, 200 + hf * 55)
                local borderColor = btn.IsWaiting and T.Warning or T.AccentGold
                
                draw.RoundedBox(6, 0, 0, w, h, bgColor)
                
                -- ✨ Shimmer on hover (gold diagonal bars)
                if hf > 0.01 and not btn.IsWaiting then
                    local D = OPIUM_UI.Draw
                    D:Shimmer(0, 0, w, h, ColorAlpha(borderColor, hf * 12), 0.3, 18, 40, 0.5)
                end
                
                surface.SetDrawColor(borderColor.r, borderColor.g, borderColor.b, 50 + hf * 150)
                surface.DrawOutlinedRect(0, 0, w, h, 2)
                
                local text = btn.IsWaiting and "En attente..." or "⟐ Proposer l'échange"
                local textAlpha = btn.IsWaiting and 150 or (200 + hf * 55)
                T:DrawTextShadow(text, "OpiumUI_Button", w/2, h/2, ColorAlpha(borderColor, textAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            btnTrade.DoClick = function()
                if btnTrade.IsWaiting then return end
                
                net.Start("OpiumUI_TradeRequest")
                net.WriteEntity(ply)
                net.SendToServer()
                btnTrade.IsWaiting = true
                OPIUM_UI.TradeWaitingOutbox[ply] = CurTime() + 8
                -- Managed by TradeWaitingOutbox instead of timer
            end
        end
    end
    
    if not found then
        local lblEmpty = self.PlayerList:Add("DPanel")
        lblEmpty:Dock(TOP)
        lblEmpty:SetTall(60)
        lblEmpty.Paint = function(pnl, w, h)
            local T = self.T
            draw.RoundedBox(6, 0, 0, w, h, Color(12, 6, 25, 150))
            T:DrawTextShadow("Aucun autre joueur sur le serveur.", "OpiumUI_Body", w/2, h/2, T.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end

vgui.Register("OpiumUI_TradeTab", PANEL, "DPanel")




