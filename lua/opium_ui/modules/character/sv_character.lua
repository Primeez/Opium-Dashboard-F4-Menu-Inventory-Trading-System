util.AddNetworkString("OpiumUI_UpdateCosmetics")

net.Receive("OpiumUI_UpdateCosmetics", function(len, ply)
    if not IsValid(ply) then return end

    ply.OpiumUI_LastCosmeticUpdate = ply.OpiumUI_LastCosmeticUpdate or 0
    if CurTime() - ply.OpiumUI_LastCosmeticUpdate < 1 then return end
    ply.OpiumUI_LastCosmeticUpdate = CurTime()

    local skin = net.ReadUInt(8)
    local bgCount = net.ReadUInt(8)

    local maxBG = ply:GetNumBodyGroups()
    bgCount = math.min(bgCount, maxBG)

    if skin then
        local maxSkins = ply:SkinCount()
        if skin >= 0 and skin < maxSkins then
            ply:SetSkin(skin)
        end
    end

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
