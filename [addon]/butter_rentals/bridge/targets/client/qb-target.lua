if (GetResourceState('qb-target') ~= "started") then return end

function addTargetToPed(ped, name)
    local options = {
        {
            icon = 'fas fa-car',
            label = 'Talk to Rental Agent',
            action = function()
                OpenRentalMenu(name)
            end
        }
    }

    if Config.VehicleReturn.ReturnVehicle then
        table.insert(options, {
            icon = 'fas fa-undo',
            label = 'Return Vehicle',
            action = function()
                ReturnRentalVehicle()
            end
        })
    end

    exports['qb-target']:AddTargetEntity(ped, {
        options = options,
        distance = 2.5
    })
end