if (GetResourceState('okokGarage') ~= "started") then return end

function GiveVehicleKeys(plate, veh)
    TriggerServerEvent("okokGarage:GiveKeys", plate)
end

