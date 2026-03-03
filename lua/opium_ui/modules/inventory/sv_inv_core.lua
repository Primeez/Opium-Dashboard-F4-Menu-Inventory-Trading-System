--[[
    Opium's UI - SWEP Inventory Core Logic
]]

if not SERVER then return end

util.AddNetworkString("OpiumUI_InvSync")
util.AddNetworkString("OpiumUI_InvStoreWeapon")
util.AddNetworkString("OpiumUI_InvEquipWeapon")

OPIUM_UI.Inventories = OPIUM_UI.Inventories or {}

--- Get a player's stored weapon count
function OPIUM_UI:GetInventoryCount(ply)
    local inv = self:GetInventory(ply)
    local count = 0
    for _ in pairs(inv) do count = count + 1 end
    return count
end

--- Store an equipped weapon into the inventory
function OPIUM_UI:StoreWeapon(ply, class)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if not isstring(class) or #class == 0 or #class > 128 then return false end
    if not ply:HasWeapon(class) then return false end

    local cfg = OPIUM_UI.Config.Inventory or {}
    local blacklist = cfg.BlacklistedWeapons or { "weapon_physgun", "gmod_tool" }
    
    if table.HasValue(blacklist, class) then
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, 1, 4, "Vous ne pouvez pas ranger cette arme.")
        end
        return false
    end

    local inv = self:GetInventory(ply)
    
    -- Compter les slots utilisés (par arme unique)
    local maxSlots = cfg.SlotCount or 24
    local currentCount = 0
    for k, v in pairs(inv) do currentCount = currentCount + 1 end
    
    -- Si on n'a pas l'arme et que l'inventaire est plein
    if not inv[class] and currentCount >= maxSlots then
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, 1, 4, "Votre inventaire est plein.")
        end
        return false
    end

    local wep = ply:GetWeapon(class)
    if not IsValid(wep) then return false end
    
    local clip1 = wep:Clip1()
    local clip2 = wep:Clip2()

    -- Seulement mtn on lui retire
    ply:StripWeapon(class)

    if inv[class] then
        inv[class].quantity = (inv[class].quantity or 1) + 1
        inv[class].clip1 = clip1
        inv[class].clip2 = clip2
    else
        inv[class] = {
            id = class,
            clip1 = clip1,
            clip2 = clip2,
            quantity = 1
        }
    end

    self:SaveInventory(ply)
    self:SyncInventory(ply)
    
    return true
end

--- Equip a weapon from the inventory
function OPIUM_UI:EquipWeapon(ply, class)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if not isstring(class) or #class == 0 or #class > 128 then return false end

    local inv = self:GetInventory(ply)
    if not inv[class] then return false end

    local data = inv[class]
    local wep = ply:Give(class)
    
    if IsValid(wep) then
        if data.clip1 and data.clip1 >= 0 then wep:SetClip1(data.clip1) end
        if data.clip2 and data.clip2 >= 0 then wep:SetClip2(data.clip2) end
    end

    if data.quantity and data.quantity > 1 then
        data.quantity = data.quantity - 1
    else
        inv[class] = nil
    end
    
    self:SaveInventory(ply)
    self:SyncInventory(ply)
    return true
end

--- Sync inventory to client
function OPIUM_UI:SyncInventory(ply)
    if not IsValid(ply) then return end
    local inv = self:GetInventory(ply)
    
    local cfg = OPIUM_UI.Config.Inventory or {}
    local blacklist = cfg.BlacklistedWeapons or { "weapon_physgun", "gmod_tool" }
    
    local validCount = 0
    for class, _ in pairs(inv) do
        if not table.HasValue(blacklist, class) then
            validCount = validCount + 1
        end
    end

    net.Start("OpiumUI_InvSync")
    net.WriteUInt(validCount, 8)
    for class, data in pairs(inv) do
        if not table.HasValue(blacklist, class) then
            net.WriteString(class)
            net.WriteInt(data.clip1 or -1, 16)
            net.WriteInt(data.clip2 or -1, 16)
            net.WriteUInt(data.quantity or 1, 8)
        end
    end
    net.Send(ply)
end

hook.Add("PlayerInitialSpawn", "OpiumUI_InvSync", function(ply)
    timer.Simple(2, function()
        if IsValid(ply) then OPIUM_UI:SyncInventory(ply) end
    end)
end)

net.Receive("OpiumUI_InvSync", function(_, ply)
    if IsValid(ply) then OPIUM_UI:SyncInventory(ply) end
end)




