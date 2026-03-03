--[[
    Opium's UI - Inventory & Gacha Client Networking
]]

-- Network synchronization from Server to Client
net.Receive("OpiumUI_InvSync", function()
    local count = net.ReadUInt(8)
    OPIUM_UI.Inventories = {}

    for i = 1, count do
        local class = net.ReadString()
        local clip1 = net.ReadInt(16)
        local clip2 = net.ReadInt(16)
        local quantity = net.ReadUInt(8)

        OPIUM_UI.Inventories[class] = {
            id = class,
            clip1 = clip1,
            clip2 = clip2,
            quantity = quantity
        }
    end

    hook.Run("OpiumUI_InventoryUpdated")
end)

-- Gacha card collection sync from server
OPIUM_UI.GachaCards = OPIUM_UI.GachaCards or {}
OPIUM_UI.GachaMaxCards = 20

net.Receive("OpiumUI_SyncGachaCards", function()
    local count = net.ReadUInt(8)
    local maxCards = net.ReadUInt(8)
    OPIUM_UI.GachaMaxCards = maxCards
    OPIUM_UI.GachaCards = {}

    for i = 1, count do
        local rarity = net.ReadString()
        local timestamp = net.ReadUInt(32)
        table.insert(OPIUM_UI.GachaCards, {
            rarity = rarity,
            time = timestamp,
        })
    end

    hook.Run("OpiumUI_GachaCardsUpdated")
end)




