if (GetResourceState('qb-vehiclekeys') ~= "started") then return end

function GiveVehicleKeys(plate, veh)
    TriggerEvent("vehiclekeys:client:SetOwner", plate)
end

