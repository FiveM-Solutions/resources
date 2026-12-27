---@diagnostic disable: duplicate-set-field
Framework = Framework or {}

--- Return a readable name for the framework resource.
---@return string
Framework.GetFrameworkName = function()
    return 'custom'
end

--- The exact resource name used in GetResourceState checks.
---@return string
Framework.GetResourceName = function()
    return 'custom'
end

--- Whether the given player has admin permissions in the framework.
---@param src number
---@return boolean
Framework.IsFrameworkAdmin = function(src)
    return false
end

--- The framework's internal player object for a server ID.
---@param src number
---@return table|nil
Framework.GetPlayer = function(src)
    return nil
end

--- Resolve the citizen / license identifier for a player.
---@param src number
---@return string|nil
Framework.GetPlayerIdentifier = function(src)
    return nil
end

--- First and last name resolved server-side.
---@param src number
---@return string|nil, string|nil
Framework.GetPlayerName = function(src)
    return nil, nil
end

--- Character's date of birth on the server.
---@param src number
---@return string|nil
Framework.GetPlayerDob = function(src)
    return nil
end

--- Every job the framework has registered.
---@return table
Framework.GetJobs = function()
    return {}
end

--- All currently connected player server IDs.
---@return table
Framework.GetPlayers = function()
    return {}
end

--- Every player source whose job matches the given name.
---@param job string
---@return table
Framework.GetPlayersByJob = function(job)
    return {}
end

--- Write an arbitrary metadata key on the player.
---@param src number
---@param key string
---@param value any
---@return boolean
Framework.SetPlayerMetadata = function(src, key, value)
    return false
end

--- Read a metadata value server-side.
---@param src number
---@param key string
---@return any
Framework.GetPlayerMetadata = function(src, key)
    return nil
end

--- Deposit funds into one of the player's accounts.
---@param src number
---@param accountType string
---@param amount number
---@return boolean
Framework.AddAccountBalance = function(src, accountType, amount)
    return false
end

--- Withdraw funds — should refuse when the balance is too low.
---@param src number
---@param accountType string
---@param amount number
---@return boolean
Framework.RemoveAccountBalance = function(src, accountType, amount)
    return false
end

--- Current balance of the given account type.
---@param src number
---@param accountType string
---@return number
Framework.GetAccountBalance = function(src, accountType)
    return 0
end

--- Add an item to the player's inventory.
---@param src number
---@param item string
---@param count number
---@return boolean
Framework.AddItem = function(src, item, count)
    return false
end

--- Remove an item from the player's inventory.
---@param src number
---@param item string
---@param count number
---@return boolean
Framework.RemoveItem = function(src, item, count)
    return false
end

--- Server-side item existence check.
---@param src number
---@param item string
---@return boolean
Framework.HasItem = function(src, item)
    return false
end

--- Server-side item count.
---@param src number
---@param item string
---@return number
Framework.GetItemCount = function(src, item)
    return 0
end

--- Matching items (with optional metadata filter) from the inventory.
---@param src number
---@param item string
---@param metadata table|nil
---@return table
Framework.GetItem = function(src, item, metadata)
    return {}
end

--- Normalised item info: { name, label, stack, weight, description, image }.
---@param item string
---@return table
Framework.GetItemInfo = function(item)
    return {}
end

--- Full inventory for the player.
---@param src number
---@return table
Framework.GetPlayerInventory = function(src)
    return {}
end

--- Item data at a specific inventory slot.
---@param src number
---@param slot number
---@return table|nil
Framework.GetItemBySlot = function(src, slot)
    return nil
end

--- Set metadata on a specific inventory item.
---@param src number
---@param item string
---@param slot number
---@param metadata table
---@return boolean
Framework.SetMetadata = function(src, item, slot, metadata)
    return false
end

--- Bring a dead player back to life.
---@param src number
---@return boolean
Framework.RevivePlayer = function(src)
    return false
end

--- Dead status checked server-side.
---@param src number
---@return boolean
Framework.IsPlayerDead = function(src)
    return false
end

--- Toggle the player's duty state.
---@param src number
---@param status boolean
---@return boolean
Framework.SetPlayerDuty = function(src, status)
    return false
end

--- Assign a new job and grade to the player.
---@param src number
---@param jobName string
---@param grade string
Framework.SetPlayerJob = function(src, jobName, grade)
end

--- Increase hunger by the given value.
---@param src number
---@param value number
---@return number|nil
Framework.AddHunger = function(src, value)
    return nil
end

--- Increase thirst by the given value.
---@param src number
---@param value number
---@return number|nil
Framework.AddThirst = function(src, value)
    return nil
end

--- Server-side hunger percentage (0–100).
---@param src number
---@return number
Framework.GetHunger = function(src)
    return 0
end

--- Server-side thirst percentage (0–100).
---@param src number
---@return number
Framework.GetThirst = function(src)
    return 0
end

--- Register a usable item with a callback.
---@param itemName string
---@param cb function
Framework.RegisterUsableItem = function(itemName, cb)
end

--- Retrieve all vehicles owned by the player.
---@param src number
---@return table
Framework.GetOwnedVehicles = function(src)
    return {}
end

Bridge.RegisterModule("Framework", Framework)

return Framework
