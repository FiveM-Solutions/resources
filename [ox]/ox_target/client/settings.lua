local state = require 'client.state'

local settings = {
    mode = 'static'
}

local function applyData(data)
    settings.data = data
    settings.mode = data.mode == 'entity' and 'entity' or 'static'
end

do
    local stored = GetResourceKvpString('ox_target:settings')

    if stored then
        local ok, data = pcall(json.decode, stored)

        if ok and type(data) == 'table' then
            applyData(data)
        end
    end
end

RegisterNUICallback('getSettings', function(_, cb)
    cb(settings.data or false)
end)

RegisterNUICallback('saveSettings', function(data, cb)
    cb(1)

    if type(data) ~= 'table' then return end

    applyData(data)
    SetResourceKvp('ox_target:settings', json.encode(data))
end)

RegisterNUICallback('closeSettings', function(_, cb)
    cb(1)
    SetNuiFocus(false, false)
end)

RegisterCommand('targetsettings', function()
    if state.isActive() then
        state.setActive(false)
    end

    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(false)
    SendNUIMessage({action = 'openSettings'})
end, false)

return settings
