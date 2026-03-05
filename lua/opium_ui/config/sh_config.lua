-- Maked by Primeez
-- dont forget if you are happy with the product, leave a 5 star review on GmodStore
-- If you have any questions, contact me on GmodStore.com
-- Enjoy the script!

-- Brief explanation:
-- This file configures the Opium's UI F4 Menu.
-- Modify the values below according to your server's needs.

OPIUM_UI.Config = {

    -- Language code (e.g., "en", "fr", "es", "nl")
    Language = "en",
    -- Key to open the menu
    OpenKey = KEY_F4,
    -- Default tab when the menu opens
    DefaultTab = "info",

    Branding = {
        -- Main title text
        Title = "OPIUM'S",
        -- Image URL for the logo (leave empty for text)
        LogoURL = "",
        -- Social links
        DiscordLink = "https://discord.gg/yourlink",
        SiteLink    = "https://yourwebsite.com",
        RulesLink   = "https://yourwebsite.com/rules",
    },

    Modules = {
        -- Enable or disable specific tabs
        Info      = true,
        Jobs      = true,
        Inventory = true,
        Gacha     = true,
        Character = true,
        Trade     = true,
    },

    HUD = {
        -- Enable the custom HUD
        Enabled = true,
        -- Side of the screen ("left" or "right")
        LeftSide = "left",
        -- Scale multiplier
        Scale = 1.0,
        -- Animated background effect
        ShowAnimatedBackground = true,
        -- Show job name in HUD
        ShowJob = true,
        -- Show salary in HUD
        ShowSalary = true,
        -- Show ammo details
        ShowAmmo = true,
    },

    Jobs = {
        -- Show salary in the job menu
        ShowSalary = true,
        -- Show player limits per job
        ShowMaxPlayers = true,
        -- Show category headers
        ShowCategories = true,
        -- Highlight current job
        HighlightCurrentJob = true,
        -- Search bar for jobs
        ShowSearchBar = true,
    },

    Inventory = {
        -- Total slots in the inventory
        SlotCount = 24,
        -- Grid columns
        Columns = 4,

        -- Weapons that cannot be stored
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

    Gacha = {
        -- Maximum cards a player can hold
        MaxCards = 20,
        -- Animation length in seconds
        AnimationDuration = 3,
        -- Glow effect on cards
        ShowRarityGlow = true,
        -- Ticket cost for 1 summon
        CostPerSummon = 1,
        -- Ticket cost for 10 summons
        CostPer10Summon = 10,
        -- Delay between summons
        SummonCooldown = 1,
        -- Drop probabilities
        Rates = {
            common       = 60,
            rare         = 25,
            epic         = 10,
            legend       = 0.9,
            transcendent = 0.12,
        },
        -- DarkRP cash received when selling cards
        CardSellPrices = {
            common       = 100,
            rare         = 500,
            epic         = 2000,
            legend       = 8000,
            transcendent = 50000,
        },
    },

    Tickets = {
        -- Name of the Gacha currency
        CurrencyName = "Talismans",
        -- Talismans for new players
        StartingAmount = 0,
        -- Give talismans over time
        PassiveEarning = false,
        -- Amount given over time
        PassiveAmount = 1,
        -- Time between passive rewards (in seconds)
        PassiveInterval = 300,
    },

    Character = {
        -- Allow model rotation
        AllowRotation = true,
        -- Field of view for the model
        CameraFOV = 60,
        -- Animated background for character
        ShowBackground = true,
    },

    Trade = {
        -- Max distance to trade (0 to disable)
        MaxDistance = 300,
        -- Request expiration time
        RequestTimeout = 30,
        -- Allow card trading
        AllowCardTrade = true,
        -- Allow weapon trading
        AllowItemTrade = true,
        -- Max weapons per trade side
        MaxItemsPerSide = 5,
        -- Max cards per trade side
        MaxCardsPerSide = 5,
    },

    Admin = {
        -- Required rank ("superadmin", "admin", "moderator")
        AccessLevel = "superadmin",
        -- Show admin button in settings
        ShowInSettings = true,
        -- Admin perms for inventory
        CanManageInventory = true,
        -- Admin perms for gacha cards
        CanManageCards = true,
        -- Admin perms for tickets (talismans)
        CanManageTickets = true,
        -- Admin perms for jobs
        CanChangeJobs = true,
        -- Admin perms to edit this config in-game
        CanEditConfig = true,
    },

    Sounds = {
        -- Sound when a button is clicked
        ButtonClick = "button_click_opium.wav",
        -- Sound on hover (empty to disable)
        ButtonHover = "",
        -- Sound on menu open
        MenuOpen = "",
        -- Sound on menu close
        MenuClose = "",
        -- Sound when rolling gacha
        GachaRoll = "",
    },

    Shop = {
        -- Show standard DarkRP shop categories
        ShowEntities  = true,
        ShowWeapons   = true,
        ShowAmmo      = true,
        ShowShipments = true,
        ShowVehicles  = false,

        -- Add your own items here
        CustomItems = {
        },
    },

}

if SERVER and OPIUM_UI and OPIUM_UI.ReloadGlobalConfig then
    OPIUM_UI:ReloadGlobalConfig()
end
