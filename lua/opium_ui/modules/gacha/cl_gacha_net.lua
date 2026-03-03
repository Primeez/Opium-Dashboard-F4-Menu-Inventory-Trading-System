--[[
    Opium's UI - Gacha Client Networking
]]

net.Receive("OpiumUI_SyncTickets", function()
    local amount = net.ReadUInt(32)
    if IsValid(LocalPlayer()) then
        LocalPlayer().OpiumUI_Tickets = amount
        hook.Run("OpiumUI_TicketsUpdated", amount)
    end
end)




