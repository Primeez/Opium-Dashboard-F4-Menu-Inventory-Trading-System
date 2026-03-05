OPIUM_UI = OPIUM_UI or {}
OPIUM_UI.Version = "1.0.0"
OPIUM_UI.Author = "Opium's"
OPIUM_UI.BasePath = "opium_ui"

if SERVER then
    AddCSLuaFile(OPIUM_UI.BasePath .. "/core/sh_loader.lua")
end
include(OPIUM_UI.BasePath .. "/core/sh_loader.lua")

OpiumUI_LoadDirectory(OPIUM_UI.BasePath .. "/config")

OpiumUI_LoadFile(OPIUM_UI.BasePath .. "/core/sv_resource_dl.lua")
OpiumUI_LoadFile(OPIUM_UI.BasePath .. "/core/cl_theme.lua")
OpiumUI_LoadFile(OPIUM_UI.BasePath .. "/core/cl_draw_helpers.lua")

OpiumUI_LoadDirectory(OPIUM_UI.BasePath .. "/lang")

OpiumUI_LoadDirectory(OPIUM_UI.BasePath .. "/data")

OpiumUI_LoadDirectory(OPIUM_UI.BasePath .. "/ui")

OpiumUI_LoadDirectory(OPIUM_UI.BasePath .. "/modules")

OpiumUI_LoadDirectory(OPIUM_UI.BasePath .. "/hooks")

if OPIUM_UI.Config and OPIUM_UI.Config.Language then
    OPIUM_UI:SetLanguage(OPIUM_UI.Config.Language)
end

MsgC(Color(138, 43, 226), "[Opium's UI] ", Color(255, 255, 255), "v" .. OPIUM_UI.Version .. " loaded successfully!\n")
