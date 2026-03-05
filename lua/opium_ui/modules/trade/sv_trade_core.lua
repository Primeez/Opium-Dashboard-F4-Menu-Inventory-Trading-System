if not SERVER then return end

util.AddNetworkString("OpiumUI_TradeRequest")
util.AddNetworkString("OpiumUI_TradeAccept")
util.AddNetworkString("OpiumUI_TradeDecline")
util.AddNetworkString("OpiumUI_TradeCancel")
util.AddNetworkString("OpiumUI_TradeAddItem")
util.AddNetworkString("OpiumUI_TradeRemoveItem")
util.AddNetworkString("OpiumUI_TradeAddCard")
util.AddNetworkString("OpiumUI_TradeRemoveCard")
util.AddNetworkString("OpiumUI_TradeStateSync")
util.AddNetworkString("OpiumUI_TradeComplete")
util.AddNetworkString("OpiumUI_TradePartnerHolding")
util.AddNetworkString("OpiumUI_TradeHoldCancel")
util.AddNetworkString("OpiumUI_TradeHoldStart")

OPIUM_UI.TradeSessions = OPIUM_UI.TradeSessions or {}
OPIUM_UI.TradeRequests = OPIUM_UI.TradeRequests or {}

function OPIUM_UI:GetPlayerID(ply)
    if not IsValid(ply) then return nil end
    if ply:IsBot() then return "BOT_" .. ply:EntIndex() end
    return ply:SteamID64()
end

function OPIUM_UI:GetTradeSession(ply)
    if not IsValid(ply) then return nil end
    return self.TradeSessions[self:GetPlayerID(ply)]
end

function OPIUM_UI:SyncTradeState(sessionID)
    local session = self.TradeSessions[sessionID]
    if not session then return end
    
    local ply1 = session.ply1
    local ply2 = session.ply2
    
    if not IsValid(ply1) or not IsValid(ply2) then
        self:CancelTrade(sessionID, OPIUM_UI:Lang("trade_err_quit") or "L'un des joueurs a quitté.")
        return
    end

    self:SyncInventory(ply1)
    self:SyncInventory(ply2)
    self:SyncGachaCards(ply1)
    self:SyncGachaCards(ply2)

    net.Start("OpiumUI_TradeStateSync")
    net.WriteEntity(ply2)
    net.WriteUInt(table.Count(session.items1), 8)
    for k, _ in pairs(session.items1) do net.WriteString(k) end
    net.WriteUInt(table.Count(session.items2), 8)
    for k, _ in pairs(session.items2) do net.WriteString(k) end
    
    local cards1_all = self:GetGachaCards(ply1)
    net.WriteUInt(table.Count(session.cards1), 8)
    for c, _ in pairs(session.cards1) do 
        net.WriteUInt(c, 16) 
        net.WriteString(cards1_all[c] and cards1_all[c].rarity or "common")
    end
    
    local cards2_all = self:GetGachaCards(ply2)
    net.WriteUInt(table.Count(session.cards2), 8)
    for c, _ in pairs(session.cards2) do 
        net.WriteUInt(c, 16)
        net.WriteString(cards2_all[c] and cards2_all[c].rarity or "common")
    end
    
    net.WriteBool(session.ready1)
    net.WriteBool(session.ready2)
    net.Send(ply1)

    net.Start("OpiumUI_TradeStateSync")
    net.WriteEntity(ply1)
    net.WriteUInt(table.Count(session.items2), 8)
    for k, _ in pairs(session.items2) do net.WriteString(k) end
    net.WriteUInt(table.Count(session.items1), 8)
    for k, _ in pairs(session.items1) do net.WriteString(k) end
    
    net.WriteUInt(table.Count(session.cards2), 8)
    for c, _ in pairs(session.cards2) do 
        net.WriteUInt(c, 16)
        net.WriteString(cards2_all[c] and cards2_all[c].rarity or "common")
    end
    
    net.WriteUInt(table.Count(session.cards1), 8)
    for c, _ in pairs(session.cards1) do 
        net.WriteUInt(c, 16)
        net.WriteString(cards1_all[c] and cards1_all[c].rarity or "common")
    end
    
    net.WriteBool(session.ready2)
    net.WriteBool(session.ready1)
    net.Send(ply2)
end

function OPIUM_UI:CancelTrade(sessionID, reason)
    local session = self.TradeSessions[sessionID]
    if not session then return end

    if IsValid(session.ply1) then
        net.Start("OpiumUI_TradeCancel")
        net.WriteString(reason or OPIUM_UI:Lang("trade_cancelled_msg") or "Échange annulé.")
        net.Send(session.ply1)
    end

    if IsValid(session.ply2) then
        net.Start("OpiumUI_TradeCancel")
        net.WriteString(reason or OPIUM_UI:Lang("trade_cancelled_msg") or "Échange annulé.")
        net.Send(session.ply2)
    end

    if IsValid(session.ply1) then
        self.TradeSessions[self:GetPlayerID(session.ply1)] = nil
    end
    if IsValid(session.ply2) then
        self.TradeSessions[self:GetPlayerID(session.ply2)] = nil
    end
end

function OPIUM_UI:CompleteTrade(sessionID)
    local session = self.TradeSessions[sessionID]
    if not session then return end
    
    local ply1 = session.ply1
    local ply2 = session.ply2
    
    if not IsValid(ply1) or not IsValid(ply2) then
        self:CancelTrade(sessionID, OPIUM_UI:Lang("trade_err_error") or "Erreur lors de la complétion.")
        return
    end

    local inv1 = self:GetInventory(ply1)
    local inv2 = self:GetInventory(ply2)
    
    local cards1_all = self:GetGachaCards(ply1)
    local cards2_all = self:GetGachaCards(ply2)
    
    for itemClass, _ in pairs(session.items1) do
        if not inv1[itemClass] then return self:CancelTrade(sessionID, string.format(OPIUM_UI:Lang("trade_err_no_wep") or "%s ne possède plus toutes les armes.", ply1:Nick())) end
    end
    for itemClass, _ in pairs(session.items2) do
        if not inv2[itemClass] then return self:CancelTrade(sessionID, string.format(OPIUM_UI:Lang("trade_err_no_wep") or "%s ne possède plus toutes les armes.", ply2:Nick())) end
    end
    
    for ci, _ in pairs(session.cards1) do
        if not cards1_all[ci] then return self:CancelTrade(sessionID, string.format(OPIUM_UI:Lang("trade_err_no_cards") or "%s ne possède plus toutes les cartes.", ply1:Nick())) end
    end
    for ci, _ in pairs(session.cards2) do
        if not cards2_all[ci] then return self:CancelTrade(sessionID, string.format(OPIUM_UI:Lang("trade_err_no_cards") or "%s ne possède plus toutes les cartes.", ply2:Nick())) end
    end
    
    local maxSlots = (self.Config and self.Config.Inventory and self.Config.Inventory.SlotCount) or 24
    if (self:GetInventoryCount(ply1) - table.Count(session.items1) + table.Count(session.items2)) > maxSlots then
        return self:CancelTrade(sessionID, string.format(OPIUM_UI:Lang("trade_err_space_wep") or "%s n'a pas assez de place pour les armes.", ply1:Nick()))
    end
    if (self:GetInventoryCount(ply2) - table.Count(session.items2) + table.Count(session.items1)) > maxSlots then
        return self:CancelTrade(sessionID, string.format(OPIUM_UI:Lang("trade_err_space_wep") or "%s n'a pas assez de place pour les armes.", ply2:Nick()))
    end
    
    local MAX_CARDS = OPIUM_UI.GachaMaxCards or 20
    if (#cards1_all - table.Count(session.cards1) + table.Count(session.cards2)) > MAX_CARDS then
        return self:CancelTrade(sessionID, string.format(OPIUM_UI:Lang("trade_err_space_cards") or "%s n'a pas assez de place pour les cartes.", ply1:Nick()))
    end
    if (#cards2_all - table.Count(session.cards2) + table.Count(session.cards1)) > MAX_CARDS then
        return self:CancelTrade(sessionID, string.format(OPIUM_UI:Lang("trade_err_space_cards") or "%s n'a pas assez de place pour les cartes.", ply2:Nick()))
    end

    for itemClass, _ in pairs(session.items1) do
        local data = inv1[itemClass]; inv1[itemClass] = nil; inv2[itemClass] = data
    end
    for itemClass, _ in pairs(session.items2) do
        local data = inv2[itemClass]; inv2[itemClass] = nil; inv1[itemClass] = data
    end

    local transferCardsFrom1 = {}
    local transferCardsFrom2 = {}
    
    for ci, _ in pairs(session.cards1) do table.insert(transferCardsFrom1, cards1_all[ci]) end
    for ci, _ in pairs(session.cards2) do table.insert(transferCardsFrom2, cards2_all[ci]) end
    
    local idx1 = {} for i, _ in pairs(session.cards1) do table.insert(idx1, i) end
    table.sort(idx1, function(a,b) return a>b end)
    for _, i in ipairs(idx1) do table.remove(cards1_all, i) end
    
    local idx2 = {} for i, _ in pairs(session.cards2) do table.insert(idx2, i) end
    table.sort(idx2, function(a,b) return a>b end)
    for _, i in ipairs(idx2) do table.remove(cards2_all, i) end
    
    for _, c in ipairs(transferCardsFrom1) do table.insert(cards2_all, c) end
    for _, c in ipairs(transferCardsFrom2) do table.insert(cards1_all, c) end
    
    self:SaveGachaCards(ply1, cards1_all)
    self:SaveGachaCards(ply2, cards2_all)

    self:SyncInventory(ply1)
    self:SyncInventory(ply2)
    self:SyncGachaCards(ply1)
    self:SyncGachaCards(ply2)

    net.Start("OpiumUI_TradeComplete")
    net.Send(ply1)
    net.Start("OpiumUI_TradeComplete")
    net.Send(ply2)

    self.TradeSessions[self:GetPlayerID(ply1)] = nil
    self.TradeSessions[self:GetPlayerID(ply2)] = nil
end
