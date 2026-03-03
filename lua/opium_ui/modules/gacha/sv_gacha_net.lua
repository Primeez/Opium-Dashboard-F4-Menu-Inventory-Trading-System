--[[
    Opium's UI - Gacha Networking Logic
]]

if not SERVER then return end

net.Receive("OpiumUI_GachaSummon", function(_, ply)
    if not IsValid(ply) then return end
    local count = net.ReadUInt(8)
    if count ~= 1 and count ~= 10 then return end
    OPIUM_UI:ProcessSummon(ply, count)
end)

net.Receive("OpiumUI_SellGachaCard", function(_, ply)
    if not IsValid(ply) then return end
    
    ply._opiumSellCD = ply._opiumSellCD or 0
    if CurTime() - ply._opiumSellCD < 0.5 then return end
    ply._opiumSellCD = CurTime()
    
    local index = net.ReadUInt(16)
    if index and index > 0 then OPIUM_UI:SellGachaCard(ply, index) end
end)

hook.Add("PlayerInitialSpawn", "OpiumUI_GachaCardsSync", function(ply)
    timer.Simple(3, function()
        if IsValid(ply) then OPIUM_UI:SyncGachaCards(ply) end
    end)
end)

net.Receive("OpiumUI_SyncGachaCards", function(_, ply)
    if IsValid(ply) then OPIUM_UI:SyncGachaCards(ply) end
end)




