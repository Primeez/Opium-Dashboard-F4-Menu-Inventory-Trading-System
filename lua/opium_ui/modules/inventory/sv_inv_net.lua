--[[
    Opium's UI - SWEP Inventory Networking
]]

if not SERVER then return end

net.Receive("OpiumUI_InvStoreWeapon", function(_, ply)
    if not IsValid(ply) then return end
    
    ply._opiumInvCD = ply._opiumInvCD or 0
    if CurTime() - ply._opiumInvCD < 0.3 then return end
    ply._opiumInvCD = CurTime()
    
    local class = net.ReadString()
    if not isstring(class) or #class == 0 or #class > 128 then return end
    
    OPIUM_UI:StoreWeapon(ply, class)
end)

net.Receive("OpiumUI_InvEquipWeapon", function(_, ply)
    if not IsValid(ply) then return end
    
    ply._opiumInvCD = ply._opiumInvCD or 0
    if CurTime() - ply._opiumInvCD < 0.3 then return end
    ply._opiumInvCD = CurTime()
    
    local class = net.ReadString()
    if not isstring(class) or #class == 0 or #class > 128 then return end
    
    OPIUM_UI:EquipWeapon(ply, class)
end)




