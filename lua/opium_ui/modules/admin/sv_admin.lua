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

-------------------------------------------------
-- CONFIGURATION MANAGEMENT
-------------------------------------------------
util.AddNetworkString("OpiumUI_ConfigSync")
util.AddNetworkString("OpiumUI_AdminUpdateConfig")

-- Load config override and merge with defaults
function OPIUM_UI:ReloadGlobalConfig()
    if not file.Exists("opium_ui/config.txt", "DATA") then return end
    local raw = file.Read("opium_ui/config.txt", "DATA")
    if raw and raw ~= "" then
        local ok, data = pcall(util.JSONToTable, raw)
        if ok and istable(data) then
            -- Deep merge to preserve defaults if keys are missing
            table.Merge(OPIUM_UI.Config, data)
        end
    end
end

-- Call immediately in case of auto-refresh
OPIUM_UI:ReloadGlobalConfig()

-- Save specific parts of the config that admins can change
local function SaveConfigOverride(newConfig)
    file.CreateDir("opium_ui")
    file.Write("opium_ui/config.txt", util.TableToJSON(newConfig, true))
    -- Merge and notify clients
    table.Merge(OPIUM_UI.Config, newConfig)
    
    local payload = util.TableToJSON(newConfig, true)
    local compressed = util.Compress(payload)
    net.Start("OpiumUI_ConfigSync")
    net.WriteUInt(#compressed, 32)
    net.WriteData(compressed, #compressed)
    net.Broadcast()
end

-- Send config to a specific player
local function SendConfigToPlayer(ply)
    local raw = file.Read("opium_ui/config.txt", "DATA")
    if not raw or raw == "" then return end
    
    local ok, parsed = pcall(util.JSONToTable, raw)
    if not ok or not istable(parsed) then return end
    
    local compressed = util.Compress(raw)
    net.Start("OpiumUI_ConfigSync")
    net.WriteUInt(#compressed, 32)
    net.WriteData(compressed, #compressed)
    net.Send(ply)
end

-- Hook into initialize to load the saved config
hook.Add("Initialize", "OpiumUI_LoadGlobalConfig", function()
    OPIUM_UI:ReloadGlobalConfig()
end)

-- Send on join
hook.Add("PlayerInitialSpawn", "OpiumUI_SyncConfigOnJoin", function(ply)
    timer.Simple(2, function()
        if IsValid(ply) then
            SendConfigToPlayer(ply)
        end
    end)
end)

-- Receive config updates from Admin Panel
net.Receive("OpiumUI_AdminUpdateConfig", function(len, ply)
    if not IsValid(ply) then return end
    if not (ply:IsSuperAdmin() or ply:IsAdmin()) then return end
    
    -- Anti-spam
    ply.OpiumUI_LastConfigUpdate = ply.OpiumUI_LastConfigUpdate or 0
    if CurTime() - ply.OpiumUI_LastConfigUpdate < 2 then return end
    ply.OpiumUI_LastConfigUpdate = CurTime()
    
    local dataLen = net.ReadUInt(32)
    if dataLen > 1024 * 50 then return end -- 50KB max sanity check
    
    local compressed = net.ReadData(dataLen)
    local jsonStr = util.Decompress(compressed)
    if not jsonStr then return end
    
    local ok, newConfig = pcall(util.JSONToTable, jsonStr)
    if ok and istable(newConfig) then
        SaveConfigOverride(newConfig)
        MsgC(Color(255, 50, 50), "[Opium UI] ", Color(255,255,255), ply:Nick() .. " a mis à jour la configuration globale.\n")
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, 0, 4, "Configuration Globale sauvegardée et appliquée !")
        end
    end
end)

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

-------------------------------------------------
-- INVENTORY & GACHA MANAGEMENT
-------------------------------------------------
util.AddNetworkString("OpiumUI_AdminRequestInv")
util.AddNetworkString("OpiumUI_AdminSendInv")
util.AddNetworkString("OpiumUI_AdminGiveItem")
util.AddNetworkString("OpiumUI_AdminRemoveItem")
util.AddNetworkString("OpiumUI_AdminGiveCard")
util.AddNetworkString("OpiumUI_AdminRemoveCard")

net.Receive("OpiumUI_AdminRequestInv", function(len, ply)
    if not (ply:IsSuperAdmin() or ply:IsAdmin()) then return end
    
    local target = net.ReadEntity()
    if not IsValid(target) or not target:IsPlayer() then return end
    
    local items = OPIUM_UI:GetInventory(target) or {}
    local cards = OPIUM_UI:GetGachaCards(target) or {}
    
    net.Start("OpiumUI_AdminSendInv")
    net.WriteEntity(target)
    
    net.WriteUInt(table.Count(items), 16)
    for class, v in pairs(items) do
        net.WriteString(class)
        net.WriteUInt(v.quantity or 1, 16)
    end
    
    net.WriteUInt(table.Count(cards), 16)
    for idx, card in pairs(cards) do
        net.WriteUInt(idx, 16)
        net.WriteString(card.rarity or "common")
    end
    
    net.Send(ply)
end)

net.Receive("OpiumUI_AdminGiveItem", function(len, ply)
    if not (ply:IsSuperAdmin() or ply:IsAdmin()) then return end
    local target = net.ReadEntity()
    
    local targetSteamID = nil
    if IsValid(target) and target:IsPlayer() then
        targetSteamID = target:SteamID()
    else
        targetSteamID = net.ReadString() -- Offline fallback
        -- check if player is online anyway
        local p = player.GetBySteamID(targetSteamID) or player.GetBySteamID64(targetSteamID)
        if IsValid(p) then target = p end
    end
    
    local class = net.ReadString()
    local amount = net.ReadUInt(8)
    
    if targetSteamID and targetSteamID ~= "" then
        if IsValid(target) then
            local inv = OPIUM_UI:GetInventory(target)
            inv[class] = { id = class, quantity = 1, clip1 = 0, clip2 = 0 }
            OPIUM_UI:SaveInventory(target)
            if OPIUM_UI.SyncInventory then OPIUM_UI:SyncInventory(target) end
            if DarkRP and DarkRP.notify then DarkRP.notify(ply, 0, 4, "Objet donné en ligne à " .. target:Nick()) end
        else
            -- Offline support via text JSON parsing
            local dbRaw = util.GetPData(targetSteamID, "OpiumUI_Inventory", "{}")
            local inv = util.JSONToTable(dbRaw) or {}
            inv[class] = { id = class, quantity = 1, clip1 = 0, clip2 = 0 }
            util.SetPData(targetSteamID, "OpiumUI_Inventory", util.TableToJSON(inv))
            if DarkRP and DarkRP.notify then DarkRP.notify(ply, 0, 4, "Objet donné HORS-LIGNE à " .. targetSteamID) end
        end
    end
end)

net.Receive("OpiumUI_AdminRemoveItem", function(len, ply)
    if not (ply:IsSuperAdmin() or ply:IsAdmin()) then return end
    local target = net.ReadEntity()
    local class = net.ReadString()
    local amount = net.ReadUInt(8)
    
    if IsValid(target) then
        local inv = OPIUM_UI:GetInventory(target)
        if inv[class] then
            inv[class] = nil
            OPIUM_UI:SaveInventory(target)
            if OPIUM_UI.SyncInventory then OPIUM_UI:SyncInventory(target) end
        end
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, 0, 4, "Objet retiré de " .. target:Nick())
        end
    end
end)

net.Receive("OpiumUI_AdminGiveCard", function(len, ply)
    if not (ply:IsSuperAdmin() or ply:IsAdmin()) then return end
    local target = net.ReadEntity()
    
    local targetSteamID = nil
    if IsValid(target) and target:IsPlayer() then
        targetSteamID = target:SteamID()
    else
        targetSteamID = net.ReadString() -- Offline fallback
        local p = player.GetBySteamID(targetSteamID) or player.GetBySteamID64(targetSteamID)
        if IsValid(p) then target = p end
    end
    
    local rarity = net.ReadString()
    
    if targetSteamID and targetSteamID ~= "" then
        if IsValid(target) then
            OPIUM_UI:AddGachaCards(target, {{rarity = rarity}})
            if OPIUM_UI.SyncGachaCards then OPIUM_UI:SyncGachaCards(target) end
            if DarkRP and DarkRP.notify then DarkRP.notify(ply, 0, 4, "Carte donnée en ligne à " .. target:Nick()) end
        else
            -- Offline support via text JSON parsing
            local dbRaw = util.GetPData(targetSteamID, "OpiumUI_GachaCards", "{}")
            local cards = util.JSONToTable(dbRaw) or {}
            table.insert(cards, { rarity = rarity })
            util.SetPData(targetSteamID, "OpiumUI_GachaCards", util.TableToJSON(cards))
            if DarkRP and DarkRP.notify then DarkRP.notify(ply, 0, 4, "Carte donnée HORS-LIGNE à " .. targetSteamID) end
        end
    end
end)

net.Receive("OpiumUI_AdminRemoveCard", function(len, ply)
    if not (ply:IsSuperAdmin() or ply:IsAdmin()) then return end
    local target = net.ReadEntity()
    local index = net.ReadUInt(16)
    
    if IsValid(target) then
        OPIUM_UI:RemoveGachaCard(target, index)
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, 0, 4, "Carte retirée pour " .. target:Nick())
        end
    end
end)




