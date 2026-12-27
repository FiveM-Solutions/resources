---@diagnostic disable: duplicate-set-field
if GetResourceState('custom') == 'missing' then return end
Weather = Weather or {}

--- Enable or disable the player's weather and time synchronisation.
---@param toggle boolean
---@return nil
Weather.ToggleSync = function(toggle)
end

--- Resource name of the weather sync handler being bridged.
---@return string
Weather.GetResourceName = function()
    return "custom"
end

Bridge.RegisterModule("Weather", Weather)

return Weather
