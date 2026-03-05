net.Receive("OpiumUI_TradeStateSync", function()
    local target = net.ReadEntity()
    
    local c1 = net.ReadUInt(8)
    local items1 = {}
    for i=1,c1 do items1[net.ReadString()] = true end
    
    local c2 = net.ReadUInt(8)
    local items2 = {}
    for i=1,c2 do items2[net.ReadString()] = true end
    
    local cardc1 = net.ReadUInt(8)
    local cards1 = {}
    for i=1,cardc1 do 
        local id = net.ReadUInt(16)
        cards1[id] = net.ReadString() 
    end
    
    local cardc2 = net.ReadUInt(8)
    local cards2 = {}
    for i=1,cardc2 do 
        local id = net.ReadUInt(16)
        cards2[id] = net.ReadString()
    end
    
    local ready1 = net.ReadBool()
    local ready2 = net.ReadBool()
    
    if not IsValid(OPIUM_UI.TradeMenu) then
        OPIUM_UI.TradeMenu = vgui.Create("OpiumUI_TradePanel")
        if IsValid(OPIUM_UI.Menu) then OPIUM_UI.Menu:AnimClose() end
    end
    
    OPIUM_UI.TradeMenu:UpdateTarget(target)
    OPIUM_UI.TradeMenu:UpdateState(items1, items2, cards1, cards2, ready1, ready2)
end)

net.Receive("OpiumUI_TradeComplete", function()
    if IsValid(OPIUM_UI.TradeMenu) then
        OPIUM_UI.TradeMenu:Remove()
    end
    OPIUM_UI.TradeMenu = nil
    if DarkRP and DarkRP.notify then
        DarkRP.notify(1, 4, "Échange réussi !")
    else
        chat.AddText(Color(0, 255, 0), "[Trade] ", Color(255, 255, 255), "Échange réussi !")
    end
    surface.PlaySound("garrysmod/save_load1.wav")
end)

net.Receive("OpiumUI_TradePartnerHolding", function()
    local state = net.ReadBool()
    if IsValid(OPIUM_UI.TradeMenu) then
        OPIUM_UI.TradeMenu.TheirIsHolding = state
        if not state then
            OPIUM_UI.TradeMenu.TheirHoldProgress = 0
        end
    end
end)

hook.Add("OpiumUI_InventoryUpdated", "OpiumUI_TradeInvUpdate", function()
    if IsValid(OPIUM_UI.TradeMenu) then
        OPIUM_UI.TradeMenu:RefreshGrids()
    end
end)
