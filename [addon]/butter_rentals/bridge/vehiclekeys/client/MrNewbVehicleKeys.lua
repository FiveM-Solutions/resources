if (GetResourceState('MrNewbVehicleKeys') ~= "started") then return end

function GiveVehicleKeys(plate, veh)
    exports.MrNewbVehicleKeys:GiveKeysByPlate(plate)
end

