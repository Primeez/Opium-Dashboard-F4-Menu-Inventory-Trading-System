--[[
    Opium's UI - Admin Server Logic
    Handles economy management (Talismans Maudits) securely.
]]

util.AddNetworkString("OpiumUI_AdminAction")

-- Whitelist of valid admin actions
local VALID_ACTIONS = {
    ["give"] = true,
    ["set"]  = true,
    ["take"] = true,
}

-- Maximum tickets that can be given/set at once (prevents absurd values)
local MAX_TICKET_AMOUNT = 999999

net.Receive("OpiumUI_AdminAction", function(len, ply)
    if not IsValid(ply) then return end
    
    -- Security Check: admin only
    if not (ply:IsSuperAdmin() or ply:IsAdmin()) then
        return
    end

    -- Rate limiting / anti-spam
    ply.OpiumUI_LastAdminAction = ply.OpiumUI_LastAdminAction or 0
    if CurTime() - ply.OpiumUI_LastAdminAction < 0.5 then return end
    ply.OpiumUI_LastAdminAction = CurTime()

    local action = net.ReadString()
    local targetSteamID = net.ReadString()
    local amount = net.ReadUInt(32)

    -- Validate action (whitelist)
    if not VALID_ACTIONS[action] then return end
    
    -- Validate strings (prevent oversized payloads)
    if #action > 16 or #targetSteamID > 64 then return end
    
    -- Cap amount to sane maximum
    amount = math.Clamp(amount, 0, MAX_TICKET_AMOUNT)

    local targetPly = player.GetBySteamID(targetSteamID) or player.GetBySteamID64(targetSteamID)
    if not IsValid(targetPly) then return end

    if action == "give" then
        if amount > 0 then
            OPIUM_UI:AddTickets(targetPly, amount)
            MsgC(Color(255, 50, 50), "[Opium UI Admin] ", Color(255,255,255), ply:Nick() .. " gave " .. amount .. " tickets to " .. targetPly:Nick() .. "\n")
            if DarkRP and DarkRP.notify then
                DarkRP.notify(ply, 0, 3, "Vous avez donné " .. amount .. " Talismans à " .. targetPly:Nick())
            end
        end
    elseif action == "set" then
        OPIUM_UI:SetTickets(targetPly, amount)
        MsgC(Color(255, 50, 50), "[Opium UI Admin] ", Color(255,255,255), ply:Nick() .. " set " .. targetPly:Nick() .. "'s tickets to " .. amount .. "\n")
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, 0, 3, "Vous avez défini les Talismans de " .. targetPly:Nick() .. " à " .. amount)
        end
    elseif action == "take" then
        if amount > 0 then
            OPIUM_UI:TakeTickets(targetPly, amount)
            MsgC(Color(255, 50, 50), "[Opium UI Admin] ", Color(255,255,255), ply:Nick() .. " took " .. amount .. " tickets from " .. targetPly:Nick() .. "\n")
            if DarkRP and DarkRP.notify then
                DarkRP.notify(ply, 0, 3, "Vous avez retiré " .. amount .. " Talismans de " .. targetPly:Nick())
            end
        end
    end
end)

-------------------------------------------------
-- WEAPON BLACKLIST MANAGEMENT
-------------------------------------------------
util.AddNetworkString("OpiumUI_BlacklistAdd")
util.AddNetworkString("OpiumUI_BlacklistRemove")
util.AddNetworkString("OpiumUI_BlacklistSync")

--- Load blacklist override from file data
local function LoadBlacklistOverride()
    local raw = file.Read("opium_ui/blacklist.txt", "DATA")
    if raw and raw ~= "" then
        local ok, data = pcall(util.JSONToTable, raw)
        if ok and istable(data) then
            return data
        end
    end
    return nil
end

--- Save blacklist to file data
local function SaveBlacklist()
    local cfg = OPIUM_UI.Config.Inventory or {}
    local list = cfg.BlacklistedWeapons or {}
    file.CreateDir("opium_ui")
    file.Write("opium_ui/blacklist.txt", util.TableToJSON(list))
end

--- Sync blacklist to a player (or all)
function OPIUM_UI:SyncBlacklist(ply)
    local cfg = OPIUM_UI.Config.Inventory or {}
    local list = cfg.BlacklistedWeapons or {}
    
    net.Start("OpiumUI_BlacklistSync")
    net.WriteUInt(#list, 16)
    for _, wep in ipairs(list) do
        net.WriteString(wep)
    end
    if ply then
        net.Send(ply)
    else
        net.Broadcast()
    end
end

-- Load saved blacklist on startup
hook.Add("Initialize", "OpiumUI_LoadBlacklist", function()
    local saved = LoadBlacklistOverride()
    if saved then
        OPIUM_UI.Config.Inventory = OPIUM_UI.Config.Inventory or {}
        OPIUM_UI.Config.Inventory.BlacklistedWeapons = saved
    end
end)

-- Sync on join
hook.Add("PlayerInitialSpawn", "OpiumUI_BlacklistSync", function(ply)
    timer.Simple(3, function()
        if IsValid(ply) then
            OPIUM_UI:SyncBlacklist(ply)
        end
    end)
end)

-- Add weapon to blacklist
net.Receive("OpiumUI_BlacklistAdd", function(_, ply)
    if not IsValid(ply) then return end
    if not (ply:IsSuperAdmin() or ply:IsAdmin()) then return end
    
    ply.OpiumUI_LastAdminAction = ply.OpiumUI_LastAdminAction or 0
    if CurTime() - ply.OpiumUI_LastAdminAction < 0.3 then return end
    ply.OpiumUI_LastAdminAction = CurTime()
    
    local class = string.lower(string.Trim(net.ReadString()))
    if #class == 0 or #class > 128 then return end
    
    local cfg = OPIUM_UI.Config.Inventory or {}
    cfg.BlacklistedWeapons = cfg.BlacklistedWeapons or {}
    OPIUM_UI.Config.Inventory = cfg
    
    if not table.HasValue(cfg.BlacklistedWeapons, class) then
        table.insert(cfg.BlacklistedWeapons, class)
        SaveBlacklist()
        OPIUM_UI:SyncBlacklist()
        MsgC(Color(255, 50, 50), "[Opium UI] ", Color(255,255,255), ply:Nick() .. " blacklisted weapon: " .. class .. "\n")
    end
end)

-- Remove weapon from blacklist (whitelist)
net.Receive("OpiumUI_BlacklistRemove", function(_, ply)
    if not IsValid(ply) then return end
    if not (ply:IsSuperAdmin() or ply:IsAdmin()) then return end
    
    ply.OpiumUI_LastAdminAction = ply.OpiumUI_LastAdminAction or 0
    if CurTime() - ply.OpiumUI_LastAdminAction < 0.3 then return end
    ply.OpiumUI_LastAdminAction = CurTime()
    
    local class = string.lower(string.Trim(net.ReadString()))
    if #class == 0 or #class > 128 then return end
    
    local cfg = OPIUM_UI.Config.Inventory or {}
    cfg.BlacklistedWeapons = cfg.BlacklistedWeapons or {}
    OPIUM_UI.Config.Inventory = cfg
    
    for i, v in ipairs(cfg.BlacklistedWeapons) do
        if v == class then
            table.remove(cfg.BlacklistedWeapons, i)
            break
        end
    end
    
    SaveBlacklist()
    OPIUM_UI:SyncBlacklist()
    MsgC(Color(255, 50, 50), "[Opium UI] ", Color(255,255,255), ply:Nick() .. " whitelisted weapon: " .. class .. "\n")
end)
