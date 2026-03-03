--[[
    Opium's UI - HUD Manager
    Gère l'affichage ou la désactivation du HUD personnalisé et des HUDs par défaut.
]]

local hideElements = {
    ["DarkRP_HUD"] = true,
    ["DarkRP_EntityDisplay"] = false, 
    ["DarkRP_ZombieTracker"] = true,
    ["DarkRP_LocalPlayerHUD"] = true,
    ["DarkRP_Hungermod"] = true,
    ["DarkRP_Agenda"] = true,
    ["CHudHealth"] = true,
    ["CHudBattery"] = true,
    ["CHudSuitPower"] = true,
    ["CHudAmmo"] = true,
    ["CHudSecondaryAmmo"] = true
}

-- Masquer les HUDs standards si le HUD personnalisé Opium est activé
hook.Add("HUDShouldDraw", "OpiumUI_ToggleDefaultHUD", function(name)
    if GetConVar("opium_hud_enabled"):GetBool() then
        if hideElements[name] then
            return false
        end
    end
end)

-- Hook pour dessiner le futur HUD personnalisé si activé
hook.Add("HUDPaint", "OpiumUI_CustomHUDDraw", function()
    if not GetConVar("opium_hud_enabled"):GetBool() then return end
    
    -- Le code de dessin du HUD viendra ici
end)




