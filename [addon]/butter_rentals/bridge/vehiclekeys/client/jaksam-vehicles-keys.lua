if (GetResourceState('jaksam-vehicles-keys') ~= "started") then return end

function GiveVehicleKeys(plate, veh)
    TriggerServerEvent("vehicles_keys:selfGiveVehicleKeys", plate)
end

