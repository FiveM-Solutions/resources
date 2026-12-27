---@diagnostic disable: duplicate-set-field
TextUI = TextUI or {}
local resourceName = "custom"
if GetResourceState(resourceName) == 'missing' then return end

--- Display a text prompt on the player's screen.
---@param message string
---@param position string
---@return nil
TextUI.Show = function(message, position)
end

--- Resource name of the text UI handler being bridged.
---@return string
TextUI.GetResourceName = function()
    return resourceName
end

--- Remove the current text prompt from the screen.
---@return nil
TextUI.Hide = function()
end

Bridge.RegisterModule("TextUI", TextUI)

return TextUI
