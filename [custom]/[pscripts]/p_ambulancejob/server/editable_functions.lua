while not locale do Citizen.Wait(1) end

Editable = {}
Editable.cooldowns = {}

-- Drop items on death
RegisterNetEvent('p_ambulancejob/server/death/dropItems', function()
    local dropItemsData = Config.Death.stages['death'].dropItems
    if not dropItemsData?.enabled then return end

    local _source = source
    local plyItems = Bridge.Inventory.getPlayerItems(_source)
    local droppedItems = {}
    local index = 1
    for k, v in pairs(plyItems) do
        if not dropItemsData.whitelistItems[v.name] or dropItemsData.blacklistItems[v.name] then
            if not v.count then
                v.count = v.amount or 1 -- to avoid any issues with reading item count from other inventories
            end
            
            Bridge.Inventory.removeItem(_source, v.name, v.count, v.metadata, v.slot)
            if dropItemsData.dropType == "stash" then
                droppedItems[index] = {v.name, v.count, v.metadata}
                index += 1
            end
        end
    end

    if #droppedItems > 0 then
        Bridge.Inventory.CustomDrop(Bridge.Framework.getPlayerName(_source), droppedItems, GetEntityCoords(GetPlayerPed(_source)))
    end
end)

-- ITS ONLY FOR OUR PIOTREQ_GMT DISPATCH SYSTEM! CHANGE YOUR DISPATCH IN P_BRIDGE CONFIG!
RegisterNetEvent('p_ambulancejob/server/editable/alert', function() 
    local _source = source
    local coords = GetEntityCoords(GetPlayerPed(_source))
    if GetResourceState('vms_housing') == 'started' then
        local playerProperty = exports['vms_housing']:GetPlayerCurrentProperty(source)
        if playerProperty then
            local property = exports['vms_housing']:GetProperty(playerProperty)
            if property.object_id then
                local building = exports['vms_housing']:GetProperty(property.object_id)
                if building.type == 'building' then
                    property = building
                end
            end
            if property.metadata?.exit then
                coords = property.metadata.exit
            end
        end
    end

    if GetResourceState('piotreq_gmt') == 'started' then
        exports['piotreq_gmt']:SendAlert(_source, {
            title = 'Report',
            code = '911',
            icon = 'fa-solid fa-mask',
            info = {
               {icon = 'fa-solid fa-road', isStreet = true},
               {icon = 'fa-solid fa-triangle-exclamation', data = Bridge.Framework.getPlayerName(_source)},
            },
            jobs = {['ambulance'] = true}, -- optional
            blip = { -- optional
                scale = 1.1,
                sprite = 1,
                category = 3, -- default 1
                color = 1,
                hidden = false, -- default false (hidden on legend)
                priority = 5, -- default 5
                short = true, -- as short range? default true
                alpha = 200, -- default 255
                name = "Report"
            },
            coords = coords,
            type = 'normal', -- default normal
            canAnswer = true, -- default false
            maxOfficers = 4, -- default 4
            time = 5,-- 10 minutes, default 5
            notifyTime = 8000, -- 8 seconds, default 7
        })
    elseif GetResourceState('pp-ems-mdt') == 'started' then
        exports['pp-ems-mdt']:AddDispatchCall({
            title = 'Report',
            description = '911',
            showCitizen = 'name',
            coords = coords,
            duration = 5 * 60000,
            blip = {
                color = 1,
                sprite = 1,
                scale = 0.8,
            },
            code = {
                code = '911',
                color = 'red'
            },
            flash = true,
        }, _source)
    end
end)

-- only for integration with vms housing for alerts
lib.callback.register('p_ambulancejob/server/editable/getPlyCoords', function(source)
    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)
    if GetResourceState('vms_housing') == 'started' then
        local playerProperty = exports['vms_housing']:GetPlayerCurrentProperty(source)
        if playerProperty then
            local property = exports['vms_housing']:GetProperty(playerProperty)
            if property.object_id then
                local building = exports['vms_housing']:GetProperty(property.object_id)
                if building.type == 'building' then
                    property = building
                end
            end
            if property.metadata?.exit then
                coords = property.metadata.exit
            end
        end
    end

    return coords
end)

lib.addCommand('911', {
    help = locale('command_911_help'),
    params = {
        {
            name = 'message',
            type = 'longString',
            help = locale('message_to_send'),
        },
    },
}, function(source, args, raw)
    local _source = source
    if Editable.cooldowns[_source] and Editable.cooldowns[_source] > os.time() then
        Bridge.Notify.showNotify(_source, locale('command_911_cooldown'), 'error')
        return
    end

    Editable.cooldowns[_source] = os.time() + 30
    local message = args.message
    if Config.Alerts.enabled then
        Alerts:new(_source, {
            code = '911',
            title = locale('alert_911'),
            message = message,
            coords = GetEntityCoords(GetPlayerPed(_source)),
            expire = 300,
            blip = {
                sprite = 480,
                color = 1,
                scale = 1.0,
                text = locale('alert_911')
            }
        })
    else
        if GetResourceState('piotreq_gmt') == 'started' then
            exports['piotreq_gmt']:SendAlert(_source, {
                title = locale('alert_911'),
                code = '911',
                icon = 'fa-solid fa-mask',
                info = {
                   {icon = 'fa-solid fa-road', isStreet = true},
                   {icon = 'fa-solid fa-triangle-exclamation', data = Bridge.Framework.getPlayerName(_source)},
                },
                jobs = {['ambulance'] = true}, -- optional
                blip = { -- optional
                    scale = 1.1,
                    sprite = 1,
                    category = 3, -- default 1
                    color = 1,
                    hidden = false, -- default false (hidden on legend)
                    priority = 5, -- default 5
                    short = true, -- as short range? default true
                    alpha = 200, -- default 255
                    name = locale('alert_911')
                },
                type = 'normal', -- default normal
                canAnswer = true, -- default false
                maxOfficers = 4, -- default 4
                time = 5,-- 10 minutes, default 5
                notifyTime = 8000, -- 8 seconds, default 7
            })
        elseif Bridge.Dispatch and Bridge.Dispatch.SendAlert then
            Bridge.Dispatch.SendAlert({
                job = {'ambulance'},
                code = '911',
                title = locale('alert_911'),
                time = 60,
                priority = 'normal',
                icon = 'fa solid fa-skull',
                blip = {
                    sprite = 153,
                    color = 1,
                    scale = 1.1,
                    name = locale('alert_911'),
                }
            })
        end
    end

end)

AddEventHandler('txAdmin:events:healedPlayer', function(eventData)
	if GetInvokingResource() ~= 'monitor' or type(eventData) ~= 'table' or type(eventData.id) ~= 'number' then
		return
	end

	TriggerClientEvent('p_ambulancejob/client/death/revive', eventData.id)
end)

function Editable:frameworkDeathSave(playerId, data)
    if GetResourceState('es_extended') == 'started' then
        local identifier = Bridge.Framework.getUniqueId(playerId)
        local success, result = pcall(MySQL.update, 'UPDATE users SET is_dead = ? WHERE identifier = ?', {data.type ~= 'none' and true or false, identifier})
    elseif GetResourceState('qb-core') == 'started' or GetResourceState('qbx_core') == 'started' then
        -- through the bridge: the metadata setter differs per framework
        if Bridge.Framework.setPlayerMetadata and Bridge.Framework.getPlayerById(playerId) then
            Bridge.Framework.setPlayerMetadata(playerId, 'isdead', data.type == 'death' and true or false)
            Bridge.Framework.setPlayerMetadata(playerId, 'inlaststand', data.type == 'bleeding' and true or false)
        end
    end
end

function Editable:frameworkDataSave(identifier, data)
    if GetResourceState('es_extended') == 'started' then
        MySQL.update('UPDATE users SET ambulanceData = ? WHERE identifier = ?', {json.encode(data), identifier})
    elseif GetResourceState('qb-core') == 'started' or GetResourceState('qbx_core') == 'started' then
        MySQL.update('UPDATE players SET ambulanceData = ? WHERE citizenid = ?', {json.encode(data), identifier})
    end
end

-- the medical data of a healthy, uninjured character; also what the install
-- SQL uses as the column default (the column is NOT NULL, so this is what a
-- reset must write - never NULL)
function Editable.defaultMedicalData()
    return {health = 200, armour = 0, type = 'none', damages = {}}
end

-- decodes a stored ambulanceData value; NULL, empty or invalid JSON (for
-- example a row reset by hand) yields the default instead of an error
local function decodeMedicalData(raw)
    if type(raw) ~= 'string' or raw == '' then
        return Editable.defaultMedicalData()
    end
    local ok, data = pcall(json.decode, raw)
    if not ok or type(data) ~= 'table' then
        return Editable.defaultMedicalData()
    end
    if type(data.damages) ~= 'table' then data.damages = {} end
    return data
end

---@return table medical data (never nil); nil only when the player has no identifier yet
function Editable:frameworkDataFetch(playerId)
    local identifier = Bridge.Framework.getUniqueId(playerId)
    if not identifier then return nil end

    if GetResourceState('es_extended') == 'started' then
        local row = MySQL.single.await('SELECT ambulanceData FROM users WHERE identifier = ?', {identifier})
        return decodeMedicalData(row and row.ambulanceData)
    elseif GetResourceState('qb-core') == 'started' or GetResourceState('qbx_core') == 'started' then
        local row = MySQL.single.await('SELECT ambulanceData FROM players WHERE citizenid = ?', {identifier})
        return decodeMedicalData(row and row.ambulanceData)
    end
    return nil
end

-- resets a character's medical data to healthy. Writes the default JSON, not
-- NULL: the column is NOT NULL in the shipped install SQL. Accepts a server id
-- of an online player or a stored identifier (citizenid / ESX identifier).
function Editable:clearMedicalData(playerIdOrIdentifier)
    local identifier = playerIdOrIdentifier
    if type(identifier) == 'number' then
        identifier = Bridge.Framework.getUniqueId(identifier)
    end
    if not identifier then return false end

    local data = Editable.defaultMedicalData()
    Editable:frameworkDataSave(identifier, data)

    if type(playerIdOrIdentifier) == 'number' then
        local playerState = Player(playerIdOrIdentifier).state
        playerState:set('damages', {}, true)
        playerState:set('ambulanceData', data, true)
        Editable:frameworkDeathSave(playerIdOrIdentifier, data)
    end
    return true
end

exports('clearMedicalData', function(playerIdOrIdentifier)
    return Editable:clearMedicalData(playerIdOrIdentifier)
end)

function Editable:frameworkSetDuty(playerId, state)
    if GetResourceState('es_extended') == 'started' then
        local player = Bridge.Framework.getPlayerById(playerId)
        if player then
            player.setJob(player.job.name, player.job.grade, state)
        end
    elseif GetResourceState('qb-core') == 'started' then -- works for qbx_core too :)
        local player = Bridge.Framework.getPlayerById(playerId)
        if player then
            player.Functions.SetJobDuty(state)
        end
    end
    Bridge.Notify.showNotify(playerId, locale('duty_changed_'..(state and 'on' or 'off')), 'success')
end

function Editable:treatPayment(sourceId, targetId, jobName, baseAmount, medicAmount)
    if Bridge?.Society?.addMoney then
        Bridge.Society.addMoney(sourceId, jobName, baseAmount - medicAmount)
    end
    Bridge.Framework.addMoney(sourceId, 'bank', medicAmount)
end

function Editable:onBoughtInsurance(playerId, name, duration, price)
    -- called after insurance is bought, you can add custom logic here, like giving the player some items or something, it's up to you
end

RegisterNetEvent('p_ambulancejob/server/editable/setDuty', function(state)
    local _source = source
    Editable:frameworkSetDuty(_source, state)
end)

Editable.allJobs = {}
Editable.playersOnDuty = {}
Editable.medicsCount = 0
GlobalState['p_ambulancejob/medicsCount'] = Editable.medicsCount

Citizen.CreateThread(function()
    for k, v in pairs(Config.Hospitals) do
        for _, jobName in pairs(v.jobs) do
            Editable.allJobs[jobName] = 0
        end
    end
end)

if GetResourceState('es_extended') ~= 'missing' then
    AddEventHandler('esx:playerLoaded', function(player, xPlayer)
        local jobName = xPlayer?.job?.name
        if not jobName then return end
        if Editable.allJobs[jobName] and not Editable.playersOnDuty[player] then
            Editable.playersOnDuty[player] = jobName
            Editable.medicsCount += 1
            GlobalState['p_ambulancejob/medicsCount'] = Editable.medicsCount
        end
    end)

    AddEventHandler('esx:setJob', function(player, job)
        local jobName = job.name
        if not jobName then return end
        if Editable.allJobs[jobName] and not Editable.playersOnDuty[player] then
            Editable.playersOnDuty[player] = jobName
            Editable.medicsCount += 1
            GlobalState['p_ambulancejob/medicsCount'] = Editable.medicsCount
        elseif Editable.playersOnDuty[player] and not Editable.allJobs[jobName] then
            Editable.playersOnDuty[player] = nil
            Editable.medicsCount = math.max(0, Editable.medicsCount - 1)
            GlobalState['p_ambulancejob/medicsCount'] = Editable.medicsCount
        end
    end)

    AddEventHandler('esx:playerDropped', function(player)
        if Editable.playersOnDuty[player] then
            Editable.playersOnDuty[player] = nil
            Editable.medicsCount = math.max(0, Editable.medicsCount - 1)
            GlobalState['p_ambulancejob/medicsCount'] = Editable.medicsCount
        end
    end)

    AddEventHandler('esx:playerLogout', function(player)
        -- multicharacter: leaving to character select fires logout, not playerDropped
        if Editable.playersOnDuty[player] then
            Editable.playersOnDuty[player] = nil
            Editable.medicsCount = math.max(0, Editable.medicsCount - 1)
            GlobalState['p_ambulancejob/medicsCount'] = Editable.medicsCount
        end
    end)

    Citizen.CreateThread(function()
        -- initial count on script restart + periodic recount so the counter
        -- self-heals if a framework event was missed and it drifted
        Citizen.Wait(2500)
        local ESX = exports['es_extended']:getSharedObject()
        while true do
            local players = ESX.GetExtendedPlayers()
            local onDuty, count = {}, 0
            for _, player in pairs(players) do
                if Editable.allJobs[player.job.name] and not onDuty[player.source] then
                    onDuty[player.source] = player.job.name
                    count += 1
                end
            end
            Editable.playersOnDuty = onDuty
            Editable.medicsCount = count
            if GlobalState['p_ambulancejob/medicsCount'] ~= count then
                GlobalState['p_ambulancejob/medicsCount'] = count
            end
            Citizen.Wait(60000)
        end
    end)
elseif GetResourceState('qb-core') ~= 'missing' then -- works for qbx_core too :)
    AddEventHandler('QBCore:Server:OnPlayerLoaded', function()
        local src = source
        Citizen.Wait(1000)
        local player = Bridge.Framework.getPlayerById(src)
        if player and player.PlayerData then
            local jobName = player.PlayerData.job.name
            if Editable.allJobs[jobName] and player.PlayerData.job.onduty and not Editable.playersOnDuty[src] then
                Editable.medicsCount += 1
                GlobalState['p_ambulancejob/medicsCount'] = Editable.medicsCount
                Editable.playersOnDuty[src] = jobName
            end
        end
    end)
    
    AddEventHandler('QBCore:Server:PlayerLoggedOut', function(src)
        -- the player object may already be removed from the core when this fires,
        -- so rely only on our own bookkeeping instead of getPlayerById
        src = src or source
        if Editable.playersOnDuty[src] then
            Editable.playersOnDuty[src] = nil
            Editable.medicsCount = math.max(0, Editable.medicsCount - 1)
            GlobalState['p_ambulancejob/medicsCount'] = Editable.medicsCount
        end
    end)

    AddEventHandler('QBCore:Server:OnPlayerUnload', function(src)
        -- qb-core fires this on multicharacter logout instead of PlayerLoggedOut
        src = src or source
        if Editable.playersOnDuty[src] then
            Editable.playersOnDuty[src] = nil
            Editable.medicsCount = math.max(0, Editable.medicsCount - 1)
            GlobalState['p_ambulancejob/medicsCount'] = Editable.medicsCount
        end
    end)
    
    AddEventHandler('QBCore:Server:SetDuty', function(source, onDuty)
        local src = source
        local player = Bridge.Framework.getPlayerById(src)
        if player and player.PlayerData then
            local jobName = player.PlayerData.job.name
            if Editable.allJobs[jobName] then
                if onDuty and not Editable.playersOnDuty[src] then
                    Editable.medicsCount = Editable.medicsCount + 1
                    Editable.playersOnDuty[src] = jobName
                elseif not onDuty and Editable.playersOnDuty[src] then
                    Editable.playersOnDuty[src] = nil
                    Editable.medicsCount = Editable.medicsCount - 1
                end
                GlobalState['p_ambulancejob/medicsCount'] = Editable.medicsCount
            elseif Editable.playersOnDuty[src] then
                Editable.playersOnDuty[src] = nil
                Editable.medicsCount = math.max(0, Editable.medicsCount - 1)
                GlobalState['p_ambulancejob/medicsCount'] = Editable.medicsCount
            end
        end
    end)

    AddEventHandler('QBCore:Server:OnJobUpdate', function(playerId, newJob)
        local jobName = newJob.name
        if Editable.allJobs[jobName] then
            if newJob.onduty and not Editable.playersOnDuty[playerId] then
                Editable.playersOnDuty[playerId] = jobName
                Editable.medicsCount += 1
                GlobalState['p_ambulancejob/medicsCount'] = Editable.medicsCount
            end
        elseif Editable.playersOnDuty[playerId] and not Editable.allJobs[jobName] then
            Editable.playersOnDuty[playerId] = nil
            Editable.medicsCount = math.max(0, Editable.medicsCount - 1)
            GlobalState['p_ambulancejob/medicsCount'] = Editable.medicsCount
        end
    end)

    Citizen.CreateThread(function()
        -- initial count on script restart + periodic recount so the counter
        -- self-heals if a framework event was missed and it drifted
        Citizen.Wait(2500)
        local QBCore = exports['qb-core']:GetCoreObject()
        while true do
            local players = QBCore.Functions.GetQBPlayers()
            local onDuty, count = {}, 0
            for _, player in pairs(players) do
                if player?.PlayerData?.job and Editable.allJobs[player.PlayerData.job.name] and player.PlayerData.job.onduty and not onDuty[player.PlayerData.source] then
                    onDuty[player.PlayerData.source] = player.PlayerData.job.name
                    count += 1
                end
            end
            Editable.playersOnDuty = onDuty
            Editable.medicsCount = count
            if GlobalState['p_ambulancejob/medicsCount'] ~= count then
                GlobalState['p_ambulancejob/medicsCount'] = count
            end
            Citizen.Wait(60000)
        end
    end)
end

AddEventHandler('playerDropped', function()
    -- fallback in case the framework logout/drop event did not fire for this player
    local _source = source
    if Editable.playersOnDuty[_source] then
        Editable.playersOnDuty[_source] = nil
        Editable.medicsCount = math.max(0, Editable.medicsCount - 1)
        GlobalState['p_ambulancejob/medicsCount'] = Editable.medicsCount
    end
end)

local usableItems = {
    ['ambulance_gps'] = function(playerId)
        TriggerClientEvent('p_ambulancejob/client/gps/toggle', playerId)
    end,
    ['crutch'] = function(playerId)
        TriggerClientEvent('p_ambulancejob/client/crutch/menu', playerId)
    end,
    ['wheelchair'] = function(playerId)
        TriggerClientEvent('p_ambulancejob/client/wheelchair/menu', playerId)
    end,
    ['stretcher'] = function(playerId)
        TriggerClientEvent('p_ambulancejob/client/stretcher/create', playerId)
    end,
    ['defibrilator'] = function(playerId)
        TriggerClientEvent('p_ambulancejob/client/defibrilator/use', playerId)
    end
}

Citizen.CreateThread(function()
    Citizen.Wait(2000)
    for medicBagName, items in pairs(Config.MedicBag.items) do
        usableItems[medicBagName] = function(playerId)
            TriggerClientEvent('p_ambulancejob/client/medicbag/use', playerId, medicBagName)
        end
    end

    for k, v in pairs(usableItems) do
        Bridge.Framework.registerItem(k, v)
    end
end)

-- Shop money to a society account (ox_inventory only)
-- Add `society = 'ambulance'` to a shop in hospitals/*.lua (Shops table) and every purchase in that shop
-- goes to that society account, e.g. a public pharmacy paying into society_ambulance on ESX.
Citizen.CreateThread(function()
    if GetResourceState('ox_inventory') == 'missing' then return end
    while GetResourceState('ox_inventory') ~= 'started' or not next(Config.Shops or {}) do
        Citizen.Wait(1000)
    end

    local shopSocieties = {}
    for shopType, shop in pairs(Config.Shops) do
        if type(shop.society) == 'string' then
            shopSocieties[shopType] = shop.society
        end
    end
    if not next(shopSocieties) then return end

    exports.ox_inventory:registerHook('buyItem', function(payload)
        local society = shopSocieties[payload.shopType]
        local amount = tonumber(payload.totalPrice) or 0
        if society and amount > 0 and payload.currency ~= 'black_money' and Bridge?.Society?.addMoney then
            Bridge.Society.addMoney(payload.source, society, amount)
        end
        return true
    end)
end)

lib.checkDependency('p_bridge', '1.1.0')