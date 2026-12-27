local ownedMotels = {}

local QBX_PROPERTIES = GetResourceState('qbx_properties') ~= 'missing' and require('@qbx_properties.config.shared') or {}

function Motels.GetAvailableMotels()
    if GetResourceState('ps-housing') == 'started' then
        local motels = {}
        if not Config.StartingApartment or not Config.Apartments then return motels end
        for apartment, data in pairs(Config.Apartments) do
            motels[apartment] = {
                label = data.label,
                coords = vec4(data.door.x, data.door.y, data.door.z, data.door.h)
            }
        end
        return motels
    end

    if GetResourceState('qb-apartments') == 'started' then
        local motels = {}
        if not Apartments or not Apartments.Locations then return motels end
        for apartment, data in pairs(Apartments.Locations) do
            motels[apartment] = {
                label = data.label,
                coords = data.coords.enter
            }
        end
        return motels
    end

    if GetResourceState('qbx_properties') == 'started' then
        local motels = {}
        if not QBX_PROPERTIES.apartmentOptions then return motels end
        for index, data in pairs(QBX_PROPERTIES.apartmentOptions) do
            motels[tostring(index)] = {
                label = data.label,
                coords = data.enter
            }
        end
        return motels
    end

    if GetResourceState('snipe-motel') == 'started' then
        return (Config.StartingMotels and Config.Spawn['motels'].spawns) or {}
    end

    if GetResourceState('vms_housing') == 'started' then
        return false
    end
end

function Motels.GetOwnedMotels()
    if GetResourceState('ps-housing') == 'started' then
        if not Config.StartingApartment or not Config.Apartments then
            return ownedMotels
        end
        local apartmentName = lib.callback.await('ps-housing:cb:GetOwnedApartment', false)
        if apartmentName and apartmentName.apartment then
            for apartment, data in pairs(Config.Apartments) do
                if apartmentName.apartment == data.label then
                    ownedMotels[apartment] = {
                        label = data.label,
                        coords = vec4(data.door.x, data.door.y, data.door.z, data.door.h)
                    }
                end
            end
        end
        return ownedMotels
    end

    if GetResourceState('qb-apartments') == 'started' then
        if not Apartments or not Apartments.Locations then return ownedMotels end
        local apartData = lib.callback.await('apartments:getOwnedApartment', false)
        if not apartData then return ownedMotels end
        local data = Apartments.Locations[apartData.name]
        if not data then return ownedMotels end
        ownedMotels[data.name] = {
            label = data.label,
            coords = data.coords.enter
        }
        return ownedMotels
    end

    if GetResourceState('qbx_properties') == 'started' then
        if not QBX_PROPERTIES.apartmentOptions then return ownedMotels end
        local apartData = lib.callback.await('qbx_properties:getOwnedApartment', false)
        if not apartData then return ownedMotels end
        for _, data in pairs(QBX_PROPERTIES.apartmentOptions) do
            if apartData.label == data.label then
                ownedMotels[data.label] = {
                    label = data.label,
                    coords = data.enter
                }
            end
        end
        return ownedMotels
    end

    if GetResourceState('snipe-motel') == 'started' then
        return (Config.StartingMotels and Config.Spawn['motels'].spawns) or {}
    end

    if GetResourceState('vms_housing') == 'started' then
        ownedMotels = lib.callback.await('vms_housing:cb:getOwnedApartments', false)
        return ownedMotels or {}
    end
end

function Motels.GetMotelInfo(name)
    if GetResourceState('ps-housing') == 'started' then
        return ownedMotels[name]
    end

    if GetResourceState('qb-apartments') == 'started' then
        return ownedMotels[name]
    end

    if GetResourceState('qbx_properties') == 'started' then
        return ownedMotels[name]
    end

    if GetResourceState('snipe-motel') == 'started' then
        return Config.Spawn['motels'].spawns[name]
    end

    if GetResourceState('vms_housing') == 'started' then
        return ownedMotels[name]
    end
end

function Motels.AssignMotel(choosenMotel)
    if GetResourceState('ps-housing') == 'started' then
        if not Config.StartingApartment or not Config.Apartments then
            print('please setup apartments properly')
            return
        end
        TriggerServerEvent("ps-housing:server:createNewApartment", choosenMotel)
    end

    if GetResourceState('qb-apartments') == 'started' then
        if not Apartments or not Apartments.Locations then
            print('please setup apartments properly')
            return
        end
        TriggerServerEvent("apartments:server:CreateApartment", choosenMotel, Apartments.Locations[choosenMotel].label, true)
    end

    if GetResourceState('qbx_properties') == 'started' then
        if not QBX_PROPERTIES.apartmentOptions then
            print('please setup apartments properly')
            return
        end
        TriggerServerEvent("qbx_properties:server:apartmentSelect", tonumber(choosenMotel))
    end

    if GetResourceState('snipe-motel') == 'started' then
        if not Config.StartingMotels then return end
        Wait(1000)
        exports["snipe-motel"]:SpawnInsideApartment()
        Wait(1500)
    end

    if GetResourceState('vms_housing') == 'started' then
        return false
    end
end