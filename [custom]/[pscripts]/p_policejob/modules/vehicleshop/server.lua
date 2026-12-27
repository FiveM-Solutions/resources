if not Config?.VehicleShop?.Enabled then return end

local function generatePlate()
    local chars = 'ABCDEFGHJKLMNPRSTUVWXYZ0123456789'
    local plate = ''

    for _ = 1, 100 do
        plate = ''
        for _ = 1, 8 do
            local idx = math.random(1, #chars)
            plate = plate .. chars:sub(idx, idx)
        end

        local query = 'SELECT plate FROM owned_vehicles WHERE plate = ?'
        if GetResourceState('es_extended') ~= 'started' then
            query = 'SELECT plate FROM player_vehicles WHERE plate = ?'
        end

        local exists = MySQL.single.await(query, { plate })
        if not exists then
            return plate
        end
    end

    return ('P%s'):format(os.time() % 10000000)
end

local function getVehicleById(vehicleId)
    for category, vehicles in pairs(Config.VehicleShop.Vehicles) do
        for _, vehicle in ipairs(vehicles) do
            if vehicle.id == vehicleId then
                return vehicle, category
            end
        end
    end
    return nil
end

local function validatePurchase(source, shopName, vehicleId)
    local playerJob = Bridge.Framework.getPlayerJob(source)
    if not playerJob then
        return false, locale('vehicle_shop_no_job')
    end

    local shopData = Config.DepartmentData.vehicleShops[shopName]
    if not shopData then
        return false, locale('vehicle_shop_invalid_shop')
    end

    local minGrade = Config.Jobs[playerJob.name]
    if minGrade == nil then
        return false, locale('vehicle_shop_no_access')
    end

    if playerJob.grade < minGrade then
        return false, locale('vehicle_shop_rank_too_low')
    end

    local vehicleData = getVehicleById(vehicleId)
    if not vehicleData then
        return false, locale('vehicle_shop_vehicle_not_found')
    end

    local jobAllowed = false
    for _, allowedJob in ipairs(vehicleData.allowedJobs) do
        if allowedJob == playerJob.name then
            jobAllowed = true
            break
        end
    end

    if not jobAllowed then
        return false, locale('vehicle_shop_job_no_access')
    end

    local requiredGrade = vehicleData.allowedGrades[playerJob.name]
    if requiredGrade and playerJob.grade < requiredGrade then
        return false, locale('vehicle_shop_rank_too_low_vehicle')
    end

    return true, vehicleData, playerJob
end

-- Players browsing a shop get a private routing bucket so the preview vehicle
-- is theirs alone. The server only grants it next to a shop the player may use
-- and remembers the bucket they came from, so a client can neither hide in a
-- private bucket anywhere nor use "leave shop" to escape another bucket.
local SHOP_RANGE = 25.0
local shopBuckets = {} -- [source] = bucket the player was in before opening the shop

local function nearShop(source, shopData)
    local pos = shopData.ped and shopData.ped.coords or shopData.vehicleSpawn or (shopData.blip and shopData.blip.coords)
    if not pos then return true end
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then return false end
    return #(GetEntityCoords(ped) - vec3(pos.x, pos.y, pos.z)) <= SHOP_RANGE
end

local function canUseShop(source, shopName)
    local shopData = type(shopName) == 'string' and Config.DepartmentData.vehicleShops[shopName]
    if not shopData then return false end
    if not PlayerCache.canPolice(source, shopData.allowedJobs or Config.Jobs) then return false end
    return nearShop(source, shopData)
end

RegisterNetEvent('p_policejob/vehicleshop/setBucket', function(state, shopName)
    local _source = source
    if state then
        if shopBuckets[_source] ~= nil or not canUseShop(_source, shopName) then return end
        shopBuckets[_source] = GetPlayerRoutingBucket(_source)
        SetPlayerRoutingBucket(_source, _source + 1000)
    else
        local previous = shopBuckets[_source]
        if previous == nil then return end
        shopBuckets[_source] = nil
        SetPlayerRoutingBucket(_source, previous)
    end
end)

AddEventHandler('playerDropped', function()
    shopBuckets[source] = nil
end)

-- Society purchases (Config.VehicleShop.Society): officers below boss grade send a request
-- that a boss approves (/vehiclerequests or the action menu); the money comes from the society.
local requests, nextRequest = {}, 0

local function isBoss(src, job)
    local grades = Config.BossMenu and Config.BossMenu.Grades
    local min = grades and grades[job.name]
    return min ~= nil and (tonumber(job.grade) or 0) >= min
end

local function notifyBosses(job, text)
    for _, sid in ipairs(GetPlayers()) do
        local pid = tonumber(sid)
        local pj = pid and PlayerCache.getJob(pid)
        if pj and pj.name == job and isBoss(pid, pj) then Bridge.Notify.showNotify(pid, text, 'inform') end
    end
end

local purchase

RegisterNetEvent('p_policejob/vehicleshop/purchase', function(data)
    local _source = source
    if type(data) ~= 'table' or not canUseShop(_source, data.shopName) then return end
    purchase(_source, data, {})
end)

purchase = function(_source, data, opts)

    local valid, vehicleData, playerJob = validatePurchase(_source, data.shopName, data.vehicleId)
    if not valid then
        Bridge.Debug(('[VehicleShop] Player %s purchase rejected: %s'):format(_source, tostring(vehicleData)))
        TriggerClientEvent('p_policejob/vehicleshop/purchaseFailed', _source, vehicleData)
        return
    end

    local price = vehicleData.price
    local paymentMethod = data.paymentMethod or 'bank'
    local SOC = Config.VehicleShop.Society

    if paymentMethod == 'society' then
        if not SOC or not SOC.enabled or not (Bridge.Society and Bridge.Society.removeMoney) then return end
        if not opts.approved then
            if not isBoss(_source, playerJob) then
                -- a request for a boss to approve
                nextRequest = nextRequest + 1
                requests[nextRequest] = {
                    id = nextRequest, src = _source, identifier = Bridge.Framework.getUniqueId(_source),
                    name = Bridge.Framework.getPlayerName(_source), job = playerJob.name,
                    shopName = data.shopName, vehicleId = data.vehicleId, label = vehicleData.name, price = price, at = os.time(),
                }
                notifyBosses(playerJob.name, locale('vehicleshop_request_new', requests[nextRequest].name, vehicleData.name, price))
                Bridge.Notify.showNotify(_source, locale('vehicleshop_request_sent'), 'success')
                Police.log(_source, 'vehicleshop', ('Requested %s ($%d) from the society'):format(vehicleData.name, price))
                return
            end
            if price > 0 and not Bridge.Society.removeMoney(_source, playerJob.name, price) then
                TriggerClientEvent('p_policejob/vehicleshop/purchaseFailed', _source, locale('boss_not_enough_society'))
                return
            end
        end
    else
        local playerMoney = Bridge.Framework.getMoney(_source)
        -- the accounts table uses 'money' for cash; the NUI sends 'cash'/'bank'
        local accountKey = paymentMethod == 'cash' and 'money' or paymentMethod

        if not playerMoney or (playerMoney[accountKey] or 0) < price then
            TriggerClientEvent('p_policejob/vehicleshop/purchaseFailed', _source, locale('not_enough_money'))
            return
        end

        if price > 0 then
            Bridge.Framework.removeMoney(_source, paymentMethod, price)
        end
    end

    local plate = generatePlate()
    local identifier = Bridge.Framework.getUniqueId(_source)
    local armorMod = nil
    if vehicleData.armor then
        armorMod = math.max(0, math.min(4, math.floor(vehicleData.armor)))
    end
    local vehicleMods = {
        model = joaat(vehicleData.model),
        plate = plate,
        fuelLevel = 100.0,
        engineHealth = 1000.0,
        bodyHealth = 1000.0,
        modArmor = armorMod,
    }

    local insertSuccess = false

    -- With Config.Garage.PerDepartment the purchase is bound to the shop's
    -- garage (set `garage = '<garageKey>'` on the vehicleShops map entry).
    local shopData = Config.DepartmentData.vehicleShops[data.shopName]
    local shopGarage = nil
    if Config.Garage and Config.Garage.PerDepartment and shopData and type(shopData.garage) == 'string' then
        shopGarage = shopData.garage
    end

    if GetResourceState('es_extended') == 'started' then
        local columns = 'owner, plate, vehicle, stored, type, job'
        local values = '?, ?, ?, ?, ?, ?'
        local params = {
            identifier,
            plate,
            json.encode(vehicleMods),
            1,
            'car',
            playerJob.name
        }
        if shopGarage then
            columns = columns .. ', garage'
            values = values .. ', ?'
            params[#params + 1] = shopGarage
        end

        local id = MySQL.insert.await(('INSERT INTO owned_vehicles (%s) VALUES (%s)'):format(columns, values), params)
        insertSuccess = id ~= nil
    else
        local xPlayer = Bridge.Framework.getPlayerById(_source)
        if xPlayer then
            local columns = 'license, citizenid, vehicle, hash, mods, plate, fuel, engine, body, state, job'
            local values = '?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?'
            local params = {
                xPlayer.PlayerData.license,
                xPlayer.PlayerData.citizenid or identifier,
                vehicleData.model,
                joaat(vehicleData.model),
                json.encode(vehicleMods),
                plate,
                100.0,
                1000.0,
                1000.0,
                1,
                playerJob.name
            }
            if shopGarage then
                columns = columns .. ', garage'
                values = values .. ', ?'
                params[#params + 1] = shopGarage
            end

            local id = MySQL.insert.await(('INSERT INTO player_vehicles (%s) VALUES (%s)'):format(columns, values), params)
            insertSuccess = id ~= nil
        end
    end

    if not insertSuccess then
        if price > 0 then
            if paymentMethod == 'society' then
                Bridge.Society.addMoney(_source, playerJob.name, price)
            else
                Bridge.Framework.addMoney(_source, paymentMethod, price)
            end
        end
        Bridge.Debug(('[VehicleShop] Player %s purchase DB insert failed (model=%s plate=%s)'):format(_source, vehicleData.model, plate))
        TriggerClientEvent('p_policejob/vehicleshop/purchaseFailed', _source, locale('vehicle_shop_database_error'))
        return
    end

    TriggerClientEvent('p_policejob/vehicleshop/purchaseSuccess', _source, {
        shopName = data.shopName,
        model = vehicleData.model,
        plate = plate,
        price = price,
        mods = vehicleMods
    })

    Bridge.Debug(('[VehicleShop] Player %s bought %s (plate=%s, $%s)'):format(_source, vehicleData.model, plate, price))
    Bridge.Notify.showNotify(_source, locale('vehicle_bought', price), 'success')
    return true
end

lib.callback.register('p_policejob/server/vehicleshop/requests', function(source)
    local job = PlayerCache.getJob(source)
    if not job or not isBoss(source, job) then return nil end
    local out = {}
    for _, r in pairs(requests) do
        if r.job == job.name then out[#out + 1] = { id = r.id, name = r.name, label = r.label, price = r.price, at = r.at } end
    end
    table.sort(out, function(a, b) return a.id < b.id end)
    return out
end)

lib.callback.register('p_policejob/server/vehicleshop/decide', function(source, id, approve)
    local job = PlayerCache.getJob(source)
    local r = requests[tonumber(id) or -1]
    if not job or not r or r.job ~= job.name or not isBoss(source, job) then return false end
    requests[r.id] = nil
    if not approve then
        if GetPlayerName(r.src) then Bridge.Notify.showNotify(r.src, locale('vehicleshop_request_denied', r.label), 'error') end
        Police.log(source, 'vehicleshop', ('Denied %s for %s'):format(r.label, r.name))
        return true
    end
    -- the vehicle is registered to the requester, who has to be online
    if not GetPlayerName(r.src) or Bridge.Framework.getUniqueId(r.src) ~= r.identifier then
        Bridge.Notify.showNotify(source, locale('player_not_found'), 'error')
        return false
    end
    if r.price > 0 and not Bridge.Society.removeMoney(source, job.name, r.price) then
        Bridge.Notify.showNotify(source, locale('boss_not_enough_society'), 'error')
        requests[r.id] = r
        return false
    end
    if not purchase(r.src, { shopName = r.shopName, vehicleId = r.vehicleId, paymentMethod = 'society' }, { approved = true }) then
        if r.price > 0 then Bridge.Society.addMoney(source, job.name, r.price) end
        return false
    end
    Bridge.Notify.showNotify(r.src, locale('vehicleshop_request_approved', r.label), 'success')
    Police.log(source, 'vehicleshop', ('Approved %s ($%d) for %s'):format(r.label, r.price, r.name))
    return true
end)

AddEventHandler('playerDropped', function()
    local src = source
    for id, r in pairs(requests) do if r.src == src then requests[id] = nil end end
end)

exports('GetVehicleShopVehicles', function()
    return Config.VehicleShop.Vehicles
end)

exports('GetVehicleShopShops', function()
    return Config.DepartmentData.vehicleShops
end)
