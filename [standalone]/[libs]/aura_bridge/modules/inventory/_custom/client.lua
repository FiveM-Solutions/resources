---@diagnostic disable: duplicate-set-field
if GetResourceState('custom') == 'missing' then return end
Inventory = Inventory or {}

--- Resource name of the inventory handler being bridged.
---@return string
Inventory.GetResourceName = function()
    return "custom"
end

--- Normalised item info: { name, label, stack, weight, description, image }.
---@param item string
---@return table
Inventory.GetItemInfo = function(item)
    return {}
end

--- Every item registered in the inventory.
---@return table
Inventory.Items = function()
    return {}
end

--- Whether the player currently holds the given item.
---@param item string
---@param requiredCount number|nil
---@return boolean
Inventory.HasItem = function(item, requiredCount)
    return false
end

--- How many of a specific item the player is carrying.
---@param item string
---@return number
Inventory.GetItemCount = function(item)
    return 0
end

--- Image path for the given item, falls back to a placeholder.
---@param item string
---@return string
Inventory.GetImagePath = function(item)
    return ""
end

--- Full local inventory in the bridge-expected shape.
---@return table
Inventory.GetPlayerInventory = function()
    return {}
end

Bridge.RegisterModule("Inventory", Inventory)

return Inventory
