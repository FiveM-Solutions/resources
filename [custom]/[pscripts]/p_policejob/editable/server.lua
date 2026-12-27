lib.locale(Bridge?.Config?.Language or 'en')

-- editable server-side utility functions

Editable = {}

--- Validate a player-to-player interaction (server-side)
--- Checks: both exist, not same player, target ped exists, optional max distance
---@param playerId number Source player
---@param targetId number Target player
---@param maxDist? number Maximum allowed distance
---@return boolean
function Editable:canInteract(playerId, targetId, maxDist)
    if not playerId or not targetId then return false end
    if playerId == targetId then return false end
    if not GetPlayerPed(targetId) or GetPlayerPed(targetId) == 0 then return false end

    if maxDist then
        local playerCoords = GetEntityCoords(GetPlayerPed(playerId))
        local targetCoords = GetEntityCoords(GetPlayerPed(targetId))
        if #(playerCoords - targetCoords) > maxDist then return false end
    end

    return true
end

--- Check if a player is dead (server-side)
---@param playerId number
---@return boolean
function Editable:isPlayerDead(playerId)
    if GetResourceState('osp_ambulance') == 'started' then
        local ok, ambulanceData = pcall(function() return exports.osp_ambulance:GetAmbulanceData(playerId) end)
        if ok and ambulanceData and (ambulanceData.isDead or ambulanceData.inLastStand) then
            return true
        end
    end

    local state = Player(playerId).state
    if state and (state.isDead or state.dead) then return true end

    local xPlayer = Bridge.Framework.getPlayerById and Bridge.Framework.getPlayerById(playerId)
    local meta = xPlayer and xPlayer.PlayerData and xPlayer.PlayerData.metadata
    if type(meta) == 'table' and (meta.isdead or meta.inlaststand) then return true end

    local ped = GetPlayerPed(playerId)
    if ped and ped ~= 0 and GetEntityHealth(ped) <= 0 then return true end

    return false
end

--- Get available licenses for wardrobe outfits
--- Modify this function to return licenses from your MDT or other source
---@return table Array of { value = string, label = string }
function Editable:getWardrobeLicenses(playerId)
    if GetResourceState('p_mdt') == 'started' then
        local _source = playerId
        local plyJob = Bridge.Framework.getPlayerJob(_source)
        local Config = exports['p_mdt']:GetConfig()
        local Licenses = Config?.Departments?[plyJob.name]?.licences or {}
        local formattedLicenses = {}
        for license, label in pairs(Licenses) do
            formattedLicenses[#formattedLicenses + 1] = { value = license, label = label }
        end
        return formattedLicenses
    end
    
    return {
        { value = 'weapon', label = 'Weapon License' },
        { value = 'drive', label = 'Driver License' },
        { value = 'pilot', label = 'Pilot License' },
        { value = 'boat', label = 'Boat License' },
    }
end

--- Check whether an officer holds a police (department) license - the licenses issued
--- to employees in the MDT, not the citizen licenses of the framework.
--- Used by armoury items configured with `policeLicense` / `policeLicenses`.
--- Replace the body to read them from your own MDT.
---@param playerId number
---@param license string License name, as configured in the MDT department
---@return boolean
function Editable:hasPoliceLicense(playerId, license)
    if GetResourceState('p_mdt') ~= 'started' then return false end

    local identifier = Bridge.Framework.getUniqueId(playerId)
    if not identifier then return false end

    -- getLicences returns a { [license] = true } map for the officer
    local licenses = exports['p_mdt']:getLicences(identifier)
    return type(licenses) == 'table' and licenses[license] == true
end

--- Register a firearm bought in the armoury (called once per weapon, only when
--- Config.Armoury.RegisterWeaponsInMDT is enabled). Replace the body to register
--- weapons in your own MDT / weapon registry; runs in its own thread, so it may yield.
---@param playerId number Buyer server id
---@param data table { identifier: string, item: string, label: string, serial: string, metadata: table, armouryId: string }
function Editable:registerArmouryWeapon(playerId, data)
    if GetResourceState('p_mdt') ~= 'started' then return end

    exports['p_mdt']:RegisterWeapon(nil, {
        ownerId = data.identifier,
        serial = data.serial,
        model = data.label,
    })
end

--- Usable items
Editable.UsableItems = {
    ['handcuffs'] = function(playerId)
        if Config.Interactions?.Cuffs?.usableItem then
            TriggerClientEvent('p_policejob/useHandcuffs', playerId)
        end
    end,

    ['police_shield'] = function(playerId)
        if Config.Objects?.Shield?.enabled then
            TriggerClientEvent('p_policejob/client/objects/togglePoliceShield', playerId)
        end
    end,

    ['body_cam'] = function(playerId)
        if Config.Bodycam?.Enabled then
            exports[GetCurrentResourceName()]:useBodyCamItem(playerId)
        end
    end,

    ['camera'] = function(playerId)
        if Config.Camera?.Enabled then
            TriggerClientEvent('p_policejob/client/camera/use', playerId)
        end
    end,

    ['breathalyzer'] = function(playerId)
        if Config.Breathalyzer?.Enabled then
            exports[GetCurrentResourceName()]:useBreathalyzerItem(playerId)
        end
    end,
    
    ['drug_test_kit'] = function(playerId)
        if Config.DrugTestKit?.enabled then
            exports[GetCurrentResourceName()]:useDrugTestKitItem(playerId)
        end
    end,
    
    ['tracking_vehicle'] = function(playerId)
        if Config.VehicleTracker?.Enabled then
            TriggerClientEvent('p_policejob:vehicleTracker:useItem', playerId)
        end
    end,

    ['police_diving_suit'] = function(playerId)
        if Config.DivingSuit?.enabled then
            TriggerClientEvent('p_policejob/client/divingsuit/activate', playerId)
            Bridge.Inventory.removeItem(playerId, 'police_diving_suit', 1)
            Bridge.Inventory.addItem(playerId, 'player_clothes', 1)
        end
    end,

    ['player_clothes'] = function(playerId)
        if Config.DivingSuit?.enabled then
            TriggerClientEvent('p_policejob/client/divingsuit/deactivate', playerId)
            Bridge.Inventory.removeItem(playerId, 'player_clothes', 1)
            Bridge.Inventory.addItem(playerId, 'police_diving_suit', 1)
        end
    end,

    -- Registered under Config.GPS.requiredItemName so servers that rename the
    -- item (to avoid clashes with other scripts' 'gps' items) keep it usable.
    -- Routed through the client toggle so client blip state stays in sync.
    [(Config.GPS?.requiredItemName or 'gps')] = function(playerId)
        if Config.GPS?.enabled then
            TriggerClientEvent('p_policejob/client/gps/toggle', playerId)
        end
    end,

    ['megaphone'] = function(playerId)
        if Config.Megaphone?.enabled then
            TriggerClientEvent('p_policejob/client/megaphone/use', playerId)
        end
    end,

    ['nightvision'] = function(playerId)
        if Config.SmallItems?.NightVision?.enabled then
            TriggerClientEvent('p_policejob/client/smallitems/nightvision/use', playerId)
        end
    end,

    ['thermalvision'] = function(playerId)
        if Config.SmallItems?.ThermalVision?.enabled then
            TriggerClientEvent('p_policejob/client/smallitems/thermalvision/use', playerId)
        end
    end,

    ['battering_ram'] = function(playerId)
        if Config.BatteringRam?.enabled then
            TriggerClientEvent('p_policejob/client/batteringram/use', playerId)
        end
    end,

    ['spikestrip'] = function(playerId)
        if Config.Objects?.SpikeStrip?.enabled then
            TriggerClientEvent('p_policejob/useSpikeStrip', playerId)
        end
    end,

    -- itemData shape differs per framework (QB passes the item table with
    -- info/slot, ESX variants pass the item name or a data table) - the
    -- export resolves the photo url from whatever it gets.
    ['photo'] = function(playerId, itemData)
        if Config.Camera?.Enabled then
            exports[GetCurrentResourceName()]:usePhotoItem(playerId, itemData)
        end
    end,
}

CreateThread(function()
    while not Bridge?.Framework do
        Citizen.Wait(500)
    end

    if Bridge.Framework.registerItem then
        for itemName, callback in pairs(Editable.UsableItems) do
            Bridge.Framework.registerItem(itemName, callback)
        end
        for itemName, itemData in pairs(Config?.Vests or {}) do
            Bridge.Framework.registerItem(itemName, function(playerId)
                TriggerClientEvent('p_policejob/use_vest/' .. itemName, playerId)
            end)
        end
        Bridge.Debug('Registered usable items')
    end
end)

--- Puts a police player on / off duty: the duty points and the boss PC
--- "Force clock out" (modules/duty) both go through here.
---@param playerId number
---@param state boolean
---@return boolean
function Editable:setDuty(playerId, state)
    local _source = playerId
    local job = PlayerCache.getJob(_source)
    if not job or not Config.Jobs[job.name] then return false end
    state = state and true or false

    -- ox_core / ND_Core have no duty state in p_bridge (always on duty)
    if Bridge.Framework.SetJobDuty then Bridge.Framework.SetJobDuty(_source, state) end
    PlayerCache.invalidate(_source, true)
    lib.notify(_source, { title = locale(state and 'duty_on' or 'duty_off'), type = 'success' })

    -- Lets the wardrobe restore private clothes when going off duty
    -- (Config.Wardrobe.RestoreClothesOffDuty).
    TriggerClientEvent('p_policejob/client/wardrobe/dutyChanged', _source, state)

    -- One server-side event for integrations instead of each of them
    -- re-resolving the player through the framework.
    TriggerEvent('p_policejob:dutyChanged', _source, state, job)
    return true
end

RegisterNetEvent('p_policejob/server/toggleDuty', function(state)
    Editable:setDuty(source, state)
end)

---@param src number
---@param message string
---@param msgType? string
local function commandReply(src, message, msgType)
    if src == 0 then
        lib.print.info(message)
    else
        lib.notify(src, { title = message, type = msgType or 'inform' })
    end
end

lib.addCommand('callsign', {
    help = 'Set your unit callsign',
    params = {
        { name = 'callsign', type = 'string', help = 'New callsign (e.g. 1A-12)' }
    },
    restricted = false
}, function(src, args)
    local job = Bridge.Framework.getPlayerJob(src)
    if not job or not Config.Jobs[job.name] then
        commandReply(src, 'You are not a police officer', 'error')
        return
    end

    local callsign = args.callsign
    if #callsign < 1 or #callsign > 12 then
        commandReply(src, 'Callsign must be 1-12 characters long', 'error')
        return
    end

    if Bridge.Framework.setPlayerMetadata(src, 'callsign', callsign) then
        commandReply(src, ('Callsign set to %s'):format(callsign), 'success')
    else
        commandReply(src, 'Could not set your callsign', 'error')
    end
end)

lib.addCommand('grantlicense', {
    help = 'Grant a license to a player',
    params = {
        { name = 'target', type = 'playerId', help = 'Target player server ID' },
        { name = 'license', type = 'string', help = 'License name (e.g. weapon, drive)' }
    },
    restricted = 'group.admin'
}, function(src, args)
    if Bridge.Framework.checkPlayerLicense(args.target, args.license) then
        commandReply(src, 'Player already has this license', 'error')
        return
    end

    if Bridge.Framework.addPlayerLicense(args.target, args.license) then
        commandReply(src, ('License %s granted to [%s] %s'):format(args.license, args.target, Bridge.Framework.getPlayerName(args.target) or ''), 'success')
        lib.notify(args.target, { title = ('You received the %s license'):format(args.license), type = 'success' })
    else
        commandReply(src, 'Could not grant the license', 'error')
    end
end)

lib.addCommand('revokelicense', {
    help = 'Revoke a license from a player',
    params = {
        { name = 'target', type = 'playerId', help = 'Target player server ID' },
        { name = 'license', type = 'string', help = 'License name (e.g. weapon, drive)' }
    },
    restricted = 'group.admin'
}, function(src, args)
    if not Bridge.Framework.checkPlayerLicense(args.target, args.license) then
        commandReply(src, 'Player does not have this license', 'error')
        return
    end

    if Bridge.Framework.removePlayerLicense(args.target, args.license) then
        commandReply(src, ('License %s revoked from [%s] %s'):format(args.license, args.target, Bridge.Framework.getPlayerName(args.target) or ''), 'success')
        lib.notify(args.target, { title = ('Your %s license was revoked'):format(args.license), type = 'error' })
    else
        commandReply(src, 'Could not revoke the license', 'error')
    end
end)

lib.addCommand('migrate_police_data', {
    help = 'Migrate p_policejob_v2 database tables to v3',
    params = {},
    restricted = 'group.admin'
}, function(src)
    local ok, rows = pcall(MySQL.query.await, 'SELECT * FROM police_outfits')
    if not ok or not rows then
        commandReply(src, 'v2 table police_outfits was not found in the database', 'error')
        return
    end

    if #rows == 0 then
        commandReply(src, 'No outfits found in police_outfits, nothing to convert', 'inform')
        return
    end

    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `p_policejob_outfits` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `name` VARCHAR(64) NOT NULL,
            `job` VARCHAR(50) NOT NULL,
            `grades` JSON NOT NULL,
            `gender` VARCHAR(10) NOT NULL,
            `licenses` JSON DEFAULT NULL,
            `skin` LONGTEXT NOT NULL,
            `created_by` VARCHAR(100) NOT NULL,
            `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            INDEX `idx_job_gender` (`job`, `gender`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])

    local inserted, skipped = 0, 0
    for i = 1, #rows do
        local outfit = rows[i]
        local requirements = outfit.requirements or 'required_grade'

        local grades = {}
        if requirements ~= 'required_license' then
            for grade in pairs(json.decode(outfit.grade or '{}') or {}) do
                grades[#grades + 1] = tonumber(grade)
            end
            table.sort(grades)
        end

        local licenses = nil
        if (requirements == 'required_license' or requirements == 'required_both') and outfit.license and outfit.license ~= 'none' then
            licenses = {}
            for license in pairs(json.decode(outfit.license) or {}) do
                licenses[#licenses + 1] = license
            end
            table.sort(licenses)
            if #licenses == 0 then licenses = nil end
        end

        local exists = MySQL.scalar.await('SELECT id FROM p_policejob_outfits WHERE name = ? AND job = ? AND gender = ?', { outfit.label, outfit.job, outfit.gender })
        if exists then
            skipped = skipped + 1
        else
            MySQL.insert.await('INSERT INTO p_policejob_outfits (name, job, grades, gender, licenses, skin, created_by) VALUES (?, ?, ?, ?, ?, ?, ?)', {
                outfit.label,
                outfit.job,
                #grades > 0 and json.encode(grades) or '[]',
                outfit.gender,
                licenses and json.encode(licenses) or nil,
                outfit.skin,
                'v2 migration'
            })
            inserted = inserted + 1
        end
    end

    commandReply(src, ('Outfit conversion finished: %s converted, %s skipped (already converted)'):format(inserted, skipped), 'success')
end)
