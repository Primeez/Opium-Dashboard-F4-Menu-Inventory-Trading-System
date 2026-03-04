--[[
    Opium's UI - Configuration
    Edit this file to customize the addon for your server!
    
    ⚠️ DO NOT rename or move this file.
]]

OPIUM_UI.Config = {

    -------------------------------------------------
    -- GENERAL
    -------------------------------------------------

    -- Language: "en" (English) or "fr" (Français)
    Language = "fr",

    -- Key to open the menu (overrides DarkRP F4)
    -- See: https://wiki.facepunch.com/gmod/Enums/KEY
    OpenKey = KEY_F4,

    -------------------------------------------------
    -- BRANDING
    -------------------------------------------------
    Branding = {
        -- Main title text shown in the top left navbar
        Title = "OPIUM'S",
        
        -- If a valid image URL is provided (e.g. Imgur .png), it will replace the text title
        LogoURL = "",

        -- Social links used by the buttons at the bottom of the navigation bar
        DiscordLink = "https://discord.gg/yourlink",
        SiteLink = "https://yourwebsite.com",
        RulesLink = "https://yourwebsite.com/rules",
    },

    -------------------------------------------------
    -- MODULES (enable/disable)
    -------------------------------------------------

    Modules = {
        Info      = true,   -- Catégorie Informations (tab par défaut)
        Jobs      = true,   -- Catégorie Métiers
        Inventory = true,   -- Catégorie Inventaire
        Gacha     = true,   -- Catégorie Tirage
        Character = true,   -- Catégorie Personnage
        Trade     = true,   -- Module d'échange sécurisé
    },

    -------------------------------------------------
    -- THEME OVERRIDES
    -- Uncomment and modify to override default colors
    -------------------------------------------------

    -- Theme = {
    --     Primary    = Color(88, 28, 135),     -- Violet sombre
    --     Secondary  = Color(30, 10, 60),       -- Violet très foncé
    --     Accent     = Color(139, 92, 246),      -- Violet clair
    --     AccentGold = Color(234, 179, 8),       -- Or
    --     Background = Color(10, 5, 20),          -- Fond
    --     Surface    = Color(20, 10, 40, 230),    -- Panneaux
    --     Text       = Color(255, 255, 255),      -- Texte principal
    --     TextDim    = Color(180, 170, 200),      -- Texte secondaire
    --     Success    = Color(34, 197, 94),         -- Vert
    --     Danger     = Color(239, 68, 68),         -- Rouge
    --     Warning    = Color(234, 179, 8),         -- Jaune
    -- },

    -------------------------------------------------
    -- JOBS MODULE
    -------------------------------------------------

    Jobs = {
        -- Show job salary in the card
        ShowSalary = true,

        -- Show max players for each job
        ShowMaxPlayers = true,

        -- Show job category headers
        ShowCategories = true,
    },

    -------------------------------------------------
    -- INVENTORY MODULE
    -------------------------------------------------

    Inventory = {
        -- Number of slots in the inventory grid
        SlotCount = 24,

        -- Number of columns in the grid
        Columns = 6,

        -- Weapons that cannot be stored in the inventory
        BlacklistedWeapons = {
            "weapon_physgun",
            "weapon_physcannon",
            "gmod_tool",
            "keys",
            "pocket",
            "crosshair",
            "keypad_cracker",
            "door_ram",
            "med_kit",
            "weaponchecker",
            "arrest_stick",
            "unarrest_stick",
            "stunstick",
            "weapon_keypadchecker",
            "gmod_camera",
            "weapon_hpwr_stick",
        },
    },

    -------------------------------------------------
    -- GACHA MODULE
    -------------------------------------------------

    Gacha = {
        -- Animation duration in seconds
        AnimationDuration = 3,

        -- Show rarity glow effect
        ShowRarityGlow = true,

        -- Prix de vente des cartes gacha (argent DarkRP reçu)
        -- Configurer combien d'argent un joueur reçoit en vendant une carte de chaque rareté
        CardSellPrices = {
            common       = 100,
            rare         = 500,
            epic         = 2000,
            legend       = 8000,
            transcendent = 50000,
        },
    },

    -------------------------------------------------
    -- CHARACTER MODULE
    -------------------------------------------------

    Character = {
        -- Allow model rotation with mouse
        AllowRotation = true,

        -- Default camera FOV for the character viewer
        CameraFOV = 60,
    },

    -------------------------------------------------
    -- SHOP MODULE (DarkRP F4 Shop)
    -- Configure which DarkRP categories appear in the shop
    -- and add custom items if needed.
    -------------------------------------------------

    Shop = {
        -- Which DarkRP categories to show in the shop
        -- Set to false to hide a category
        ShowEntities = true,    -- DarkRP entities (money printers, etc.)
        ShowWeapons  = true,    -- DarkRP weapons
        ShowAmmo     = true,    -- DarkRP ammo
        ShowShipments = true,   -- DarkRP shipments
        ShowVehicles  = false,  -- DarkRP vehicles

        -- Custom items (added to a "Custom" category)
        -- Each item needs: name, price, model (optional), command
        -- The 'command' is a DarkRP buy command or custom console command
        CustomItems = {
            -- Example:
            -- { name = "AK-47", price = 5000, model = "models/weapons/w_rif_ak47.mdl", command = "buy ak47" },
        },
    },
    
    -- ═══════════════════════════════════
    -- GACHA SYSTEM
    -- ═══════════════════════════════════
    Gacha = {
        -- Rates (Weights) for drops
        -- To calculate the percentage, the formula is (Weight / TotalWeight) * 100
        -- Example: (60 / 100) = 60%, (1 / 100) = 1%
        Rates = {
            common       = 60,
            rare         = 25,
            epic         = 10,
            legend       = 0.9,
            transcendent = 0.12
        },
        
        -- Sell prices for cards in the inventory
        CardSellPrices = {
            common       = 100, 
            rare         = 500, 
            epic         = 2000, 
            legend       = 8000, 
            transcendent = 50000
        }
    }
}

-- Prevent data loss when this file is auto-refreshed or re-executed
if SERVER and OPIUM_UI and OPIUM_UI.ReloadGlobalConfig then
    OPIUM_UI:ReloadGlobalConfig()
end




