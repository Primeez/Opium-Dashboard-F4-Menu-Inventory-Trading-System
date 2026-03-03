--[[
    Opium's UI - Trade HUD Notifications
    Displays a persistent notification on screen when a trade is offered.
]]

OPIUM_UI.TradeRequestActive = false
OPIUM_UI.TradeRequests = OPIUM_UI.TradeRequests or {}

-- Listen for trade request
net.Receive("OpiumUI_TradeRequest", function()
    local sender = net.ReadEntity()
    if not IsValid(sender) then return end
    
    -- Empêcher les doublons dans la file d'attente
    for _, s in ipairs(OPIUM_UI.TradeRequests) do
        if s == sender then return end
    end
    
    table.insert(OPIUM_UI.TradeRequests, sender)
    OPIUM_UI.TradeRequestActive = true
    OPIUM_UI.TradeNotifClosing = false
    OPIUM_UI.TradeNotifFrac = 0 -- Reset animation fraction
    surface.PlaySound("trade_not_opium.wav")
    
    -- Notify the trade tab so it can refresh immediately if open
    hook.Run("OpiumUI_TradeRequestReceived")
end)

-- Listen for cancellation
net.Receive("OpiumUI_TradeCancel", function()
    local reason = net.ReadString()
    
    -- Retirer l'expéditeur actuel de la liste ou ignorer
    if #OPIUM_UI.TradeRequests > 0 then
        table.remove(OPIUM_UI.TradeRequests, 1)
    end
    
    if #OPIUM_UI.TradeRequests == 0 then
        -- We don't instantly set Active to false, we let the animation fade out first
        OPIUM_UI.TradeNotifClosing = true
    end
    
    -- Close the fullscreen trade panel if it's open
    if IsValid(OPIUM_UI.TradeMenu) then
        OPIUM_UI.TradeMenu:Remove()
        OPIUM_UI.TradeMenu = nil
    end
    
    if reason and reason ~= "" then
        if DarkRP and DarkRP.notify then
            DarkRP.notify(1, 4, reason)
        else
            chat.AddText(Color(255, 100, 100), "[Trade] ", Color(255, 255, 255), reason)
        end
    end
    surface.PlaySound("button_click_opium.wav")
end)

OPIUM_UI.TradeNotifFrac = OPIUM_UI.TradeNotifFrac or 0

-- Draw the notification on the HUD
hook.Add("HUDPaint", "OpiumUI_TradeNotification", function()
    if not OPIUM_UI.TradeRequestActive then return end
    
    -- Check if we need to close
    if OPIUM_UI.TradeNotifClosing or #OPIUM_UI.TradeRequests == 0 then
        OPIUM_UI.TradeNotifFrac = OPIUM_UI.Anim:SmoothLerp(OPIUM_UI.TradeNotifFrac, 0, 10)
        if OPIUM_UI.TradeNotifFrac < 0.01 then
            OPIUM_UI.TradeRequestActive = false
            OPIUM_UI.TradeNotifClosing = false
            return
        end
    else
        OPIUM_UI.TradeNotifFrac = OPIUM_UI.Anim:SmoothLerp(OPIUM_UI.TradeNotifFrac, 1, 8)
    end
    
    local topSender = OPIUM_UI.TradeRequests[1]
    if not IsValid(topSender) and not OPIUM_UI.TradeNotifClosing then
        table.remove(OPIUM_UI.TradeRequests, 1)
        if #OPIUM_UI.TradeRequests == 0 then OPIUM_UI.TradeNotifClosing = true end
        return
    end
    
    -- If the F4 menu is open, they see the trade UI, no need for HUD hint
    if OPIUM_UI.MenuOpen then return end
    
    local T = OPIUM_UI.Theme
    local text1 = IsValid(topSender) and (topSender:Nick() .. " vous invite à échanger !") or "Échange annulé."
    local text2 = "Ouvrez votre menu F4 pour voir la proposition."
    
    surface.SetFont("OpiumUI_SubHeader")
    local w1 = surface.GetTextSize(text1)
    
    surface.SetFont("OpiumUI_Small")
    local w2 = surface.GetTextSize(text2)
    
    -- Calculate dimensions
    local boxW = math.max(w1, w2) + 80
    local boxH = 90
    local cx = ScrW() / 2
    local finalY = ScrH() * 0.12 -- Target position 12% down the screen
    local startY = -boxH         -- Start fully off-screen top
    
    -- Animation states (Frac 0 -> 1)
    local cy = Lerp(OPIUM_UI.TradeNotifFrac, startY, finalY)
    local alphaFade = OPIUM_UI.TradeNotifFrac * 255
    
    -- Panel bounds
    local px = cx - boxW/2
    local py = cy - boxH/2
    
    -- Base background (opaque behind blur)
    draw.RoundedBox(0, px, py, boxW, boxH, Color(0, 0, 0, alphaFade))
    draw.RoundedBox(0, px, py, boxW, boxH, ColorAlpha(T.Background, math.min(245, alphaFade)))
    
    -- Glass shine effect (top half)
    draw.RoundedBoxEx(0, px, py, boxW, boxH * 0.4, Color(T.Surface.r, T.Surface.g, T.Surface.b, alphaFade * 0.1), true, true, false, false)
    
    -- Corner accents
    local bl = 20
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, alphaFade * 0.4)
    surface.DrawRect(px, py, bl, 1) surface.DrawRect(px, py, 1, bl)
    surface.DrawRect(px + boxW - bl, py, bl, 1) surface.DrawRect(px + boxW - 1, py, 1, bl)
    surface.DrawRect(px, py + boxH - 1, bl, 1) surface.DrawRect(px, py + boxH - bl, 1, bl)
    surface.DrawRect(px + boxW - bl, py + boxH - 1, bl, 1) surface.DrawRect(px + boxW - 1, py + boxH - bl, 1, bl)
    
    -- Highlight border outline
    local pulse = math.sin(CurTime() * 3) * 0.5 + 0.5
    surface.SetDrawColor(T.Accent.r, T.Accent.g, T.Accent.b, alphaFade * (0.1 + pulse * 0.2))
    surface.DrawOutlinedRect(px, py, boxW, boxH, 1)
    
    -- Inner glow bottom
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, alphaFade * 0.1)
    surface.SetMaterial(Material("gui/gradient_up"))
    surface.DrawTexturedRect(px + 2, py + boxH - 20, boxW - 4, 18)
    
    -- Text
    T:DrawTextShadow(text1, "OpiumUI_SubHeader", cx, cy - 12, ColorAlpha(T.AccentGold, alphaFade), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2)
    T:DrawTextShadow(text2, "OpiumUI_Small", cx, cy + 18, ColorAlpha(T.Text, alphaFade), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1)
end)




