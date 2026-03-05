if not SERVER then return end

OPIUM_UI.TradeRateLimits = OPIUM_UI.TradeRateLimits or {}

local function CheckRateLimit(ply, action, cooldown)
    if not IsValid(ply) then return false end
    local key = OPIUM_UI:GetPlayerID(ply) .. "_" .. action
    local now = CurTime()
    if OPIUM_UI.TradeRateLimits[key] and now - OPIUM_UI.TradeRateLimits[key] < cooldown then
        return false
    end
    OPIUM_UI.TradeRateLimits[key] = now
    return true
end

local function SafeReadString(maxLen)
    local str = net.ReadString()
    if not str or #str == 0 or #str > (maxLen or 128) then return nil end
    return str
end

net.Receive("OpiumUI_TradeRequest", function(len, ply)
    if not IsValid(ply) or not CheckRateLimit(ply, "trade_request", 2) then return end
    
    local target = net.ReadEntity()
    if not IsValid(target) or not target:IsPlayer() or target == ply then return end
    
    if OPIUM_UI:GetTradeSession(ply) or OPIUM_UI:GetTradeSession(target) then
        ply:ChatPrint("L'un de vous est déjà en train d'échanger.")
        return
    end

    OPIUM_UI.TradeRequests[OPIUM_UI:GetPlayerID(target)] = ply

    net.Start("OpiumUI_TradeRequest")
    net.WriteEntity(ply)
    net.Send(target)
    
    ply:ChatPrint("Demande d'échange envoyée à " .. target:Nick())
    
    if target:IsBot() or OPIUM_UI.TradeAutoAccept then
        timer.Simple(0.5, function()
            if not IsValid(ply) or not IsValid(target) then return end
            local req = OPIUM_UI.TradeRequests[OPIUM_UI:GetPlayerID(target)]
            if not IsValid(req) then return end
            
            OPIUM_UI.TradeRequests[OPIUM_UI:GetPlayerID(target)] = nil
            if OPIUM_UI:GetTradeSession(ply) or OPIUM_UI:GetTradeSession(target) then return end
            
            local sessionID = OPIUM_UI:GetPlayerID(ply)
            OPIUM_UI.TradeSessions[sessionID] = {
                id = sessionID, ply1 = ply, ply2 = target,
                items1 = {}, items2 = {}, cards1 = {}, cards2 = {},
                ready1 = false, ready2 = false, timer1 = 0, timer2 = 0
            }
            OPIUM_UI.TradeSessions[OPIUM_UI:GetPlayerID(target)] = OPIUM_UI.TradeSessions[sessionID]
            OPIUM_UI:SyncTradeState(sessionID)
            ply:ChatPrint(target:Nick() .. " a accepté automatiquement (bot/test).")
        end)
    end
end)

concommand.Add("opium_trade_test", function(ply)
    if IsValid(ply) and not ply:IsSuperAdmin() then return end
    OPIUM_UI.TradeAutoAccept = not OPIUM_UI.TradeAutoAccept
    local status = OPIUM_UI.TradeAutoAccept and "ACTIVÉ" or "DÉSACTIVÉ"
    if IsValid(ply) then ply:ChatPrint("[Trade Test] Auto-accept " .. status) end
    print("[Opium Trade] Auto-accept: " .. status)
end)

concommand.Add("opium_bot_trade", function(ply)
    if not IsValid(ply) or not ply:IsSuperAdmin() then return end
    
    local bots = player.GetBots()
    if #bots == 0 then
        ply:ChatPrint("Erreur : Aucun bot présent sur le serveur. (Tapez 'bot' dans votre console au préalable)")
        return
    end
    
    local bot = bots[math.random(#bots)]
    
    OPIUM_UI.TradeRequests[OPIUM_UI:GetPlayerID(ply)] = bot
    
    net.Start("OpiumUI_TradeRequest")
    net.WriteEntity(bot)
    net.Send(ply)
    
    ply:ChatPrint("Le bot " .. bot:Nick() .. " vous a envoyé une demande d'échange !")
end)

net.Receive("OpiumUI_TradeAccept", function(len, ply)
    if not IsValid(ply) or not CheckRateLimit(ply, "trade_accept", 1) then return end
    
    local initiator = OPIUM_UI.TradeRequests[OPIUM_UI:GetPlayerID(ply)]
    if not IsValid(initiator) then return end
    OPIUM_UI.TradeRequests[OPIUM_UI:GetPlayerID(ply)] = nil

    if OPIUM_UI:GetTradeSession(ply) or OPIUM_UI:GetTradeSession(initiator) then return end

    local sessionID = OPIUM_UI:GetPlayerID(initiator)
    OPIUM_UI.TradeSessions[sessionID] = {
        id = sessionID, ply1 = initiator, ply2 = ply,
        items1 = {}, items2 = {}, cards1 = {}, cards2 = {},
        ready1 = false, ready2 = false, timer1 = 0, timer2 = 0
    }
    OPIUM_UI.TradeSessions[OPIUM_UI:GetPlayerID(ply)] = OPIUM_UI.TradeSessions[sessionID]
    OPIUM_UI:SyncTradeState(sessionID)
end)

net.Receive("OpiumUI_TradeDecline", function(len, ply)
    if not IsValid(ply) or not CheckRateLimit(ply, "trade_decline", 0.5) then return end
    
    local initiator = OPIUM_UI.TradeRequests[OPIUM_UI:GetPlayerID(ply)]
    if IsValid(initiator) then
        net.Start("OpiumUI_TradeCancel")
        net.WriteString(ply:Nick() .. " a décliné votre demande.")
        net.Send(initiator)
    end
    OPIUM_UI.TradeRequests[OPIUM_UI:GetPlayerID(ply)] = nil
end)

net.Receive("OpiumUI_TradeCancel", function(len, ply)
    if not IsValid(ply) or not CheckRateLimit(ply, "trade_cancel", 0.3) then return end
    local session = OPIUM_UI:GetTradeSession(ply)
    if session then OPIUM_UI:CancelTrade(session.id, ply:Nick() .. " a annulé l'échange.") end
end)

local function ResetReadyStateAndSync(session)
    session.ready1 = false
    session.ready2 = false
    if IsValid(session.ply1) then net.Start("OpiumUI_TradeHoldCancel"); net.Send(session.ply1) end
    if IsValid(session.ply2) then net.Start("OpiumUI_TradeHoldCancel"); net.Send(session.ply2) end
    OPIUM_UI:SyncTradeState(session.id)
end

net.Receive("OpiumUI_TradeAddItem", function(len, ply)
    if not IsValid(ply) or not CheckRateLimit(ply, "trade_item", 0.2) then return end
    local session = OPIUM_UI:GetTradeSession(ply)
    if not session then return end
    
    local class = SafeReadString(128)
    if not class then return end
    
    local inv = OPIUM_UI:GetInventory(ply)
    if not inv[class] then return end
    
    if (ply == session.ply1) then session.items1[class] = true else session.items2[class] = true end
    ResetReadyStateAndSync(session)
end)

net.Receive("OpiumUI_TradeRemoveItem", function(len, ply)
    if not IsValid(ply) or not CheckRateLimit(ply, "trade_item", 0.2) then return end
    local session = OPIUM_UI:GetTradeSession(ply)
    if not session then return end
    
    local class = SafeReadString(128)
    if not class then return end
    
    if (ply == session.ply1) then session.items1[class] = nil else session.items2[class] = nil end
    ResetReadyStateAndSync(session)
end)

net.Receive("OpiumUI_TradeAddCard", function(len, ply)
    if not IsValid(ply) or not CheckRateLimit(ply, "trade_card", 0.2) then return end
    local session = OPIUM_UI:GetTradeSession(ply)
    if not session then return end
    
    local index = net.ReadUInt(16)
    if not index then return end
    
    local cards = OPIUM_UI:GetGachaCards(ply)
    if not cards[index] then return end
    
    if (ply == session.ply1) then session.cards1[index] = true else session.cards2[index] = true end
    ResetReadyStateAndSync(session)
end)

net.Receive("OpiumUI_TradeRemoveCard", function(len, ply)
    if not IsValid(ply) or not CheckRateLimit(ply, "trade_card", 0.2) then return end
    local session = OPIUM_UI:GetTradeSession(ply)
    if not session then return end
    
    local index = net.ReadUInt(16)
    if not index then return end
    
    if (ply == session.ply1) then session.cards1[index] = nil else session.cards2[index] = nil end
    ResetReadyStateAndSync(session)
end)

net.Receive("OpiumUI_TradeHoldStart", function(len, ply)
    if not IsValid(ply) or not CheckRateLimit(ply, "trade_hold", 0.5) then return end
    local session = OPIUM_UI:GetTradeSession(ply)
    if not session then return end
    
    if ply == session.ply1 then session.ready1 = true else session.ready2 = true end
    OPIUM_UI:SyncTradeState(session.id)
    
    if session.ready1 and session.ready2 then OPIUM_UI:CompleteTrade(session.id) end
end)

net.Receive("OpiumUI_TradeHoldCancel", function(len, ply)
    if not IsValid(ply) or not CheckRateLimit(ply, "trade_hold", 0.2) then return end
    local session = OPIUM_UI:GetTradeSession(ply)
    if not session then return end
    
    if ply == session.ply1 then session.ready1 = false else session.ready2 = false end
    OPIUM_UI:SyncTradeState(session.id)
end)

net.Receive("OpiumUI_TradePartnerHolding", function(len, ply)
    if not IsValid(ply) or not CheckRateLimit(ply, "trade_phold", 0.05) then return end
    local session = OPIUM_UI:GetTradeSession(ply)
    if not session then return end
    
    local state = net.ReadBool()
    local target = (ply == session.ply1) and session.ply2 or session.ply1
    
    if IsValid(target) then
        net.Start("OpiumUI_TradePartnerHolding")
        net.WriteBool(state)
        net.Send(target)
    end
end)

hook.Add("PlayerDisconnected", "OpiumUI_TradeCleanup", function(ply)
    if not IsValid(ply) then return end
    local session = OPIUM_UI:GetTradeSession(ply)
    if session then OPIUM_UI:CancelTrade(session.id, ply:Nick() .. " s'est déconnecté.") end
    
    OPIUM_UI.TradeRequests[ply:SteamID64()] = nil
    
    local sid = ply:SteamID64()
    for k in pairs(OPIUM_UI.TradeRateLimits or {}) do
        if string.StartWith(k, sid) then OPIUM_UI.TradeRateLimits[k] = nil end
    end
end)
