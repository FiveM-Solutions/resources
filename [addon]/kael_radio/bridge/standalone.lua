local isServer = IsDuplicityVersion()
local adapter = {}

if isServer then
    function adapter.init()
        -- Standalone server init
    end

    function adapter.getPlayer(src)
        local identifier = GetPlayerIdentifierByType and GetPlayerIdentifierByType(src, 'license')
        if not identifier then
            for i = 0, GetNumPlayerIdentifiers(src) - 1 do
                local id = GetPlayerIdentifier(src, i)
                if id and id:sub(1, 8) == 'license:' then
                    identifier = id
                    break
                end
            end
        end
        identifier = identifier or ('player:%s'):format(src)

        -- Determine job from Ace permissions if configured
        local jobName = 'unemployed'
        local jobGrade = 0
        if IsPlayerAceAllowed(src, 'radio.police') or IsPlayerAceAllowed(src, 'group.police') then
            jobName = 'police'
            jobGrade = 1
        elseif IsPlayerAceAllowed(src, 'radio.ambulance') or IsPlayerAceAllowed(src, 'group.ambulance') then
            jobName = 'ambulance'
            jobGrade = 1
        elseif IsPlayerAceAllowed(src, 'radio.fire') then
            jobName = 'fire'
            jobGrade = 1
        elseif IsPlayerAceAllowed(src, 'command') or IsPlayerAceAllowed(src, 'group.admin') then
            jobName = 'admin'
            jobGrade = 10
        end

        local playerObj = {
            source = src,
            identifier = identifier,
            name = GetPlayerName(src) or ('Player %s'):format(src),
            job = {
                name = jobName,
                grade = jobGrade,
                label = jobName:sub(1, 1):upper() .. jobName:sub(2),
                onDuty = true,
            },
            gang = {
                name = 'none',
                grade = 0,
                label = 'None',
            },
            isDead = false,
        }

        function playerObj.hasItem(item, count)
            count = count or 1
            if GetResourceState('ox_inventory') == 'started' then
                local itemCount = exports.ox_inventory:GetItemCount(src, item)
                return (itemCount or 0) >= count
            end
            -- In standalone mode without inventory, items are considered present
            return true
        end

        function playerObj.getItem(item)
            if GetResourceState('ox_inventory') == 'started' then
                local items = exports.ox_inventory:GetInventoryItems(src)
                for _, it in pairs(items or {}) do
                    if it and it.name == item then return it end
                end
                return nil
            end
            return { name = item, count = 1, metadata = {} }
        end

        function playerObj.addItem(item, count, metadata)
            if GetResourceState('ox_inventory') == 'started' then
                return exports.ox_inventory:AddItem(src, item, count or 1, metadata)
            end
            return true
        end

        function playerObj.removeItem(item, count)
            if GetResourceState('ox_inventory') == 'started' then
                return exports.ox_inventory:RemoveItem(src, item, count or 1)
            end
            return true
        end

        return playerObj
    end

    function adapter.registerUsableItem(name, cb)
        -- In standalone without inventory, commands or keybinds are used
    end
else
    -- Client implementation
    local playerData = {
        identifier = 'standalone',
        name = 'Player',
        job = { name = 'unemployed', grade = 0, label = 'Unemployed', onDuty = true },
        gang = { name = 'none', grade = 0, label = 'None' },
        isDead = false,
    }
    local loaded = false

    function adapter.init()
        CreateThread(function()
            Wait(500)
            playerData.name = GetPlayerName(PlayerId()) or 'Player'
            loaded = true
            if Radio and Radio.onLoaded then Radio.onLoaded() end
        end)
    end

    function adapter.isPlayerLoaded()
        return loaded
    end

    function adapter.getPlayerData()
        return playerData
    end

    AddEventHandler('playerSpawned', function()
        playerData.isDead = false
        if not loaded then
            loaded = true
            if Radio and Radio.onLoaded then Radio.onLoaded() end
        end
    end)
end

Framework.register('standalone', adapter)
