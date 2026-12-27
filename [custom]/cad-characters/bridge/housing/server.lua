function Housing.GetPlayerHouses(identifier)
    if GetResourceState('kartik-properties') == 'started' then
        local Houses = {}
        local properties = exports['kartik-properties']:GetCitizenProperties(identifier)
        if properties then
            for _, v in pairs(properties) do
                local property_id = tostring(v.id)
                local coords = v.coords
                Houses[property_id] = {
                    label = v.label or 'NULL',
                    coords = vec4(coords.x, coords.y, coords.z, coords.w or 0)
                }
            end
            return Houses
        end
        return nil
    end

    if GetResourceState('qb-houses') == 'started' then
        local Houses = {}
        local result = MySQL.query.await("SELECT house FROM player_houses WHERE citizenid = ? OR keyholders LIKE CONCAT('%', ?, '%')", { identifier, identifier })
        if result and result[1] then
            for _, v in pairs(result) do
                local result2 = MySQL.query.await('SELECT label, coords FROM houselocations WHERE name = ?', { v.house })
                if result2 and result2[1] then
                    local coords = json.decode(result2[1].coords)
                    if coords then
                        Houses[v.house] = {
                            label = result2[1].label,
                            coords = vec4(coords.enter?.x, coords.enter?.y, coords.enter?.z, coords.enter?.h)
                        }
                    end
                end
            end
            return Houses
        end
        return nil
    end

    if GetResourceState('qbx_properties') == 'started' then
        local Houses = {}
        local result = MySQL.query.await("SELECT property_name, coords FROM properties WHERE owner = ? OR keyholders LIKE CONCAT('%', ?, '%')", { identifier, identifier })
        if result and result[1] then
            for _, v in pairs(result) do
                local coords = json.decode(v.coords)
                if coords then
                    Houses[v.property_name] = {
                        label = v.property_name,
                        coords = vec4(coords.x, coords.y, coords.z, coords.w or 0)
                    }
                end
            end
            return Houses
        end
        return nil
    end

    if GetResourceState('ps-housing') == 'started' then
        local Houses = {}
        local result = MySQL.query.await("SELECT property_id, apartment, door_data FROM properties WHERE owner_citizenid = ? OR has_access LIKE CONCAT('%', ?, '%')", { identifier, identifier })
        if result and result[1] then
            for _, v in pairs(result) do
                local property_id = tostring(v.property_id)
                if v.apartment == nil or v.apartment == '' then
                    local coords = json.decode(v.door_data)
                    if coords then
                        Houses[property_id] = {
                            label = property_id,
                            coords = vec4(coords?.x or 0, coords?.y or 0, coords?.z or 0, coords?.h or 0)
                        }
                    end
                end
            end
            return Houses
        end
        return nil
    end

    if GetResourceState('qs-housing') == 'started' then
        local Houses = {}
        local result = MySQL.query.await('SELECT house FROM player_houses WHERE citizenid = ?', { identifier })
        if result and result[1] then
            for _, v in pairs(result) do
                local house = MySQL.query.await('SELECT label, coords FROM houselocations WHERE name = ?', { v.house })
                if house and house[1] then
                    local _coords = json.decode(house[1].coords)
                    local coords = _coords?.enter or _coords?.cam
                    if coords then
                        Houses[v.house] = {
                            label = house[1].label,
                            coords = vec4(coords.x, coords.y, coords.z, coords.h)
                        }
                    end
                end
            end
            return Houses
        end
        return nil
    end

    if GetResourceState('bnl-housing') == 'started' then
        local Houses = {}
        local result = MySQL.query.await([[
            SELECT p.id AS property_id, p.entrance_location AS door_data
            FROM properties p
            JOIN property_key pk ON pk.property_id = p.id
            WHERE pk.player = ? AND pk.permission = 'owner'
            OR pk.player = ? AND pk.permission IN ('owner', 'member', 'renter')
        ]], { identifier, identifier })
        if result and result[1] then
            for _, v in pairs(result) do
                local property_id = tostring(v.property_id)
                local coords = json.decode(v.door_data)
                if coords then
                    Houses[property_id] = {
                        label = property_id,
                        coords = vec4(coords?.x or 0, coords?.y or 0, coords?.z or 0, coords?.h or coords?.w or 0)
                    }
                end
            end
            return Houses
        end
        return nil
    end

    if GetResourceState('nolag_properties') == 'started' then
        local Houses = {}
        local properties = exports.nolag_properties:GetAllProperties(identifier, 'user')
        if properties then
            for _, v in pairs(properties) do
                local property_id = tostring(v.id)
                local property = exports.nolag_properties:GetPropertyData(v.id)
                if property then
                    local _meta = property.metadata
                    local coords = _meta?.exitCoords or _meta?.managePoint
                    Houses[property_id] = {
                        label = v.label or 'NULL',
                        coords = vec4(coords.x, coords.y, coords.z, coords.w or 0)
                    }
                end
            end
            return Houses
        end
        return nil
    end

    if GetResourceState('vms_housing') == 'started' then
        local Houses = {}
        local properties = exports['vms_housing']:GetPlayerProperties(identifier)
        if properties and next(properties) then
            for _, property in pairs(properties) do
                if property and property.metadata then
                    local metadata = property.metadata
                    local coords = metadata.enter or metadata.exit or metadata.garage or metadata.menu
                    if coords then
                        Houses[tostring(property.id)] = {
                            label = property.name,
                            coords = vec4(coords.x, coords.y, coords.z, coords.w or 0)
                        }
                    end
                end
            end
            return Houses
        end
        return nil
    end

    return nil
end

RegisterNetEvent('cad-characters:server:initialised', function(src, isNew)
    if GetResourceState('qb-houses') == 'started' then
        local HouseGarages = {}
        local Houses = {}
        local result = MySQL.query.await('SELECT * FROM houselocations', {})
        if result[1] ~= nil then
            for _, v in pairs(result) do
                local owned = false
                if tonumber(v.owned) == 1 then
                    owned = true
                end
                local garage = v.garage ~= nil and json.decode(v.garage) or {}
                Houses[v.name] = {
                    coords = json.decode(v.coords),
                    owned = owned,
                    price = v.price,
                    locked = true,
                    adress = v.label,
                    tier = v.tier,
                    garage = garage,
                    decorations = {},
                }
                HouseGarages[v.name] = {
                    label = v.label,
                    takeVehicle = garage,
                }
            end
        end
        TriggerClientEvent("qb-garages:client:houseGarageConfig", src, HouseGarages)
        TriggerClientEvent("qb-houses:client:setHouseConfig", src, Houses)
    end

    if GetResourceState('vms_housing') == 'started' then
        if not isNew then return end
        local player = Framework.GetPlayerFromId(src)
        if not player then return end
        exports['vms_housing']:AddStarterApartment(player.identifier)
    end
end)