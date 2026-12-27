RegisterNetEvent('cad-characters:client:initialised', function()
    if GetResourceState('qb-core') == 'started' and GetResourceState('qbx_core') == 'missing' then
        TriggerServerEvent('QBCore:Server:OnPlayerLoaded')
        TriggerEvent('QBCore:Client:OnPlayerLoaded')
        TriggerServerEvent('qb-houses:server:SetInsideMeta', 0, false)
        TriggerServerEvent('qb-apartments:server:SetInsideMeta', 0, 0, false)
        TriggerEvent('qb-weathersync:client:EnableSync')
    end

    if GetResourceState('qbx_core') == 'started' then
        TriggerServerEvent('QBCore:Server:OnPlayerLoaded')
        TriggerEvent('QBCore:Client:OnPlayerLoaded')
    end
end)

function Framework.DeleteCharacter(data)
    local response = lib.callback.await('cad-characters:server:deleteCharacter', false, data)
    return {
        status = response and response.status or false,
        msg = response and response.msg or response
    }
end