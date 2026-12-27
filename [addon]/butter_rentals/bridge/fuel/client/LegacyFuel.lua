if (GetResourceState('lc_fuel') ~= "started") then return end

function SetVehicleFuel(vehicle, fuel)
    if not DoesEntityExist(vehicle) then return false end
    exports['lc_fuel']:SetFuel(vehicle, fuel)
end
