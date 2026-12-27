local ApartConfig = GetResourceState('qbx_properties') ~= 'missing' and require('@qbx_properties.config.shared') or {}

local motelInterior = {}
if ApartConfig.apartmentOptions and #ApartConfig.apartmentOptions > 0 then
    for _, data in pairs(ApartConfig.apartmentOptions) do
        motelInterior[data.interior] = ApartConfig.apartmentOptions?.enter
    end
end

lib.callback.register('qbx_properties:getOwnedApartment', function(source)
    local Player = Framework.GetPlayerFromId(source)
    local apartments = MySQL.query.await('SELECT property_name, coords, interior FROM properties WHERE owner = ?', { Player.identifier })
    if apartments then
        for _, data in pairs(apartments) do
            local coords = motelInterior[data.interior]
            if coords then
                return {
                    label = data.property_name,
                    coords = (coords and vec3(coords.x, coords.y, coords.z)) or json.decode(data.coords)
                }
            end
        end
    end
    return nil
end)

lib.callback.register('apartments:getOwnedApartment', function(source)
    local Player = Framework.GetPlayerFromId(source)
    local result = MySQL.query.await('SELECT * FROM apartments WHERE citizenid = ?', { Player.identifier })
    if result[1] ~= nil then
        return result[1]
    end
    return nil
end)

lib.callback.register('vms_housing:cb:getOwnedApartments', function(source)
	local apartments = {}
	local player = Framework.GetPlayerFromId(source)
	if not player then return nil end
	local properties = GetResourceState('vms_housing') == 'started' and exports['vms_housing']:GetPlayerProperties(player.identifier) or {}
	if properties and next(properties) then
		for _, property in pairs(properties) do
			if property.name and string.find(property.name, "Starting Apartment") then
				local result = MySQL.query.await('SELECT metadata FROM houses WHERE id = ?', { property.object_id })
				if not result[1] or not result[1].metadata then goto continue end
				local metadata = json.decode(result[1].metadata)
				local coords = metadata?.enter or metadata?.exit
				if not coords then goto continue end
				apartments[property.name] = {
					label = property.name,
					coords = vec4(coords.x, coords.y, coords.z, coords.w or 0)
				}
			end
			::continue::
		end
	end
	return apartments
end)
