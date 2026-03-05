if not SERVER then return end

util.AddNetworkString("OpiumUI_GachaSummon")
util.AddNetworkString("OpiumUI_GachaResult")
util.AddNetworkString("OpiumUI_SyncGachaCards")
util.AddNetworkString("OpiumUI_SellGachaCard")

local MAX_CARDS = (OPIUM_UI.Config and OPIUM_UI.Config.Gacha and OPIUM_UI.Config.Gacha.MaxCards) or 20
OPIUM_UI.GachaCooldowns = OPIUM_UI.GachaCooldowns or {}

local function GetTotalWeight()
    local total = 0
    local rates = OPIUM_UI.Config.Gacha and OPIUM_UI.Config.Gacha.Rates or {common=100}
    for _, weight in pairs(rates) do total = total + weight end
    return total
end

function OPIUM_UI:RollRarity()
    local total = GetTotalWeight()
    local roll = math.random() * total
    local cumul = 0
    local rates = self.Config.Gacha and self.Config.Gacha.Rates or {common=100}
    for rarity, weight in pairs(rates) do
        cumul = cumul + weight
        if roll <= cumul then return rarity end
    end
    return "common"
end

function OPIUM_UI:SellGachaCard(ply, index)
    if not IsValid(ply) then return false end
    local cards = self:GetGachaCards(ply)
    local card = cards[index]
    if not card then return false end
    
    local rarity = card.rarity or "common"
    local cfg = OPIUM_UI.Config.Gacha or {}
    local prices = cfg.CardSellPrices or {
        common = 100, rare = 500, epic = 2000, 
        legend = 8000, transcendent = 50000
    }
    
    local price = prices[rarity] or 100
    
    if self:RemoveGachaCard(ply, index) then
        if ply.addMoney then
            ply:addMoney(price)
            if DarkRP and DarkRP.notify then
                DarkRP.notify(ply, 0, 4, string.format(OPIUM_UI:Lang("gacha_sold_card_msg") or "You sold a %s card for %s!", rarity, DarkRP.formatMoney(price)))
            end
        end
        return true
    end
    return false
end

function OPIUM_UI:SyncGachaCards(ply)
    if not IsValid(ply) then return end
    local cards = self:GetGachaCards(ply)
    net.Start("OpiumUI_SyncGachaCards")
    net.WriteUInt(#cards, 8)
    net.WriteUInt(MAX_CARDS, 8)
    for _, card in ipairs(cards) do
        net.WriteString(card.rarity or "common")
        net.WriteUInt(card.time or 0, 32)
    end
    net.Send(ply)
end

function OPIUM_UI:ProcessSummon(ply, count)
    if not IsValid(ply) then return false end
    local steamid = ply:SteamID64()

    if self.GachaCooldowns[steamid] and CurTime() - self.GachaCooldowns[steamid] < 1 then return false end
    self.GachaCooldowns[steamid] = CurTime()

    if not self:CanSummonGacha(ply, count) then
        net.Start("OpiumUI_GachaResult"); net.WriteUInt(0, 8); net.WriteString("error_cardlimit"); net.Send(ply)
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, 1, 4, string.format(OPIUM_UI:Lang("gacha_collection_full_msg") or "Collection full! (Max %s cards)", MAX_CARDS))
        else
            ply:PrintMessage(HUD_PRINTCENTER, "Collection pleine ! (Max " .. MAX_CARDS .. " cartes)")
        end
        return false
    end

    if not self:TakeTickets(ply, count) then
        net.Start("OpiumUI_GachaResult"); net.WriteUInt(0, 8); net.WriteString("error_nomoney"); net.Send(ply)
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, 1, 4, OPIUM_UI:Lang("gacha_not_enough") or "Not enough Talismans!")
        else
            ply:PrintMessage(HUD_PRINTCENTER, "Pas assez de Talismans !")
        end
        return false
    end

    local results = {}
    for i = 1, count do table.insert(results, { rarity = self:RollRarity() }) end

    self:AddGachaCards(ply, results)

    net.Start("OpiumUI_GachaResult")
    net.WriteUInt(#results, 8)
    for _, result in ipairs(results) do net.WriteString(result.rarity) end
    net.Send(ply)

    self:SyncGachaCards(ply)
    hook.Run("OpiumUI_GachaSummoned", ply, results)

    return true
end

hook.Add("PlayerDisconnected", "OpiumUI_GachaCooldownCleanup", function(ply)
    if IsValid(ply) then OPIUM_UI.GachaCooldowns[ply:SteamID64()] = nil end
end)
