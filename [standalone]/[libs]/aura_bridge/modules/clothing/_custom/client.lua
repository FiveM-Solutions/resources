---@diagnostic disable: duplicate-set-field
Clothing = Clothing or {}

--- Trigger your clothing system's menu for the current player.
function Clothing.OpenMenu()
    -- Replace with the client event or export your resource uses
    -- to open the character customization screen.
end

--- Return the resource name that will be checked via GetResourceState.
---@return string
Clothing.GetResourceName = function()
    return 'custom'
end

Bridge.RegisterModule("Clothing", Clothing)
