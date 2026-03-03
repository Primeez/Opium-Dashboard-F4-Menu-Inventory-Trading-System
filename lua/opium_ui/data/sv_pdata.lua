--[[
    Opium's UI - Data Management (PData)
    Handles saving and loading player data across sessions.
]]

if not SERVER then return end

local MAX_CARDS = 20

--- Get player's gacha card collection
function OPIUM_UI:GetGachaCards(ply)
    if not IsValid(ply) then return {} end
    local raw = ply:GetPData("opium_gacha_cards", "")
    if raw == "" then return {} end
    
    local ok, data = pcall(util.JSONToTable, raw)
    if ok and istable(data) then
        return data
    end
    return {}
end

--- Save gacha cards to PData
function OPIUM_UI:SaveGachaCards(ply, cards)
    if not IsValid(ply) then return end
    local json = util.TableToJSON(cards)
    ply:SetPData("opium_gacha_cards", json)
end

--- Get card count
function OPIUM_UI:GetGachaCardCount(ply)
    local cards = self:GetGachaCards(ply)
    return #cards
end

--- Check if player can summon (under 20 cards)
function OPIUM_UI:CanSummonGacha(ply, count)
    local current = self:GetGachaCardCount(ply)
    return (current + count) <= MAX_CARDS
end

--- Add cards to collection
function OPIUM_UI:AddGachaCards(ply, newCards)
    local cards = self:GetGachaCards(ply)
    for _, card in ipairs(newCards) do
        if #cards >= MAX_CARDS then break end
        table.insert(cards, {
            rarity = card.rarity,
            time = os.time(),
        })
    end
    self:SaveGachaCards(ply, cards)
end

--- Remove a card from collection by index
function OPIUM_UI:RemoveGachaCard(ply, index)
    if not IsValid(ply) then return false end
    
    local cards = self:GetGachaCards(ply)
    if not cards[index] then return false end
    
    table.remove(cards, index)
    self:SaveGachaCards(ply, cards)
    
    if self.SyncGachaCards then
        self:SyncGachaCards(ply)
    end
    
    
    return true
end

-------------------------------------------------
-- INVENTORY STORAGE (PData)
-------------------------------------------------

--- Load inventory from PData (Internal, use GetInventory instead)
local function LoadInventoryFromPData(ply)
    if not IsValid(ply) then return {} end
    local raw = ply:GetPData("opium_inventory", "")
    if raw == "" then return {} end
    
    local ok, data = pcall(util.JSONToTable, raw)
    if ok and istable(data) then
        local cfg = OPIUM_UI.Config.Inventory or {}
        local blacklist = cfg.BlacklistedWeapons or { "weapon_physgun", "gmod_tool" }
        local filtered = {}
        for class, info in pairs(data) do
            if not table.HasValue(blacklist, class) then
                filtered[class] = info
            end
        end
        if table.Count(filtered) < table.Count(data) then
            timer.Simple(0.1, function()
                if IsValid(ply) then OPIUM_UI:SaveInventory(ply) end
            end)
        end
        return filtered
    end
    return {}
end

--- Save inventory to PData
function OPIUM_UI:SaveInventory(ply)
    if not IsValid(ply) then return end
    local steamid = ply:SteamID64()
    self.Inventories = self.Inventories or {}
    local inv = self.Inventories[steamid] or {}
    local json = util.TableToJSON(inv)
    ply:SetPData("opium_inventory", json)
end

--- Get a player's inventory
function OPIUM_UI:GetInventory(ply)
    if not IsValid(ply) then return {} end
    self.Inventories = self.Inventories or {}
    local steamid = ply:SteamID64()
    if not self.Inventories[steamid] then
        self.Inventories[steamid] = LoadInventoryFromPData(ply)
    end
    return self.Inventories[steamid]
end




