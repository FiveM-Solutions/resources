function Clothing.SetPedAppearance(charPed, skinData)
    if Config.Appearance.enabled then
        if charPed == PlayerPedId() then
            return Appearance.SetPlayerAppearance(skinData)
        end
        return Appearance.SetPedAppearance(charPed, skinData)
    end

    if GetResourceState('bl_appearance') == 'started' then
        exports.bl_appearance:SetPedAppearance(charPed, skinData)
    end

    if GetResourceState('crm-appearance') == 'started' then
        exports['crm-appearance']:crm_set_ped_appearance(charPed, skinData)
    end

    if GetResourceState('skinchanger') == 'started' then
        TriggerEvent('skinchanger:loadSkin', skinData.skin or skinData)
    end

    if GetResourceState('esx_skin') == 'started' then
        TriggerEvent('skinchanger:loadSkin', skinData.skin or skinData)
    end

    if GetResourceState('dx_clothing') == 'started' then
        exports['dx_clothing']:setPedAppearance(charPed, skinData)
    end

    if GetResourceState('illenium-appearance') == 'started' then
        exports['illenium-appearance']:setPedAppearance(charPed, skinData)
    end

    if GetResourceState('karma_clothing') == 'started' then
        TriggerEvent('qb-clothing:client:loadPlayerClothing', skinData.skin, charPed)
    end

    if GetResourceState('kartik-clothing') == 'started' then
        local skin = skinData and skinData.skin or skinData
        if type(skin) == 'string' then
            skin = json.decode(skin)
        end
        if skin then
            exports['kartik-clothing']:setPedAppearance(charPed, skin)
        end
    end

    if GetResourceState('onex-creation') == 'started' then
        -- exports["onex-creation"]:loadPlayerSkin(charPed, skinData)
        exports['onex-creation']:LoadPedSkin(skinData, charPed)
    end

    if GetResourceState('qb-clothing') == 'started' then
        local skin = skinData
        if type(skin) == 'table' and skin.model ~= nil then
            skin = {}
            for k, v in pairs(skinData) do skin[k] = v end
            skin.model = nil
        end
        TriggerEvent('qb-clothing:client:loadPlayerClothing', skin, charPed)
    end

    if GetResourceState('rcore_clothing') == 'started' then
        exports.rcore_clothing:setPedSkin(charPed, skinData)
    end

    if GetResourceState('tgiann-clothing') == 'started' then
        TriggerEvent("tgiann-clothing:client:loadPedClothing", skinData.skin, charPed)
    end
end

function Clothing.OnCreateNewCharacter()
    if Config.Appearance.enabled then
        if not Config.Appearance.onCharacterCreate then return end
        local done = false
        Appearance.CreateCharacter(NewCharacterGender, function() done = true end)
        while not done do Wait(50) end
        return
    end

    if GetResourceState('skinchanger') == 'started' then
        TriggerEvent('skinchanger:loadSkin', Config.DefaultSkin or {})
    end

    if GetResourceState('esx_skin') == 'started' then
        TriggerEvent('skinchanger:loadSkin', Config.DefaultSkin or {})
    end

    if GetResourceState('bl_appearance') == 'started' then
        exports.bl_appearance:InitialCreation()
    end

    if GetResourceState('crm-appearance') == 'started' then
        TriggerEvent('crm-appearance:init-new-character', 'crm-male', function() end)
    end

    if GetResourceState('dx_clothing') == 'started' then
        local result = exports['dx_clothing']:StartFirstCustomization()
        while not result do
            Wait(0)
        end
    end

    if GetResourceState('illenium-appearance') == 'started' then
        -- for qb
        TriggerEvent('qb-clothes:client:CreateFirstCharacter', false, false)
        -- for esx
        TriggerEvent('esx_skin:resetFirstSpawn')
        Wait(100)
        TriggerEvent('esx_skin:playerRegistered')
    end

    if GetResourceState('karma_clothing') == 'started' then
        -- for qb
        TriggerEvent('qb-clothes:client:CreateFirstCharacter', false, false)
        -- for esx
        TriggerEvent('esx_skin:resetFirstSpawn')
        Wait(100)
        TriggerEvent('esx_skin:playerRegistered')
    end

    if GetResourceState('kartik-clothing') == 'started' then
        local done = false
        exports['kartik-clothing']:startPlayerCustomization(function(appearance)
            done = true
        end, { gender = NewCharacterGender })
        while not done do Wait(100) end
    end

    if GetResourceState('onex-creation') == 'started' then
        TriggerEvent('onex-creation:client:CreateNewChar')
    end

    if GetResourceState('qb-clothing') == 'started' then
        TriggerEvent('qb-clothes:client:CreateFirstCharacter', false, false)
    end

    if GetResourceState('rcore_clothing') == 'started' then
        TriggerEvent('rcore_clothing:openCharCreator')
    end

    if GetResourceState('tgiann-clothing') == 'started' then
        exports["tgiann-clothing"]:openMenu({
            allowedMenus = {[0] = true, [1] = true, [2] = true, [3] = true},
            isBerberMenu = false,
        })
    end
end