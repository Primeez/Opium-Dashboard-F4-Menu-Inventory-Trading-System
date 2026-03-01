--[[
    Opium's UI - Jujutsu Kaisen DarkRP Menu
    Main entry point - Loads the entire addon

    (c) Opium's - All Rights Reserved
    https://www.gmodstore.com/
]]

OPIUM_UI = OPIUM_UI or {}
OPIUM_UI.Version = "1.0.0"
OPIUM_UI.Author = "Opium's"
OPIUM_UI.BasePath = "opium_ui"

-- Load the autoloader first, then let it handle everything
if SERVER then
    AddCSLuaFile(OPIUM_UI.BasePath .. "/core/sh_loader.lua")
end
include(OPIUM_UI.BasePath .. "/core/sh_loader.lua")

-- Load configuration first
OpiumUI_LoadDirectory(OPIUM_UI.BasePath .. "/config")

-- Load core utilities and theme
OpiumUI_LoadFile(OPIUM_UI.BasePath .. "/core/sv_resource_dl.lua")
OpiumUI_LoadFile(OPIUM_UI.BasePath .. "/core/cl_theme.lua")
OpiumUI_LoadFile(OPIUM_UI.BasePath .. "/core/cl_draw_helpers.lua")

-- Load languages
OpiumUI_LoadDirectory(OPIUM_UI.BasePath .. "/lang")

-- Load data management (PData) before modules
OpiumUI_LoadDirectory(OPIUM_UI.BasePath .. "/data")

-- Load UI base components before modules
OpiumUI_LoadDirectory(OPIUM_UI.BasePath .. "/ui")

-- Load all modular logic
OpiumUI_LoadDirectory(OPIUM_UI.BasePath .. "/modules")

-- Load hooks (F4 override, etc)
OpiumUI_LoadDirectory(OPIUM_UI.BasePath .. "/hooks")

-- Apply language from config after everything is loaded
if OPIUM_UI.Config and OPIUM_UI.Config.Language then
    OPIUM_UI:SetLanguage(OPIUM_UI.Config.Language)
end

MsgC(Color(138, 43, 226), "[Opium's UI] ", Color(255, 255, 255), "v" .. OPIUM_UI.Version .. " loaded successfully!\n")
