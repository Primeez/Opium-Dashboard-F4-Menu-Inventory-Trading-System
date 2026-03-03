--[[
    Opium's UI - Server Character Logic
    Handles applying skin and bodygroup changes from the UI.
]]

util.AddNetworkString("OpiumUI_UpdateCosmetics")

net.Receive("OpiumUI_UpdateCosmetics", function(len, ply)
    if not IsValid(ply) then return end

    -- Rate limit (1 second cooldown)
    ply.OpiumUI_LastCosmeticUpdate = ply.OpiumUI_LastCosmeticUpdate or 0
    if CurTime() - ply.OpiumUI_LastCosmeticUpdate < 1 then return end
    ply.OpiumUI_LastCosmeticUpdate = CurTime()

    local skin = net.ReadUInt(8)
    local bgCount = net.ReadUInt(8)

    -- Clamp bodygroup count to actual model bodygroups (anti-exploit)
    local maxBG = ply:GetNumBodyGroups()
    bgCount = math.min(bgCount, maxBG)

    -- Apply skin (validated against model's skin count)
    if skin then
        local maxSkins = ply:SkinCount()
        if skin >= 0 and skin < maxSkins then
            ply:SetSkin(skin)
        end
    end

    -- Apply bodygroups (validated)
    for i = 1, bgCount do
        local bgId = net.ReadUInt(8)
        local bgVal = net.ReadUInt(8)
        
        if bgId >= 0 and bgId < maxBG then
            local maxVal = ply:GetBodygroupCount(bgId)
            if bgVal >= 0 and bgVal < maxVal then
                ply:SetBodygroup(bgId, bgVal)
            end
        end
    end
end)




