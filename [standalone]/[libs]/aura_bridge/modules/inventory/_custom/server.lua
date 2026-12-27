---@diagnostic disable: duplicate-set-field
if GetResourceState('custom') == 'missing' then return end
Inventory = Inventory or {}
Inventory.Stashes = Inventory.Stashes or {}

--- Resource name of the inventory handler being bridged.
---@return string
Inventory.GetResourceName = function()
    return "custom"
end

--- Add an item to the player's inventory.
---@param src number
---@param item string
---@param count number
---@param slot number|nil
---@param metadata table|nil
---@return boolean
Inventory.AddItem = function(src, item, count, slot, metadata)
    return false
end

--- Remove an item from the player's inventory.
---@param src number
---@param item string
---@param count number
---@param slot number|nil
---@param metadata table|nil
---@return boolean
Inventory.RemoveItem = function(src, item, count, slot, metadata)
    return false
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

--- Server-side item count for a player.
---@param src number
---@param item string
---@param metadata table|nil
---@return number
Inventory.GetItemCount = function(src, item, metadata)
    return 0
end

--- Full inventory for the player.
---@param src number
---@return table
Inventory.GetPlayerInventory = function(src)
    return {}
end

--- Item data at a specific inventory slot.
---@param src number
---@param slot number
---@return table
Inventory.GetItemBySlot = function(src, slot)
    return {}
end

--- Set metadata on a specific inventory item.
---@param src number
---@param item string
---@param slot number
---@param metadata table
---@return nil
Inventory.SetMetadata = function(src, item, slot, metadata)
end

--- Register a stash that can be opened later.
---@param id number|string
---@param label string
---@param slots number
---@param weight number
---@param owner string|nil
---@param groups table|nil
---@param coords table|nil
---@return boolean
---@return string|number
Inventory.RegisterStash = function(id, label, slots, weight, owner, groups, coords)
    return true, id
end

--- Open a stash for the given player.
---@param src number
---@param _type string
---@param id string
---@return nil
Inventory.OpenStash = function(src, _type, id)
end

--- Add items directly into a stash.
---@param id string
---@param items table
---@return boolean
Inventory.AddStashItems = function(id, items)
    return false
end

--- Wipe all items from a stash.
---@param id string
---@param _type string|nil
---@return boolean
Inventory.ClearStash = function(id, _type)
    return true
end

--- Whether the player can carry the given item and count.
---@param src number
---@param item string
---@param count number
---@return boolean
Inventory.CanCarryItem = function(src, item, count)
    return false
end

--- Update the plate on vehicle storage (trunk / glovebox).
---@param oldplate string
---@param newplate string
---@return boolean
Inventory.UpdatePlate = function(oldplate, newplate)
    return true
end

--- Add items into a vehicle trunk stash.
---@param identifier string
---@param items table
---@return boolean
Inventory.AddTrunkItems = function(identifier, items)
    return false
end

--- Open a shop for the given player.
---@param src number
---@param shopTitle string
---@return nil
Inventory.OpenShop = function(src, shopTitle)
end

--- Register a shop with the given inventory and coords.
---@param shopTitle string
---@param inventory table
---@param shopCoords table|nil
---@param shopGroups table|nil
---@return boolean
Inventory.RegisterShop = function(shopTitle, inventory, shopCoords, shopGroups)
    return true
end

--- Open another player's inventory for the given player.
---@param src number
---@param target number
---@return nil
Inventory.OpenPlayerInventory = function(src, target)
end

Bridge.RegisterModule("Inventory", Inventory)

return Inventory
