--[[
    Opium's UI - Gacha Tickets Economy (Server)
    Handles the "Talismans Maudits" persistent economy
]]

util.AddNetworkString("OpiumUI_SyncTickets")

-- Get tickets
function OPIUM_UI:GetTickets(ply)
    if not IsValid(ply) then return 0 end
    return tonumber(ply:GetPData("OpiumUI_Tickets", 0)) or 0
end

-- Set tickets directly
function OPIUM_UI:SetTickets(ply, amount)
    if not IsValid(ply) then return end
    amount = math.max(0, math.floor(amount))
    ply:SetPData("OpiumUI_Tickets", amount)
    self:SyncTickets(ply)
end

-- Add tickets
function OPIUM_UI:AddTickets(ply, amount)
    if not IsValid(ply) or amount <= 0 then return end
    local current = self:GetTickets(ply)
    self:SetTickets(ply, current + amount)
end

-- Take tickets (returns true if successful, false if not enough)
function OPIUM_UI:TakeTickets(ply, amount)
    if not IsValid(ply) or amount <= 0 then return false end
    local current = self:GetTickets(ply)
    if current >= amount then
        self:SetTickets(ply, current - amount)
        return true
    end
    return false
end

-- Sync balance to client
function OPIUM_UI:SyncTickets(ply)
    if not IsValid(ply) then return end
    local current = self:GetTickets(ply)
    
    net.Start("OpiumUI_SyncTickets")
    net.WriteUInt(current, 32)
    net.Send(ply)
end

-- Sync on spawn / join
hook.Add("PlayerInitialSpawn", "OpiumUI_SyncTicketsOnJoin", function(ply)
    timer.Simple(1, function()
        if IsValid(ply) then
            OPIUM_UI:SyncTickets(ply)
        end
    end)
end)

-- Console command for giving tickets (superadmin only)
concommand.Add("opium_give_tickets", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsSuperAdmin() then
        ply:PrintMessage(HUD_PRINTCONSOLE, "Access denied.")
        return
    end

    local targetStr = args[1]
    local amount = tonumber(args[2])

    if not targetStr or not amount or amount <= 0 then
        local printObj = IsValid(ply) and ply or MsgN
        if type(printObj) == "Player" then
            printObj:PrintMessage(HUD_PRINTCONSOLE, "Usage: opium_give_tickets <player_name_or_steamid> <amount>")
        else
            MsgN("Usage: opium_give_tickets <player_name_or_steamid> <amount>")
        end
        return
    end

    local targetBase = player.GetBySteamID(targetStr) or player.GetBySteamID64(targetStr)
    if not IsValid(targetBase) then
        for _, p in ipairs(player.GetAll()) do
            if string.find(string.lower(p:Nick()), string.lower(targetStr), 1, true) then
                targetBase = p
                break
            end
        end
    end

    if IsValid(targetBase) then
        OPIUM_UI:AddTickets(targetBase, amount)
        
        local msg = "Gave " .. amount .. " Talismans Maudits to " .. targetBase:Nick()
        if IsValid(ply) then
            ply:PrintMessage(HUD_PRINTCONSOLE, msg)
        else
            MsgN(msg)
        end
        
        targetBase:PrintMessage(HUD_PRINTTALK, "[Gacha] Vous avez reçu " .. amount .. " Talisman(s) Maudit(s) !")
    else
        local printObj = IsValid(ply) and ply or MsgN
        if type(printObj) == "Player" then
            printObj:PrintMessage(HUD_PRINTCONSOLE, "Player not found.")
        else
            MsgN("Player not found.")
        end
    end
end)




