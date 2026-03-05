hook.Add("ShowSpare2", "OpiumUI_F4Override", function()
    
    if IsValid(OPIUM_UI.TradeMenu) then
        return false 
    end

    if IsValid(OPIUM_UI.Menu) then
        OPIUM_UI.Menu:AnimClose()
        return false
    end

    OPIUM_UI.Menu = vgui.Create("OpiumUI_Frame")
    OPIUM_UI.MenuOpen = true
    
    if OPIUM_UI.TradeRequestActive and IsValid(OPIUM_UI.Menu.Navbar) then
        OPIUM_UI.Menu.Navbar:SetActiveTab("trade")
    end
    
    return false 
end)

hook.Add("PlayerBindPress", "OpiumUI_BindFallback", function(ply, bind, pressed)
    if not pressed then return end
    if bind ~= "gm_showspare2" then return end 

    if DarkRP then return end

    if IsValid(OPIUM_UI.TradeMenu) then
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

concommand.Add("opium_menu", function()
    if IsValid(OPIUM_UI.TradeMenu) then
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
