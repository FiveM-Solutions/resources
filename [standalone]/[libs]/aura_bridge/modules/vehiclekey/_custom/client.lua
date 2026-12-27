---@diagnostic disable: duplicate-set-field
local resourceName = "custom"
if GetResourceState(resourceName) == 'missing' then return end

VehicleKey = VehicleKey or {}

--- Grant the player keys for a vehicle.
---@param vehicle number The vehicle entity handle.
---@param plate string|nil The plate of the vehicle.
---@return nil
VehicleKey.GiveKeys = function(vehicle, plate)
end

--- Revoke the player keys for a vehicle.
---@param vehicle number The vehicle entity handle.
---@param plate string|nil The plate of the vehicle.
---@return nil
VehicleKey.RemoveKeys = function(vehicle, plate)
end

--- Resource name of the vehicle key handler being bridged.
---@return string
VehicleKey.GetResourceName = function()
    return resourceName
end

Bridge.RegisterModule("VehicleKey", VehicleKey)

return VehicleKey
