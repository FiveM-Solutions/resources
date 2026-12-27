if (GetResourceState('Renewed-Vehiclekeys') ~= "started") then return end

function GiveVehicleKeys(plate, veh)
    exports["Renewed-Vehiclekeys"]:addKey(plate)
end

