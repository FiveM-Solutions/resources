if (GetResourceState('t1ger_keys') ~= "started") then return end

function GiveVehicleKeys(plate, veh)
    TriggerServerEvent("t1ger_keys:updateOwnedKeys", plate, true)
end

