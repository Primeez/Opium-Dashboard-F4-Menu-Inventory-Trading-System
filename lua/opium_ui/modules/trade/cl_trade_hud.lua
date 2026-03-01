--[[
    Opium's UI - Trade HUD Notifications
    Displays a persistent notification on screen when a trade is offered.
]]

OPIUM_UI.TradeRequestActive = false
OPIUM_UI.TradeRequestSender = nil

-- Listen for trade request
net.Receive("OpiumUI_TradeRequest", function()
    local sender = net.ReadEntity()
    if not IsValid(sender) then return end
    
    OPIUM_UI.TradeRequestActive = true
    OPIUM_UI.TradeRequestSender = sender
    surface.PlaySound("UI/hint.wav")
    
    -- Notify the trade tab so it can refresh immediately if open
    hook.Run("OpiumUI_TradeRequestReceived")
end)

-- Listen for cancellation
net.Receive("OpiumUI_TradeCancel", function()
    OPIUM_UI.TradeRequestActive = false
    OPIUM_UI.TradeRequestSender = nil
    local reason = net.ReadString()
    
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
    surface.PlaySound("buttons/blip2.wav")
end)

-- Draw the notification on the HUD
hook.Add("HUDPaint", "OpiumUI_TradeNotification", function()
    if not OPIUM_UI.TradeRequestActive or not IsValid(OPIUM_UI.TradeRequestSender) then return end
    
    -- If the F4 menu is open, they see the trade UI, no need for HUD hint
    if OPIUM_UI.MenuOpen then return end
    
    local T = OPIUM_UI.Theme
    local text1 = OPIUM_UI.TradeRequestSender:Nick() .. " vous propose un échange !"
    local text2 = "Ouvrez votre menu F4 pour voir la proposition."
    
    surface.SetFont("OpiumUI_SubHeader")
    local w1 = surface.GetTextSize(text1)
    
    surface.SetFont("OpiumUI_Small")
    local w2 = surface.GetTextSize(text2)
    
    local boxW = math.max(w1, w2) + 60
    local boxH = 80
    local cx = ScrW() / 2
    local cy = ScrH() * 0.15 -- Haut centre de l'écran
    
    -- Background
    draw.RoundedBox(8, cx - boxW/2, cy - boxH/2, boxW, boxH, Color(15, 8, 30, 240))
    
    -- Highlight border
    local pulse = math.sin(CurTime() * 4) * 0.5 + 0.5
    surface.SetDrawColor(T.AccentGold.r, T.AccentGold.g, T.AccentGold.b, 50 + pulse * 150)
    surface.DrawOutlinedRect(cx - boxW/2, cy - boxH/2, boxW, boxH, 2)
    
    -- Text
    T:DrawTextShadow(text1, "OpiumUI_SubHeader", cx, cy - 10, T.AccentGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    T:DrawTextShadow(text2, "OpiumUI_Small", cx, cy + 15, T.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)
