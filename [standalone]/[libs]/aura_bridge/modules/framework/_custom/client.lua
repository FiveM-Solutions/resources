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

--- Whether the local player has finished loading into the server.
---@return boolean
Framework.IsPlayerLoaded = function()
    return false
end

--- The raw player data blob from your framework's client-side API.
--- Used internally by many other functions — keep it accurate.
---@return table
Framework.GetPlayerData = function()
    return {}
end

--- Every job registered in the framework.
---@return table
Framework.GetJobs = function()
    return {}
end

--- The character's date of birth.
---@return string
Framework.GetPlayerDob = function()
    return ''
end

--- Pull a single metadata value from the player's state.
---@param key string
---@return any
Framework.GetPlayerMetaData = function(key)
    return nil
end

--- Push a notification to the player's screen.
---@param message string
---@param type string
---@param time number
Framework.Notify = function(message, type, time)
end

--- Display an on-screen text prompt.
---@param message string
---@param position string
Framework.Show = function(message, position)
end

--- Dismiss the current text prompt.
Framework.Hide = function()
end

--- Unique citizen / license identifier for the local player.
---@return string
Framework.GetPlayerIdentifier = function()
    return ''
end

--- First and last name of the local character.
---@return string, string
Framework.GetPlayerName = function()
    return '', ''
end

--- Standardised job info table for the local player.
---@return table { jobName, jobLabel, gradeName, gradeLabel, gradeRank, boss, onDuty }
Framework.GetPlayerJobData = function()
    return {}
end

--- Hunger level (0–100).
---@return number
Framework.GetHunger = function()
    return 0
end

--- Thirst level (0–100).
---@return number
Framework.GetThirst = function()
    return 0
end

--- Whether the character is currently dead or incapacitated.
---@return boolean
Framework.IsPlayerDead = function()
    return false
end

--- Check whether the player's inventory holds the given item.
---@param item string
---@param requiredCount number|nil
---@return boolean
Framework.HasItem = function(item, requiredCount)
    return false
end

--- How many of a specific item the player is carrying.
---@param item string
---@return number
Framework.GetItemCount = function(item)
    return 0
end

--- Normalised item info: { name, label, stack, weight, description, image }.
---@param item string
---@return table
Framework.GetItemInfo = function(item)
    return {}
end

--- Full local inventory in the bridge-expected shape.
---@return table
Framework.GetPlayerInventory = function()
    return {}
end

--- Balance of a specific money account ('cash', 'bank', etc.).
---@param accountType string
---@return number
Framework.GetAccountBalance = function(accountType)
    return 0
end

--- Vehicle properties table for the given entity.
---@param vehicle number
---@return table
Framework.GetVehicleProperties = function(vehicle)
    return {}
end

--- Apply a properties table to a vehicle entity.
---@param vehicle number
---@param properties table
---@return boolean
Framework.SetVehicleProperties = function(vehicle, properties)
    return false
end

Bridge.RegisterModule("Framework", Framework)

return Framework
