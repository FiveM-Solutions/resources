if not Config?.Garage?.Enabled then return end

local isESX = GetResourceState('es_extended') == 'started'

CreateThread(function()
    while not MySQL?.ready do
        Citizen.Wait(100)
    end

    local tbl = isESX and 'owned_vehicles' or 'player_vehicles'

    local cols = MySQL.query.await(("SHOW COLUMNS FROM `%s` LIKE 'job'"):format(tbl))
    if not cols or #cols == 0 then
        MySQL.query.await(("ALTER TABLE `%s` ADD COLUMN `job` VARCHAR(50) NULL DEFAULT NULL"):format(tbl))
    end

    -- Which garage/department a job vehicle belongs to (Config.Garage.PerDepartment).
    local garageCol = MySQL.query.await(("SHOW COLUMNS FROM `%s` LIKE 'garage'"):format(tbl))
    if not garageCol or #garageCol == 0 then
        MySQL.query.await(("ALTER TABLE `%s` ADD COLUMN `garage` VARCHAR(50) NULL DEFAULT NULL"):format(tbl))
    end

    -- Parked vehicles (Config.Garage.ShowParked): '<garageKey>:<spotIndex>' of
    -- the parkingSpots bay a stored vehicle is shown on. NULL = not parked.
    if Config.Garage.ShowParked then
        local parkCol = MySQL.query.await(("SHOW COLUMNS FROM `%s` LIKE 'parking_spot'"):format(tbl))
        if not parkCol or #parkCol == 0 then
            MySQL.query.await(("ALTER TABLE `%s` ADD COLUMN `parking_spot` VARCHAR(64) NULL DEFAULT NULL"):format(tbl))
        end
    end
end)

-- ── Parked vehicles helpers ────────────────────────────────────────────────
-- Column names differ per framework; everything below goes through this map.
local T
if isESX then
    T = { tbl = 'owned_vehicles', owner = 'owner', stored = 'stored', props = 'vehicle' }
else
    T = { tbl = 'player_vehicles', owner = 'citizenid', stored = 'state', props = 'mods' }
end

local function parkingEnabled(garageData)
    return Config.Garage.ShowParked == true and garageData ~= nil and not garageData.spawnerMode
        and type(garageData.parkingSpots) == 'table' and #garageData.parkingSpots > 0
end

local function parkedShared()
    return Config.Garage.ParkedVisibility == 'job'
end

local function parseSpot(value)
    if type(value) ~= 'string' then return nil end
    local g, idx = value:match('^(.+):(%d+)$')
    if not g then return nil end
    return g, tonumber(idx)
end

-- A stored value is valid when it points at an existing bay of a garage that has parking on.
local function spotValid(value)
    local g, idx = parseSpot(value)
    if not g then return false end
    local garageData = Config.DepartmentData.garages[g]
    return parkingEnabled(garageData) and idx >= 1 and idx <= #garageData.parkingSpots
end

local function getOwnerId(source, identifier)
    if isESX then return identifier end
    local xPlayer = Bridge.Framework.getPlayerById(source)
    return xPlayer and xPlayer.PlayerData and xPlayer.PlayerData.citizenid or identifier
end

local function decodeProps(value)
    if type(value) == 'table' then return value end
    if type(value) == 'string' then return json.decode(value) or {} end
    return {}
end

local function broadcastParked(garageName)
    if garageName then
        TriggerClientEvent('p_policejob/garage/parkedChanged', -1, garageName)
    end
end

-- Spots are allocated per "group": the owner (ParkedVisibility = 'own', each
-- officer sees only their own cars so everyone gets every bay) or the job
-- ('job', a shared fleet where all officers see the same cars).
local spotLocks = {}
local function groupOf(ownerId, jobName)
    if parkedShared() then return 'job', jobName end
    return T.owner, ownerId
end

local function usedSpots(garageName, groupCol, groupVal, excludePlate)
    local used = {}
    local rows = MySQL.query.await(('SELECT parking_spot FROM %s WHERE %s = ? AND %s = 1 AND parking_spot LIKE ? AND plate <> ?')
        :format(T.tbl, groupCol, T.stored), { groupVal, garageName .. ':%', excludePlate or '' }) or {}
    for _, row in ipairs(rows) do
        local g, idx = parseSpot(row.parking_spot)
        if g == garageName and idx then used[idx] = true end
    end
    return used
end

local function firstFree(garageData, used)
    for i = 1, #garageData.parkingSpots do
        if not used[i] then return i end
    end
    return nil
end

local function withSpotLock(key, fn)
    local waited = 0
    while spotLocks[key] and waited < 5000 do
        Wait(10)
        waited = waited + 10
    end
    spotLocks[key] = true
    local ok, a = pcall(fn)
    spotLocks[key] = nil
    if not ok then
        Bridge.Debug(('[Garage] parking error: %s'):format(tostring(a)))
        return nil
    end
    return a
end

-- Job/grade (+ allowedJobs with PerDepartment) check shared by the parked callbacks.
local function canUseGarage(source, garageName)
    local playerJob = Bridge.Framework.getPlayerJob(source)
    if not playerJob then return nil end
    local garageData = Config.DepartmentData.garages[garageName]
    if not garageData then return nil end
    if not PlayerCache.canPolice(source) then return nil end
    if Config.Garage.PerDepartment and garageData.allowedJobs then
        local allowedGrade = garageData.allowedJobs[playerJob.name]
        if allowedGrade == nil or playerJob.grade < allowedGrade then return nil end
    end
    return playerJob, garageData
end

local function getVehicleLabel(model)
    return model
end

-- Label of the certificate (bossmenu/server_certs.lua) a job vehicle needs and the player lacks, or nil.
-- Certs is nil when certifications are disabled.
local function missingCertLabel(source, cert)
    if not cert or not Certs or Certs.has(source, cert) then return nil end
    return Certs.label(cert)
end

-- `cert` configured for a job / preconfigured vehicle model the player's grade can take out here
local function jobVehicleCert(playerJob, garageData, model)
    for grade, list in pairs(garageData.vehicles and garageData.vehicles[playerJob.name] or {}) do
        local def = playerJob.grade >= grade and list[model]
        if type(def) == 'table' and def.cert then return def.cert end
    end
    for grade, list in pairs(garageData.preconfiguredVehicles and garageData.preconfiguredVehicles[playerJob.name] or {}) do
        if playerJob.grade >= grade then
            for _, vehDef in ipairs(list) do
                if vehDef.model == model and vehDef.cert then return vehDef.cert end
            end
        end
    end
end

-- Job vehicles are spawned by the client; it asks here first when certifications are on
lib.callback.register('p_policejob/garage/jobVehicleAllowed', function(source, garageName, model)
    local playerJob, garageData = canUseGarage(source, garageName)
    if not playerJob then return false end
    if not Certs then return true end
    return Certs.require(source, jobVehicleCert(playerJob, garageData, model))
end)

-- SQL fragment (starting with ' AND ...') restricting rows to the given garage
-- when Config.Garage.PerDepartment is enabled. A row is only hidden when its
-- garage value is a DIFFERENT p_policejob garage: NULL (legacy) and foreign
-- values written by other garage scripts stay visible everywhere.
local function garageScopeSql(garageName, params)
    if not Config.Garage.PerDepartment or not garageName then return '' end

    local keys, placeholders = {}, {}
    for key in pairs(Config.DepartmentData.garages or {}) do
        keys[#keys + 1] = key
        placeholders[#placeholders + 1] = '?'
    end
    if #keys == 0 then return '' end

    params[#params + 1] = garageName
    for _, key in ipairs(keys) do
        params[#params + 1] = key
    end

    return (' AND (garage IS NULL OR garage = ? OR garage NOT IN (%s))'):format(table.concat(placeholders, ', '))
end

lib.callback.register('p_policejob/garage/getVehicles', function(source, garageName)
    local _source = source
    local playerJob = Bridge.Framework.getPlayerJob(_source)
    if not playerJob then return {} end

    local garageData = Config.DepartmentData.garages[garageName]
    if not garageData then
        Bridge.Debug(('[Garage] getVehicles: unknown garage %s (player %s)'):format(tostring(garageName), _source))
        return {}
    end

    if not PlayerCache.canPolice(_source) then return {} end

    -- With PerDepartment the garage's allowedJobs (from the map file) is
    -- enforced too, so departments don't share each other's garages.
    if Config.Garage.PerDepartment and garageData.allowedJobs then
        local allowedGrade = garageData.allowedJobs[playerJob.name]
        if allowedGrade == nil or playerJob.grade < allowedGrade then return {} end
    end

    local identifier = Bridge.Framework.getUniqueId(_source)
    if not identifier then return {} end

    local vehicles = {}

    if not garageData.spawnerMode then
        local dbVehicles
        if isESX then
            local params = { identifier, playerJob.name }
            local scope = garageScopeSql(garageName, params)
            dbVehicles = MySQL.query.await([[
                SELECT plate, vehicle, stored FROM owned_vehicles
                WHERE owner = ? AND job = ?
            ]] .. scope, params)
        else
            local xPlayer = Bridge.Framework.getPlayerById(_source)
            if xPlayer then
                local params = { xPlayer.PlayerData.citizenid or identifier, playerJob.name }
                local scope = garageScopeSql(garageName, params)
                dbVehicles = MySQL.query.await([[
                    SELECT plate, vehicle, mods, state as stored FROM player_vehicles
                    WHERE citizenid = ? AND job = ?
                ]] .. scope, params)
            end
        end

        if dbVehicles then
            for _, row in ipairs(dbVehicles) do
                local mods = {}
                local vehicleField = isESX and row.vehicle or row.mods
                if vehicleField and type(vehicleField) == 'string' then
                    mods = json.decode(vehicleField) or {}
                elseif type(vehicleField) == 'table' then
                    mods = vehicleField
                end

                -- Prefer the real model name (QB stores it in `vehicle`); the
                -- properties blob's `model` is the joaat hash, and a stringified
                -- hash passed to lib.requestModel gets joaat'd again and fails.
                local modelName = ''
                if not isESX and type(row.vehicle) == 'string' and row.vehicle ~= '' and not tonumber(row.vehicle) then
                    modelName = row.vehicle
                elseif mods.model then
                    modelName = type(mods.model) == 'number' and tostring(mods.model) or mods.model
                elseif not isESX and row.vehicle then
                    modelName = row.vehicle
                end

                vehicles[#vehicles + 1] = {
                    plate = row.plate,
                    model = modelName,
                    label = getVehicleLabel(modelName),
                    stored = row.stored == 1,
                    isJobVehicle = false,
                    fuel = mods.fuelLevel or 100,
                    engine = mods.engineHealth or 1000,
                    body = mods.bodyHealth or 1000,
                }
            end
        end
    end

    if garageData.vehicles then
        local jobVehicles = garageData.vehicles[playerJob.name]
        if jobVehicles then
            local addedModels = {}
            for grade, gradeVehicles in pairs(jobVehicles) do
                if playerJob.grade >= grade then
                    for model, label in pairs(gradeVehicles) do
                        if not addedModels[model] then
                            addedModels[model] = true
                            -- label may be a table { label = 'Air-1', cert = 'air' } (bossmenu/server_certs.lua)
                            local def = type(label) == 'table' and label or { label = label }
                            vehicles[#vehicles + 1] = {
                                plate = '',
                                model = model,
                                label = def.label or getVehicleLabel(model),
                                cert = missingCertLabel(_source, def.cert),
                                stored = true,
                                isJobVehicle = true,
                                fuel = 100,
                                engine = 1000,
                                body = 1000,
                            }
                        end
                    end
                end
            end
        end
    end

    if garageData.preconfiguredVehicles then
        local jobVehicles = garageData.preconfiguredVehicles[playerJob.name]
        if jobVehicles then
            for grade, gradeVehicles in pairs(jobVehicles) do
                if playerJob.grade >= grade then
                    for _, vehDef in ipairs(gradeVehicles) do
                        if vehDef.model then
                            local props = vehDef.properties or {}
                            vehicles[#vehicles + 1] = {
                                plate = props.plate or '',
                                model = vehDef.model,
                                label = vehDef.label or getVehicleLabel(vehDef.model),
                                cert = missingCertLabel(_source, vehDef.cert),
                                stored = true,
                                isJobVehicle = true,
                                preconfigured = true,
                                properties = props,
                                fuel = props.fuelLevel or 100,
                                engine = props.engineHealth or 1000,
                                body = props.bodyHealth or 1000,
                            }
                        end
                    end
                end
            end
        end
    end

    return vehicles
end)

lib.callback.register('p_policejob/garage/takeOutVehicle', function(source, vehicleData, garageName)
    local _source = source
    local playerJob = Bridge.Framework.getPlayerJob(_source)
    if not playerJob then return nil end

    local identifier = Bridge.Framework.getUniqueId(_source)
    if not identifier then return nil end

    if garageName and not Config.DepartmentData.garages[garageName] then
        garageName = nil
    end

    Bridge.Debug(('[Garage] Player %s taking out vehicle plate=%s garage=%s'):format(_source, tostring(vehicleData and vehicleData.plate), tostring(garageName)))

    if type(vehicleData) ~= 'table' or vehicleData.plate == nil then return nil end

    -- With parked vehicles on, taking a car out also frees its parking bay
    local parkCols, parkClear = '', ''
    if Config.Garage.ShowParked then
        parkCols, parkClear = ', parking_spot', ', parking_spot = NULL'
    end

    local result
    if isESX then
        local params = { identifier, vehicleData.plate, playerJob.name }
        local scope = garageScopeSql(garageName, params)

        -- SELECT first with the garage scope: a vehicle assigned to another
        -- department's garage can't be taken out here.
        result = MySQL.single.await(([[
            SELECT vehicle%s FROM owned_vehicles
            WHERE owner = ? AND plate = ? AND job = ?
        ]]):format(parkCols) .. scope, params)
        if not result or not result.vehicle then return nil end

        MySQL.update.await(([[
            UPDATE owned_vehicles SET stored = 0%s
            WHERE owner = ? AND plate = ? AND job = ?
        ]]):format(parkClear), { identifier, vehicleData.plate, playerJob.name })

        -- A parked display copy of this car disappears for everyone nearby
        broadcastParked((parseSpot(result.parking_spot)))

        return json.decode(result.vehicle)
    else
        local xPlayer = Bridge.Framework.getPlayerById(_source)
        if xPlayer then
            local cid = xPlayer.PlayerData.citizenid or identifier
            local params = { cid, vehicleData.plate, playerJob.name }
            local scope = garageScopeSql(garageName, params)

            result = MySQL.single.await(([[
                SELECT mods%s FROM player_vehicles
                WHERE citizenid = ? AND plate = ? AND job = ?
            ]]):format(parkCols) .. scope, params)
            if not result or not result.mods then return nil end

            MySQL.update.await(([[
                UPDATE player_vehicles SET state = 0%s
                WHERE citizenid = ? AND plate = ? AND job = ?
            ]]):format(parkClear), { cid, vehicleData.plate, playerJob.name })

            broadcastParked((parseSpot(result.parking_spot)))

            return json.decode(result.mods)
        end
    end

    return nil
end)

RegisterNetEvent('p_policejob/garage/storeVehicle', function(data)
    local _source = source
    local playerJob = Bridge.Framework.getPlayerJob(_source)
    if not playerJob then return end

    if not data or not data.plate then return end

    Bridge.Debug(('[Garage] Player %s storing vehicle plate=%s garage=%s'):format(_source, data.plate, tostring(data.garageName)))

    local garageData = Config.DepartmentData.garages[data.garageName]
    if garageData and garageData.spawnerMode then
        local netId = data.netId
        if netId then
            local vehicle = NetworkGetEntityFromNetworkId(netId)
            if vehicle and vehicle ~= 0 then
                DeleteEntity(vehicle)
            end
        end
        TriggerClientEvent('p_policejob/garage/vehicleStored', _source, data.plate)
        return
    end

    local identifier = Bridge.Framework.getUniqueId(_source)
    if not identifier then return end

    local properties = data.properties
    local encodedProps = properties and json.encode(properties) or nil

    -- Flag the row stored BEFORE touching the entity: deleting the vehicle and
    -- then failing the DB update would leave it lost and stuck as "deployed".
    local updated = false

    -- With PerDepartment, storing also assigns the vehicle to this garage, so
    -- it only shows up here from now on (and legacy rows get bound over time).
    local assignGarage = Config.Garage.PerDepartment and garageData ~= nil and data.garageName or nil

    -- Parked vehicles: storing also gives the car a free bay of this garage
    -- (Config.Garage.ShowParked + the garage's parkingSpots). No free bay, or no
    -- parkingSpots -> parking_spot = NULL and the car is list-only. Bay choice and
    -- the row update run under one lock per group so two stores can't share a bay.
    local parkingOn = Config.Garage.ShowParked == true
    local canQuery = isESX or Bridge.Framework.getPlayerById(_source) ~= nil

    local exists = nil
    if canQuery then
        exists = MySQL.single.await(('SELECT plate, %s AS ownerId FROM %s WHERE plate = ? AND job = ?')
            :format(T.owner, T.tbl), { data.plate, playerJob.name })
    end

    local function writeRow(parkedValue)
        local sets, params = { T.stored .. ' = 1' }, {}
        if parkingOn then
            if parkedValue then
                sets[#sets + 1] = 'parking_spot = ?'
                params[#params + 1] = parkedValue
            else
                sets[#sets + 1] = 'parking_spot = NULL'
            end
        end
        if encodedProps then
            sets[#sets + 1] = T.props .. ' = ?'
            params[#params + 1] = encodedProps
        end
        if assignGarage then
            sets[#sets + 1] = 'garage = ?'
            params[#params + 1] = assignGarage
        end
        params[#params + 1] = data.plate
        params[#params + 1] = playerJob.name

        MySQL.update.await(('UPDATE %s SET %s WHERE plate = ? AND job = ?'):format(T.tbl, table.concat(sets, ', ')), params)
        updated = true
    end

    local parkedGarage = nil
    if exists then
        if parkingEnabled(garageData) and exists.ownerId then
            local groupCol, groupVal = groupOf(exists.ownerId, playerJob.name)
            withSpotLock(data.garageName .. '|' .. tostring(groupVal), function()
                local idx = firstFree(garageData, usedSpots(data.garageName, groupCol, groupVal, data.plate))
                local value = nil
                if idx then value = ('%s:%d'):format(data.garageName, idx) end
                writeRow(value)
            end)
            parkedGarage = data.garageName
        else
            writeRow(nil)
        end
    end

    local netId = data.netId
    local vehicle = netId and NetworkGetEntityFromNetworkId(netId) or nil

    if not updated then
        -- Job/preconfigured vehicles have no DB row; storing them just despawns.
        local isPolice = vehicle and vehicle ~= 0 and Entity(vehicle).state.isPoliceVehicle
        if not isPolice then
            Bridge.Debug(('[Garage] Player %s store rejected: plate %s not owned by job %s'):format(_source, data.plate, playerJob.name))
            Bridge.Notify.showNotify(_source, locale('garage_store_not_found'), 'error')
            return
        end
    end

    if vehicle and vehicle ~= 0 then
        DeleteEntity(vehicle)
    end

    TriggerClientEvent('p_policejob/garage/vehicleStored', _source, data.plate)
    broadcastParked(parkedGarage)
end)
-- ── Parked vehicles (Config.Garage.ShowParked) ─────────────────────────────
-- Stored vehicles of the requesting officer (ParkedVisibility = 'own') or of
-- their whole job ('job') that sit on a bay of this garage. Stored cars of the
-- officer that have no valid bay yet (stored before the feature, or the bay
-- config changed) get a free one here; beyond the bay count they stay list-only.
lib.callback.register('p_policejob/garage/getParked', function(source, garageName)
    if not Config.Garage.ShowParked or type(garageName) ~= 'string' then return {} end
    local playerJob, garageData = canUseGarage(source, garageName)
    if not playerJob or not parkingEnabled(garageData) then return {} end

    local identifier = Bridge.Framework.getUniqueId(source)
    if not identifier then return {} end
    local ownerId = getOwnerId(source, identifier)
    if not ownerId then return {} end

    local groupCol, groupVal = groupOf(ownerId, playerJob.name)

    local params = { ownerId, playerJob.name }
    local scope = garageScopeSql(garageName, params)
    local own = MySQL.query.await(('SELECT plate, parking_spot FROM %s WHERE %s = ? AND job = ? AND %s = 1')
        :format(T.tbl, T.owner, T.stored) .. scope, params) or {}

    local pending = {}
    for _, row in ipairs(own) do
        if not spotValid(row.parking_spot) then pending[#pending + 1] = row.plate end
    end
    if #pending > 0 then
        withSpotLock(garageName .. '|' .. tostring(groupVal), function()
            local used = usedSpots(garageName, groupCol, groupVal)
            for _, plate in ipairs(pending) do
                local idx = firstFree(garageData, used)
                if not idx then break end
                used[idx] = true
                MySQL.update.await(('UPDATE %s SET parking_spot = ? WHERE plate = ? AND %s = ? AND %s = 1')
                    :format(T.tbl, T.owner, T.stored), { ('%s:%d'):format(garageName, idx), plate, ownerId })
            end
        end)
    end

    -- QB keeps the spawn name in `vehicle`; ESX only has the props blob (model hash)
    local modelCol = ''
    if not isESX then modelCol = ', vehicle AS modelName' end

    local rows
    if parkedShared() then
        rows = MySQL.query.await(('SELECT plate, %s AS props, parking_spot, %s AS ownerId%s FROM %s WHERE job = ? AND %s = 1 AND parking_spot LIKE ?')
            :format(T.props, T.owner, modelCol, T.tbl, T.stored), { playerJob.name, garageName .. ':%' })
    else
        rows = MySQL.query.await(('SELECT plate, %s AS props, parking_spot, %s AS ownerId%s FROM %s WHERE %s = ? AND job = ? AND %s = 1 AND parking_spot LIKE ?')
            :format(T.props, T.owner, modelCol, T.tbl, T.owner, T.stored), { ownerId, playerJob.name, garageName .. ':%' })
    end

    local list, taken = {}, {}
    for _, row in ipairs(rows or {}) do
        local g, idx = parseSpot(row.parking_spot)
        if g == garageName and idx and garageData.parkingSpots[idx] and not taken[idx] then
            taken[idx] = true
            local props = decodeProps(row.props)
            local model = props.model
            if type(row.modelName) == 'string' and row.modelName ~= '' then model = row.modelName end
            if model then
                list[#list + 1] = {
                    plate = row.plate,
                    spot = idx,
                    model = model,
                    props = props,
                    mine = row.ownerId == ownerId,
                }
            end
        end
    end

    return list
end)

-- Take a parked car out from its bay. Everything is re-checked here: the
-- client only names the garage + plate. Only the owner may take it (same rule
-- as the list take-out), it must be stored on a bay of THIS garage, and the
-- player must stand near that bay. The UPDATE is conditional on stored = 1 so
-- two quick requests can't spawn the car twice.
lib.callback.register('p_policejob/garage/takeOutParked', function(source, garageName, plate)
    if not Config.Garage.ShowParked or type(garageName) ~= 'string' or type(plate) ~= 'string' then return nil end
    local playerJob, garageData = canUseGarage(source, garageName)
    if not playerJob or not parkingEnabled(garageData) then return nil end

    local identifier = Bridge.Framework.getUniqueId(source)
    if not identifier then return nil end
    local ownerId = getOwnerId(source, identifier)
    if not ownerId then return nil end

    local row = MySQL.single.await(('SELECT %s AS props, parking_spot FROM %s WHERE plate = ? AND %s = ? AND job = ? AND %s = 1')
        :format(T.props, T.tbl, T.owner, T.stored), { plate, ownerId, playerJob.name })
    if not row then return nil end

    local g, idx = parseSpot(row.parking_spot)
    local spot = idx and garageData.parkingSpots[idx]
    if g ~= garageName or not spot then return nil end

    local ped = GetPlayerPed(source)
    if not ped or ped == 0 or #(GetEntityCoords(ped) - vector3(spot.x, spot.y, spot.z)) > 15.0 then
        Bridge.Debug(('[Garage] Player %s parked take-out rejected: too far from %s bay %s'):format(source, garageName, idx))
        return nil
    end

    local affected = MySQL.update.await(('UPDATE %s SET %s = 0, parking_spot = NULL WHERE plate = ? AND %s = ? AND job = ? AND %s = 1')
        :format(T.tbl, T.stored, T.owner, T.stored), { plate, ownerId, playerJob.name })
    if not affected or affected < 1 then return nil end

    Bridge.Debug(('[Garage] Player %s took parked vehicle %s from %s bay %s'):format(source, plate, garageName, idx))
    broadcastParked(garageName)
    return { props = decodeProps(row.props), spot = idx }
end)

-- /garagespot (placement helper) is allowed with Bridge debug on, or with the
-- ace `p_policejob.garagespot` (or full `command` access).
lib.callback.register('p_policejob/garage/canRecordSpot', function(source)
    if Bridge.Config and Bridge.Config.Debug then return true end
    return IsPlayerAceAllowed(source, 'p_policejob.garagespot') or IsPlayerAceAllowed(source, 'command')
end)
