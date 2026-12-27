local isServer = IsDuplicityVersion()
local adapter = {}

if isServer then
    local ESX = nil

    function adapter.init()
        if GetResourceState('es_extended') == 'started' then
            ESX = exports['es_extended']:getSharedObject()
        end
    end

    function adapter.getPlayer(src)
        if not ESX and GetResourceState('es_extended') == 'started' then
            ESX = exports['es_extended']:getSharedObject()
        end
        if not ESX then return nil end

        local xPlayer = ESX.GetPlayerFromId(src)
        if not xPlayer then return nil end

        local job = xPlayer.job or {}
        local gang = xPlayer.gang or xPlayer.job2 or {}

        local playerObj = {
            source = src,
            identifier = xPlayer.identifier or tostring(src),
            name = (xPlayer.getName and xPlayer.getName()) or (('%s %s'):format(xPlayer.get('firstName') or '', xPlayer.get('lastName') or '')) or GetPlayerName(src),
            job = {
                name = job.name or 'unemployed',
                grade = (type(job.grade) == 'number' and job.grade) or (job.grade and job.grade.level) or 0,
                label = job.label or 'Unemployed',
                onDuty = true, -- ESX standard doesn't have native job.onduty unless modified
            },
            gang = {
                name = gang.name or 'none',
                grade = (type(gang.grade) == 'number' and gang.grade) or (gang.grade and gang.grade.level) or 0,
                label = gang.label or 'None',
            },
            isDead = false,
            raw = xPlayer
        }

        function playerObj.hasItem(item, count)
            count = count or 1
            if GetResourceState('ox_inventory') == 'started' then
                local itemCount = exports.ox_inventory:GetItemCount(src, item)
                return (itemCount or 0) >= count
            end
            local itemData = xPlayer.getInventoryItem(item)
            return itemData and (itemData.count or itemData.amount or 0) >= count
        end

        function playerObj.getItem(item)
            if GetResourceState('ox_inventory') == 'started' then
                local items = exports.ox_inventory:GetInventoryItems(src)
                for _, it in pairs(items or {}) do
                    if it and it.name == item then return it end
                end
                return nil
            end
            return xPlayer.getInventoryItem(item)
        end

        function playerObj.addItem(item, count, metadata)
            count = count or 1
            if GetResourceState('ox_inventory') == 'started' then
                return exports.ox_inventory:AddItem(src, item, count, metadata)
            end
            return xPlayer.addInventoryItem(item, count)
        end

        function playerObj.removeItem(item, count)
            count = count or 1
            if GetResourceState('ox_inventory') == 'started' then
                return exports.ox_inventory:RemoveItem(src, item, count)
            end
            return xPlayer.removeInventoryItem(item, count)
        end

        return playerObj
    end

    function adapter.registerUsableItem(name, cb)
        if not ESX and GetResourceState('es_extended') == 'started' then
            ESX = exports['es_extended']:getSharedObject()
        end
        if ESX and ESX.RegisterUsableItem then
            ESX.RegisterUsableItem(name, function(source)
                cb(source)
            end)
        end
    end
else
    -- Client implementation
    local ESX = nil
    local playerData = {}

    function adapter.init()
        if GetResourceState('es_extended') == 'started' then
            ESX = exports['es_extended']:getSharedObject()
            if ESX.IsPlayerLoaded and ESX.IsPlayerLoaded() then
                local data = ESX.GetPlayerData()
                if data then adapter.setPlayerData(data) end
            end
        end
    end

    function adapter.isPlayerLoaded()
        if ESX and ESX.IsPlayerLoaded then
            return ESX.IsPlayerLoaded()
        end
        return false
    end

    function adapter.setPlayerData(data)
        if not data then return end
        local job = data.job or {}
        local gang = data.gang or data.job2 or {}

        playerData = {
            identifier = data.identifier or '',
            name = (data.firstName and data.lastName) and ('%s %s'):format(data.firstName, data.lastName) or 'Unknown',
            job = {
                name = job.name or 'unemployed',
                grade = (type(job.grade) == 'number' and job.grade) or 0,
                label = job.label or 'Unemployed',
                onDuty = true,
            },
            gang = {
                name = gang.name or 'none',
                grade = (type(gang.grade) == 'number' and gang.grade) or 0,
                label = gang.label or 'None',
            },
            isDead = data.dead == true,
        }
    end

    function adapter.getPlayerData()
        return playerData
    end

    RegisterNetEvent('esx:playerLoaded', function(xPlayer)
        adapter.setPlayerData(xPlayer)
        if Radio and Radio.onLoaded then Radio.onLoaded() end
    end)

    RegisterNetEvent('esx:onPlayerLogout', function()
        playerData = {}
        if Radio and Radio.onUnloaded then Radio.onUnloaded() end
    end)

    RegisterNetEvent('esx:setJob', function(job)
        if not playerData.job then playerData.job = {} end
        playerData.job.name = job.name
        playerData.job.grade = (type(job.grade) == 'number' and job.grade) or 0
        playerData.job.label = job.label
        playerData.job.onDuty = true
        if Radio then
            Radio.job = playerData.job.name
            Radio.onDuty = true
            Radio.revalidate()
        end
    end)

    RegisterNetEvent('esx:setJob2', function(job2)
        if not playerData.gang then playerData.gang = {} end
        playerData.gang.name = job2.name
        playerData.gang.grade = (type(job2.grade) == 'number' and job2.grade) or 0
        playerData.gang.label = job2.label
        if Radio then
            Radio.gang = playerData.gang.name
            Radio.revalidate()
        end
    end)

    RegisterNetEvent('esx:onPlayerDeath', function()
        playerData.isDead = true
        if Radio and Radio.onDeath then Radio.onDeath() end
    end)
end

Framework.register('esx', adapter)
