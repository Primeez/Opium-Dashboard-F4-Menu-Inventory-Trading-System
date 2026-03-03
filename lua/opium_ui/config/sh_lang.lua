--[[
    Opium's UI - Language System (i18n)
    Supports multiple languages with fallback to English
]]

OPIUM_UI.Languages = OPIUM_UI.Languages or {}
OPIUM_UI.CurrentLang = OPIUM_UI.CurrentLang or "fr"

--- Register a language table
-- @param langCode string - Language code (e.g. "en", "fr")
-- @param phrases table - Key-value pairs of translations
function OPIUM_UI:AddLanguage(langCode, phrases)
    self.Languages[langCode] = self.Languages[langCode] or {}
    for key, value in pairs(phrases) do
        self.Languages[langCode][key] = value
    end
end

--- Get a translated string
-- @param key string - The translation key
-- @param ... any - Format arguments (optional)
-- @return string - The translated string
function OPIUM_UI:Lang(key, ...)
    local lang = self.Languages[self.CurrentLang]
    local fallback = self.Languages["en"]

    local phrase = (lang and lang[key]) or (fallback and fallback[key]) or key

    if select("#", ...) > 0 then
        return string.format(phrase, ...)
    end

    return phrase
end

--- Set the current language
-- @param langCode string - Language code
function OPIUM_UI:SetLanguage(langCode)
    if self.Languages[langCode] then
        self.CurrentLang = langCode
        hook.Run("OpiumUI_LanguageChanged", langCode)
    else
        MsgC(Color(255, 100, 100), "[Opium's UI] ", Color(255, 255, 255), "Language '" .. langCode .. "' not found!\n")
    end
end




