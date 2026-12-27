---@diagnostic disable: duplicate-set-field
local resourceName = "custom"
if GetResourceState(resourceName) == 'missing' then return end
Fuel = Fuel or {}

--- Returns the name of the active fuel resource.
---@return string
Fuel.GetResourceName = function()
    return resourceName
end

--- Returns the current fuel level of a vehicle.
---@param vehicle number The vehicle entity handle.
---@return number The vehicle fuel level.
Fuel.GetFuel = function(vehicle)
    if not DoesEntityExist(vehicle) then return 0.0 end
    return 0.0
end

--- Sets the fuel level of a vehicle.
---@param vehicle number The vehicle entity handle.
---@param fuel number The fuel level to assign.
---@return nil
Fuel.SetFuel = function(vehicle, fuel)
    if not DoesEntityExist(vehicle) then return end
end

Bridge.RegisterModule("Fuel", Fuel)

return Fuel
