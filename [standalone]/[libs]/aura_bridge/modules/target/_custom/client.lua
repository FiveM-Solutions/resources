---@diagnostic disable: duplicate-set-field
local resourceName = "custom"
if GetResourceState(resourceName) == 'missing' then return end

Target = Target or {}

--- Resource name of the targeting system being bridged.
---@return string
Target.GetResourceName = function()
    return resourceName
end

--- Normalise options for the underlying target system.
---@param options table
---@return table
Target.FixOptions = function(options)
    return options
end

--- Enable or disable the targeting system entirely.
---@param bool boolean
Target.DisableTargeting = function(bool)
end

--- Add target options to all players.
---@param options table
Target.AddGlobalPlayer = function(options)
end

--- Remove target options from all players.
Target.RemoveGlobalPlayer = function()
end

--- Add target options to all peds.
---@param options table
Target.AddGlobalPed = function(options)
end

--- Remove target options from all peds.
---@param options table
Target.RemoveGlobalPed = function(options)
end

--- Add target options to all vehicles.
---@param options table
Target.AddGlobalVehicle = function(options)
end

--- Remove target options from all vehicles.
---@param options table
Target.RemoveGlobalVehicle = function(options)
end

--- Attach target options to local (non-networked) entities.
---@param entities number|table
---@param options table
Target.AddLocalEntity = function(entities, options)
end

--- Remove target options from local entities.
---@param entities table
---@param optionNames string|table|nil
Target.RemoveLocalEntity = function(entities, optionNames)
end

--- Attach target options to networked entities.
---@param netids table|number
---@param options table
Target.AddNetworkedEntity = function(netids, options)
end

--- Remove target options from networked entities.
---@param netids table|number
---@param optionNames string
Target.RemoveNetworkedEntity = function(netids, optionNames)
end

--- Add target options to specific vehicle/ped models.
---@param models number|table
---@param options table
Target.AddModel = function(models, options)
end

--- Remove target options from specific models.
---@param model number
Target.RemoveModel = function(model)
end

--- Create a box-shaped target zone.
---@param name string
---@param coords table
---@param size table
---@param heading number
---@param options table
---@param debug boolean|nil
---@return any
Target.AddBoxZone = function(name, coords, size, heading, options, debug)
    return nil
end

--- Create a sphere-shaped target zone.
---@param name string
---@param coords table
---@param radius number
---@param options table
---@param debug boolean|nil
---@return any
Target.AddSphereZone = function(name, coords, radius, options, debug)
    return nil
end

--- Remove a target zone by name.
---@param name string
Target.RemoveZone = function(name)
end

Bridge.RegisterModule("Target", Target)

return Target
