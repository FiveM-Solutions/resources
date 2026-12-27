Locale = {}

--- A translation in Config.Lang (English when missing), formatted like string.format
function _L(key, ...)
    local text = (Locale[Config.Lang] or {})[key] or (Locale.en or {})[key] or key
    if select("#", ...) > 0 then
        text = text:format(...)
    end
    return text
end

--- The whole table for the app's page: the phone's language when there is one, else Config.Lang
function LocaleTable(lang)
    lang = type(lang) == "string" and lang:sub(1, 2):lower() or nil
    return Locale[lang] or Locale[Config.Lang] or Locale.en or {}
end
