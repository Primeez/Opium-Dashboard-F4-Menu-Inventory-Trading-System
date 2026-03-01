--[[
    Opium's UI - Theme System (Jujutsu Kaisen)
    Colors, fonts, and drawing helpers
]]

OPIUM_UI.Theme = {}

local T = OPIUM_UI.Theme

-------------------------------------------------
-- COLOR PALETTE — Themes Supported
-------------------------------------------------

CreateClientConVar("opium_theme", "default", true, false, "Thème visuel de l'interface (default, tokyopop)")

OPIUM_UI.Themes = {
    -- Thème classique Jujutsu Kaisen (Violet/Or)
    ["default"] = {
        Primary       = Color(88, 28, 135),
        Secondary     = Color(30, 10, 60),
        Accent        = Color(139, 92, 246),
        AccentGold    = Color(234, 179, 8),
        Background    = Color(10, 5, 20, 245),
        Surface       = Color(20, 10, 40, 230),
        SurfaceLight  = Color(40, 20, 70, 200),
        Text          = Color(255, 255, 255),
        TextDim       = Color(180, 170, 200),
        Success       = Color(34, 197, 94),
        Danger        = Color(239, 68, 68),
        Warning       = Color(234, 179, 8),
        Border        = Color(139, 92, 246, 60),
        Shadow        = Color(0, 0, 0, 120)
    },
    
    -- Thème inspiré de l'image (Masterclass Tokyo Pop Art)
    ["tokyopop"] = {
        Primary       = Color(29, 78, 216),        -- Bleu fort (Gojo/Megumi)
        Secondary     = Color(15, 23, 42),         -- Bleu très très sombre (Gojo Jacket)
        Accent        = Color(225, 29, 72),        -- Rouge vif (Nobara/Itadori)
        AccentGold    = Color(249, 115, 22),       -- Orange vibrant (Background style comic)
        Background    = Color(9, 9, 11, 245),      -- Fond quasi noir
        Surface       = Color(29, 30, 38, 240),    -- Gris/Bleuté sombre
        SurfaceLight  = Color(45, 50, 65, 220),    -- Hover panels
        Text          = Color(250, 250, 250),      -- Blanc pur
        TextDim       = Color(156, 163, 175),      -- Gris clair
        Success       = Color(16, 185, 129),       -- Vert vibrant (Megumi Background)
        Danger        = Color(220, 38, 38),        -- Rouge d'erreur (Nobara Background)
        Warning       = Color(245, 158, 11),       -- Jaune-Orange 
        Border        = Color(225, 29, 72, 80),    -- Bordure rouge semi-transparente
        Shadow        = Color(0, 0, 0, 150)        -- Ombre un peu plus marquée
    }
}

local function ApplyColors(themeId)
    local override = OPIUM_UI.Config and OPIUM_UI.Config.Theme
    if not themeId then themeId = GetConVar("opium_theme"):GetString() end
    
    local theme = OPIUM_UI.Themes[themeId] or OPIUM_UI.Themes["default"]

    T.Primary       = (override and override.Primary)    or theme.Primary
    T.Secondary     = (override and override.Secondary)  or theme.Secondary
    T.Accent        = (override and override.Accent)     or theme.Accent
    T.AccentGold    = (override and override.AccentGold) or theme.AccentGold
    T.Background    = (override and override.Background) or theme.Background
    T.Surface       = (override and override.Surface)    or theme.Surface
    T.SurfaceLight  = theme.SurfaceLight
    T.Text          = (override and override.Text)       or theme.Text
    T.TextDim       = (override and override.TextDim)    or theme.TextDim
    T.Success       = (override and override.Success)    or theme.Success
    T.Danger        = (override and override.Danger)     or theme.Danger
    T.Warning       = (override and override.Warning)    or theme.Warning
    T.Border        = theme.Border
    T.Shadow        = theme.Shadow
end

hook.Add("InitPostEntity", "OpiumUI_ApplyTheme", function() ApplyColors() end)
ApplyColors()

cvars.AddChangeCallback("opium_theme", function(convar_name, value_old, value_new)
    ApplyColors(value_new)
end, "OpiumUI_ThemeWatcher")

-------------------------------------------------
-- FONTS (Dynamic system with selector support)
-------------------------------------------------

-- Font file is registered in sv_resource_dl.lua

-- ConVar for font selection (persisted across sessions)
CreateClientConVar("opium_font", "Jujutsu Kaisen", true, false, "Police d'écriture de l'addon")

-- Font catalog: only default JJK and one modern alternative
OPIUM_UI.FontCatalog = {
    { id = "Jujutsu Kaisen", name = "Jujutsu Kaisen (Défaut)", desc = "Police thématique JJK — utilisée partout" },
    { id = "Poppins",        name = "Poppins (Moderne)",        desc = "Géométrique, clean et professionnel" },
}

-- All font definitions — registered with the active font family
local allFontDefs = {
    -- Title / UI fonts
    { name = "OpiumUI_Title",      size = 58, weight = 800 },
    { name = "OpiumUI_Domain",     size = 42, weight = 800 },
    { name = "OpiumUI_Header",     size = 34, weight = 700 },
    { name = "OpiumUI_SubHeader",  size = 28, weight = 600 },
    { name = "OpiumUI_Body",       size = 26, weight = 500 },
    { name = "OpiumUI_Button",     size = 19, weight = 600 },
    -- Detail / small fonts
    { name = "OpiumUI_StandardHeader",    size = 34, weight = 700 },
    { name = "OpiumUI_StandardSubHeader", size = 24, weight = 600 },
    { name = "OpiumUI_StandardBody",      size = 18, weight = 500 },
    { name = "OpiumUI_Small",      size = 22, weight = 500 },
    { name = "OpiumUI_Tag",        size = 14, weight = 700 },
}

--- Register (or re-register) ALL fonts with the selected font family
function OPIUM_UI.RegisterFonts(fontFamily)
    fontFamily = fontFamily or "Jujutsu Kaisen"
    
    OPIUM_UI.ActiveFont = fontFamily
    
    for _, f in ipairs(allFontDefs) do
        surface.CreateFont(f.name, {
            font      = fontFamily,
            size      = f.size,
            weight    = f.weight,
            antialias = true,
            extended  = true,
        })
    end
end

-- Initial registration from ConVar
local function InitFonts()
    local selectedFont = GetConVar("opium_font"):GetString()
    OPIUM_UI.RegisterFonts(selectedFont)
end

InitFonts()

-- Re-register fonts when the ConVar changes
cvars.AddChangeCallback("opium_font", function(_, _, newVal)
    OPIUM_UI.RegisterFonts(newVal)
end, "OpiumUI_FontWatcher")

-------------------------------------------------
-- DRAWING HELPERS
-------------------------------------------------

--- Draw a rounded rectangle with optional border
function T:DrawPanel(x, y, w, h, radius, bgColor, borderColor)
    radius = radius or 8
    bgColor = bgColor or self.Surface

    draw.RoundedBox(radius, x, y, w, h, bgColor)

    if borderColor then
        surface.SetDrawColor(borderColor)
        surface.DrawOutlinedRect(x, y, w, h, 1)
    end
end

--- Draw text with shadow
function T:DrawTextShadow(text, font, x, y, color, alignX, alignY, shadowDist)
    shadowDist = shadowDist or 1
    draw.SimpleText(text, font, x + shadowDist, y + shadowDist, self.Shadow, alignX, alignY)
    draw.SimpleText(text, font, x, y, color, alignX, alignY)
end

--- Get a color with modified alpha
function T:ColorAlpha(color, alpha)
    return Color(color.r, color.g, color.b, alpha)
end

--- Lerp between two colors
function T:LerpColor(frac, from, to)
    return Color(
        Lerp(frac, from.r, to.r),
        Lerp(frac, from.g, to.g),
        Lerp(frac, from.b, to.b),
        Lerp(frac, from.a or 255, to.a or 255)
    )
end
