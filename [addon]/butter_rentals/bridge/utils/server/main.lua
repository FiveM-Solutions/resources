function Notify(source, message, type)
    if Config.Notify == 'qb' then
        TriggerClientEvent('QBCore:Notify', source, message, type)
        return true
    elseif Config.Notify == 'ox' then
        TriggerClientEvent('ox_lib:notify', source, { description = message, type = type or 'info' })
        return true
    end
end

function InsertVehicleIntoDB(license, citizenId, model, vehicleHash, plate, rentalDays, rentalPrice, rentalHours)
    local rDays = (rentalDays and rentalDays > 0) and rentalDays or nil
    local rHours = (rentalHours and rentalHours > 0) and rentalHours or nil

    if IsESX() then
        local vehicleType = 'car'
        local hash = tonumber(vehicleHash)
        if hash then
            for _, loc in pairs(Config.Location) do
                if loc.vehicles then
                    for _, veh in ipairs(loc.vehicles) do
                        if joaat(veh.hash) == hash or veh.hash == hash then
                            local cat = veh.category and veh.category:lower()
                            if cat == 'boat' then
                                vehicleType = 'boat'
                            elseif cat == 'plane' or cat == 'helicopter' or cat == 'aircraft' then
                                vehicleType = 'aircraft'
                            end
                            break
                        end
                    end
                end
            end
        end

        MySQL.insert.await(
            'INSERT INTO owned_vehicles (owner, plate, vehicle, type, stored, rental, rental_days, rental_hours, rental_start_date, rental_price) VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW(), ?)',
            {
                citizenId,
                plate,
                json.encode({ model = hash, plate = plate }),
                vehicleType,
                0, -- Out of garage when rented
                1, -- rental (1 = true)
                rDays,
                rHours,
                rentalPrice
            }
        )
    else
        local hash = tonumber(vehicleHash)
        MySQL.insert.await(
            'INSERT INTO player_vehicles (license, citizenid, vehicle, hash, mods, plate, garage, state, rental, rental_days, rental_hours, rental_start_date, rental_price) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW(), ?)',
            {
                license,
                citizenId,
                model:lower(),
                hash,
                '{}',
                plate,                       
                Config.DefaultGarage,        
                1,                            
                1,                            -- rental (1 = true)
                rDays,                        -- rental_days
                rHours,                       -- rental_hours
                rentalPrice                   -- rental_price
            }
        )
    end
end


function fetchPlate(plate)
    local dbTable = IsESX() and 'owned_vehicles' or 'player_vehicles'
    local query = string.format('SELECT plate FROM %s WHERE plate = ?', dbTable)
    local result = MySQL.Sync.fetchScalar(query, { plate })
    return result
end
