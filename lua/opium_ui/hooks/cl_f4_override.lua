--[[
    Opium's UI - F4 Override Hook
    Replaces the default DarkRP F4 menu with Opium's UI
]]

-- Override DarkRP F4 menu (ShowSpare2 = F4 in GMod/DarkRP)
-- Return false to block the default DarkRP F4 menu from opening
hook.Add("ShowSpare2", "OpiumUI_F4Override", function()
    -- Handle Trade Menu closing via F4
    if IsValid(OPIUM_UI.TradeMenu) then
        OPIUM_UI.TradeMenu:Remove()
        net.Start("OpiumUI_TradeCancel")
        net.SendToServer()
        return false
    end

    if IsValid(OPIUM_UI.Menu) then
        OPIUM_UI.Menu:AnimClose()
        return false
    end

    OPIUM_UI.Menu = vgui.Create("OpiumUI_Frame")
    OPIUM_UI.MenuOpen = true
    
    -- Auto-open trade tab if there is a pending request
    if OPIUM_UI.TradeRequestActive and IsValid(OPIUM_UI.Menu.Navbar) then
        OPIUM_UI.Menu.Navbar:SetActiveTab("trade")
    end
    
    return false
end)

-- Fallback: if DarkRP is not loaded, use PlayerBindPress
hook.Add("PlayerBindPress", "OpiumUI_BindFallback", function(ply, bind, pressed)
    if not pressed then return end
    if bind ~= "gm_showspare2" then return end -- gm_showspare2 = F4 in GMod

    -- Only use fallback if DarkRP hook is not available
    if DarkRP then return end

    if IsValid(OPIUM_UI.TradeMenu) then
        OPIUM_UI.TradeMenu:Remove()
        net.Start("OpiumUI_TradeCancel")
        net.SendToServer()
        return true
    end

    if IsValid(OPIUM_UI.Menu) then
        OPIUM_UI.Menu:AnimClose()
        return true
    end

    OPIUM_UI.Menu = vgui.Create("OpiumUI_Frame")
    OPIUM_UI.MenuOpen = true
    
    if OPIUM_UI.TradeRequestActive and IsValid(OPIUM_UI.Menu.Navbar) then
        OPIUM_UI.Menu.Navbar:SetActiveTab("trade")
    end

    return true
end)

-- Console command for testing
concommand.Add("opium_menu", function()
    if IsValid(OPIUM_UI.TradeMenu) then
        OPIUM_UI.TradeMenu:Remove()
        net.Start("OpiumUI_TradeCancel")
        net.SendToServer()
        return
    end

    if IsValid(OPIUM_UI.Menu) then
        OPIUM_UI.Menu:AnimClose()
        return
    end

    OPIUM_UI.Menu = vgui.Create("OpiumUI_Frame")
    OPIUM_UI.MenuOpen = true
    
    if OPIUM_UI.TradeRequestActive and IsValid(OPIUM_UI.Menu.Navbar) then
        OPIUM_UI.Menu.Navbar:SetActiveTab("trade")
    end
end)
