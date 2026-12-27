if (GetResourceState('ox_target') ~= "started") then return end

function addTargetToPed(ped, name)
    local options = {
        {
            name = 'rental_ped_' .. name,
            label = 'Talk to Rental Agent',
            icon = 'fa-solid fa-car',
            onSelect = function()
                OpenRentalMenu(name)
            end
        }
    }

    if Config.VehicleReturn.ReturnVehicle then
        table.insert(options, {
            name = 'rental_ped_return_' .. name,
            label = 'Return Vehicle',
            icon = 'fa-solid fa-undo',
            onSelect = function()
                ReturnRentalVehicle()
            end
        })
    end

    exports.ox_target:addLocalEntity(ped, options)
end
