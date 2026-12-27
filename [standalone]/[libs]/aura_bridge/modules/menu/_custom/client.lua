---@diagnostic disable: duplicate-set-field
local resourceName = "custom"
if GetResourceState(resourceName) == 'missing' then return end

Menus = Menus or {}

--- Open a context menu.
---@param id string
---@param data table
---@param useQBinput boolean|nil
---@return table
function OpenMenu(id, data, useQBinput)
    return data
end

--- Resource name of the menu handler being bridged.
---@return string
GetMenuResourceName = function()
    return resourceName
end

Bridge.RegisterModule("Menu", Menus)
