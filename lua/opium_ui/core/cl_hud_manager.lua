-- Hides default DarkRP and GMod HUD elements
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

local opium_hud_enabled = GetConVar("opium_hud_enabled")

hook.Add("HUDShouldDraw", "OpiumUI_ToggleDefaultHUD", function(name)
    if opium_hud_enabled:GetBool() then
        if hideElements[name] then
            return false
        end
    end
end)

hook.Add("HUDPaint", "OpiumUI_CustomHUDDraw", function()
    if not opium_hud_enabled:GetBool() then return end
    
end)

