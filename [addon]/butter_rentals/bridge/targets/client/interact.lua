if (GetResourceState('interact') ~= "started") then return end

function addTargetToPed(ped, name)
    local options = {
        {
            label = 'Talk to Rental Agent',
            action = function(entity, coords, args)
                 OpenRentalMenu(name)
            end,
        },
    }

    if Config.VehicleReturn.ReturnVehicle then
        table.insert(options, {
            label = 'Return Vehicle',
            action = function(entity, coords, args)
                ReturnRentalVehicle()
            end,
        })
    end

    exports.interact:AddLocalEntityInteraction({
        entity = ped,
        id = 'rental_ped_' .. name, 
        distance = 2,
        options = options
    })
end