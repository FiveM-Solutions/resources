if (GetResourceState('qbx_vehiclekeys') ~= "started") then return end

function GiveVehicleKeys(plate, veh)
    TriggerEvent("qb-vehiclekeys:client:AddKeys", plate)
end

