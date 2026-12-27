if (GetResourceState('cd_garage') ~= "started") then return end

function GiveVehicleKeys(plate, veh)
    TriggerEvent("cd_garage:AddKeys", plate)
end

