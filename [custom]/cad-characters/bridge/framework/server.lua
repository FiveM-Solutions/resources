function Framework.GetAllCharacters(src)
    local discord = GetPlayerIdentifierByType(src, 'discord')
    local queue = (GetResourceState('cad-queue') == 'started') and exports['cad-queue']:GetPrio(discord) or {}
    local jobName = queue?.name or 'all'
    local characters = {}

    if GetResourceState('qbx_core') == 'started' then
        local license, license2 = GetPlayerIdentifierByType(src, 'license2'), GetPlayerIdentifierByType(src, 'license')
        local result = MySQL.query.await('SELECT citizenid, charinfo, job, money, metadata, position, last_updated FROM players WHERE license IN (?, ?)', { license, license2 })
        if result and result[1] then
            for _, v in pairs(result) do
                local job = (v.job and json.decode(v.job)) or { name = 'unemployed', label = 'Unemployed', grade = { name = 'None', level = 0 } }
                local charInfo = (v.charinfo and json.decode(v.charinfo)) or {}
                local money = (v.money and json.decode(v.money)) or { cash = 0, bank = 0 }
                local metadata = (v.metadata and json.decode(v.metadata)) or {}
                local position = (v.position and json.decode(v.position)) or nil
                local gender = (charInfo.gender == 1 or charInfo.gender == 'Male') and 'Male' or 'Female'
                characters[#characters+1] = {
                    id = v.citizenid,
                    firstName = charInfo.firstname or 'Unknown',
                    lastName = charInfo.lastname or 'Unknown',
                    gender = gender,
                    dateOfBirth = charInfo.birthdate or '01-01-1990',
                    nationality = charInfo.nationality or 'Unknown',
                    job = job.name,
                    jobLabel = job.label or 'Unemployed',
                    jobGrade = job.grade and job.grade.name or 'None',
                    cash = money.cash or 0,
                    bank = money.bank or 0,
                    health = metadata.health or 100,
                    armour = metadata.armor or 0,
                    isJailed = metadata.ishandsup or false, -- Placeholder for jail status if not present
                    isLocked = (jobName ~= 'all' and job.name ~= jobName),
                    position = position,
                    lastPlayed = v.last_updated,
                    playTime = metadata.playtime or metadata.playTime,
                    skinData = Clothing.GetSkinData(v.citizenid),
                }
            end
        end
        return characters
    end

    if GetResourceState('qb-core') == 'started' and GetResourceState('qbx_core') == 'missing' then
        local license = GetPlayerIdentifierByType(src, 'license')
        local result = MySQL.query.await('SELECT citizenid, charinfo, job, money, metadata, position, last_updated FROM players WHERE license = ?', { license })
        if result and result[1] then
            for _, v in pairs(result) do
                local job = (v.job and json.decode(v.job)) or { name = 'unemployed', label = 'Unemployed', grade = { name = 'None', level = 0 } }
                local charInfo = (v.charinfo and json.decode(v.charinfo)) or {}
                local money = (v.money and json.decode(v.money)) or { cash = 0, bank = 0 }
                local metadata = (v.metadata and json.decode(v.metadata)) or {}
                local position = (v.position and json.decode(v.position)) or nil
                local gender = (charInfo.gender == 1 or charInfo.gender == 'Male') and 'Male' or 'Female'
                characters[#characters+1] = {
                    id = v.citizenid,
                    firstName = charInfo.firstname or 'Unknown',
                    lastName = charInfo.lastname or 'Unknown',
                    gender = gender,
                    dateOfBirth = charInfo.birthdate or '01-01-1990',
                    nationality = charInfo.nationality or 'Unknown',
                    job = job.name,
                    jobLabel = job.label or 'Unemployed',
                    jobGrade = job.grade and job.grade.name or 'None',
                    cash = money.cash or 0,
                    bank = money.bank or 0,
                    health = metadata.health or 100,
                    armour = metadata.armor or 0,
                    isJailed = metadata.ishandsup or false, -- Placeholder for jail status if not present
                    isLocked = (jobName ~= 'all' and job.name ~= jobName),
                    position = position,
                    lastPlayed = v.last_updated,
                    playTime = metadata.playtime or metadata.playTime,
                    skinData = Clothing.GetSkinData(v.citizenid),
                }
            end
        end
        return characters
    end

    if GetResourceState('es_extended') == 'started' then
        local ESX = exports.es_extended:getSharedObject()
        local jobs = ESX.GetJobs()
        local identifier = ESX.GetIdentifier(src)
        local result = MySQL.query.await("SELECT identifier, job, job_grade, firstname, lastname, dateofbirth, sex, accounts, disabled, position, metadata FROM users WHERE identifier LIKE ?", { ("%s%%:%s"):format('char', identifier) })
        if result and result[1] then
            for _, v in pairs(result) do
                local accounts = (v.accounts and json.decode(v.accounts)) or {}
                local position = (v.position and json.decode(v.position)) or nil
                local metadata = (v.metadata and json.decode(v.metadata)) or {}
                local job = v.job or 'unemployed'
                local jobLabel = (jobs[job] and jobs[job].label) or job
                local jobGrade = (jobs[job] and jobs[job].grades[tostring(v.job_grade)] and jobs[job].grades[tostring(v.job_grade)].label) or 'None'
                local gender = (v.sex == 'm' or v.sex == 'Male') and 'Male' or 'Female'
                characters[#characters+1] = {
                    id = v.identifier,
                    firstName = v.firstname or 'Unknown',
                    lastName = v.lastname or 'Unknown',
                    gender = gender,
                    dateOfBirth = v.dateofbirth or '01-01-1990',
                    nationality = v.nationality or 'Unknown',
                    job = job,
                    jobLabel = jobLabel,
                    jobGrade = jobGrade,
                    cash = accounts.money or 0,
                    bank = accounts.bank or 0,
                    health = 100,
                    armour = 0,
                    isJailed = false,
                    isLocked = (jobName ~= 'all' and job ~= jobName) or (v.disabled and v.disabled ~= 0),
                    position = position,
                    playTime = metadata.playtime or metadata.playTime,
                    skinData = Clothing.GetSkinData(v.identifier),
                }
            end
        end
        return characters
    end

    return characters
end

function Framework.DeleteCharacter(src, identifier)
    if GetResourceState('qbx_core') == 'started' then
        exports.qbx_core:DeleteCharacter(identifier)
        return true
    end

    if GetResourceState('qb-core') == 'started' and GetResourceState('qbx_core') == 'missing' then
        exports['qb-core']:GetCoreObject({ 'Player' }).Player.DeleteCharacter(src, identifier)
        return true
    end

    if GetResourceState('es_extended') == 'started' then
        local tables = { users = "identifier" }
        local query = "DELETE FROM %s WHERE %s = ?"
        local queries = {}
        local count = 0

        for table, column in pairs(tables) do
            count += 1
            queries[count] = { query = query:format(table, column), values = { identifier } }
        end

        MySQL.transaction(queries, function(result)
            if result then
                print(locale('cli.char_deleted', GetPlayerName(src), src, identifier))
                return true
            end

            error("\n^1Transaction failed while trying to delete "..identifier.."^0")
        end)
        return true
    end

    return false
end

function Framework.GetPlayerFromId(src)
    if GetResourceState('qbx_core') == 'started' then
        local player = exports.qbx_core:GetPlayer(src)
        return player and {
            source = src,
            identifier = player.PlayerData.citizenid,
            lastlocation = player.PlayerData.position,
            firstName = player.PlayerData.charinfo.firstname,
            lastName = player.PlayerData.charinfo.lastname,
            isDead = player.PlayerData.metadata.isdead or player.PlayerData.metadata.inlaststand,
        }
    end

    if GetResourceState('qb-core') == 'started' and GetResourceState('qbx_core') == 'missing' then
        local player = exports['qb-core']:GetCoreObject({ 'Functions' }).Functions.GetPlayer(src)
        return player and {
            source = src,
            identifier = player.PlayerData.citizenid,
            lastlocation = player.PlayerData.position,
            firstName = player.PlayerData.charinfo.firstname,
            lastName = player.PlayerData.charinfo.lastname,
            isDead = player.PlayerData.metadata.isdead or player.PlayerData.metadata.inlaststand,
        }
    end

    if GetResourceState('es_extended') == 'started' then
        local player = exports.es_extended:getSharedObject().GetPlayerFromId(src)
        return player and {
            source = src,
            identifier = player.identifier,
            lastlocation = player.coords,
            firstName = player.firstName,
            lastName = player.lastName,
            isDead = player.dead
        }
    end
end

function Framework.GetLoadedInfo(src)
    if GetResourceState('qbx_core') == 'started' then
        local player = exports.qbx_core:GetPlayer(src)
        return player and {
            job = player.PlayerData.job,
            charinfo = player.PlayerData.charinfo,
            metadata = player.PlayerData.metadata
        }
    end

    if GetResourceState('qb-core') == 'started' and GetResourceState('qbx_core') == 'missing' then
        local player = exports['qb-core']:GetCoreObject({ 'Functions' }).Functions.GetPlayer(src)
        return player and {
            job = player.PlayerData.job,
            charinfo = player.PlayerData.charinfo,
            metadata = player.PlayerData.metadata
        }
    end

    if GetResourceState('es_extended') == 'started' then
        local player = exports.es_extended:getSharedObject().GetPlayerFromId(src)
        return player and {
            job = player.getJob(),
            metadata = player.getMeta()
        }
    end
end

function Framework.RemoveMoney(src, amount)
    if GetResourceState('qbx_core') == 'started' then
        local player = exports.qbx_core:GetPlayer(src)
        return player and player.Functions.RemoveMoney('cash', amount, 'clothing-store') or false
    end

    if GetResourceState('qb-core') == 'started' and GetResourceState('qbx_core') == 'missing' then
        local player = exports['qb-core']:GetCoreObject({ 'Functions' }).Functions.GetPlayer(src)
        return player and player.Functions.RemoveMoney('cash', amount, 'clothing-store') or false
    end

    if GetResourceState('es_extended') == 'started' then
        local player = exports.es_extended:getSharedObject().GetPlayerFromId(src)
        if not player then return false end
        if player.getMoney() < amount then return false end
        player.removeMoney(amount)
        return true
    end

    return false
end

function Framework.LoginPlayer(src, identifier, newData)
    if GetResourceState('qbx_core') == 'started' then
        local _data = nil
        if not identifier and newData then
            local license, license2 = GetPlayerIdentifierByType(src, 'license2'), GetPlayerIdentifierByType(src, 'license')
            local result = MySQL.query.await([[
                SELECT COALESCE(
                    (SELECT MIN(t1.cid) + 1
                    FROM players t1
                    LEFT JOIN players t2 ON t1.cid + 1 = t2.cid AND t2.license IN (?, ?)
                    WHERE t1.license IN (?, ?) AND t2.cid IS NULL),
                    1) AS next_cid;
            ]], { license, license2, license, license2 })
            local cid = 1
            if result and result[1] then
                cid = result[1].next_cid
            end
            _data = {}
            _data.cid = cid
            _data.charinfo = {
                firstname = newData.firstName,
                lastname = newData.lastName,
                nationality = newData.nationality,
                birthdate = newData.dateOfBirth,
                gender = newData.gender
            }
        end
        return exports.qbx_core:Login(src, identifier, _data)
    end

    if GetResourceState('qb-core') == 'started' and GetResourceState('qbx_core') == 'missing' then
        local QBCore = exports['qb-core']:GetCoreObject({ 'Functions', 'Player' })
        local _data = nil
        if not identifier and newData then
            local license = QBCore.Functions.GetIdentifier(src, 'license')
            local result = MySQL.query.await([[
                SELECT COALESCE(
                    (SELECT MIN(t1.cid) + 1
                    FROM players t1
                    LEFT JOIN players t2 ON t1.cid + 1 = t2.cid AND t2.license = ?
                    WHERE t1.license = ? AND t2.cid IS NULL),
                    1) AS next_cid;
            ]], { license, license })
            local cid = 1
            if result and result[1] then
                cid = result[1].next_cid
            end
            _data = {}
            _data.cid = cid
            _data.charinfo = {
                firstname = newData.firstName,
                lastname = newData.lastName,
                nationality = newData.nationality,
                birthdate = newData.dateOfBirth,
                gender = newData.gender
            }
        end
        return QBCore.Player.Login(src, identifier, _data)
    end

    if GetResourceState('es_extended') == 'started' then
        local ESX = exports.es_extended:getSharedObject()
        if not identifier then identifier = ESX.GetIdentifier(src) end
        ESX.Players[identifier] = true
        return ESX.Players[identifier]
    end
end

function Framework.DroppedPlayer(src, data)
    local reason = data.reason
    local coords = data.coords
    local sessionSeconds = data.playTime or 0
    local sessionMinutes = math.floor(sessionSeconds / 60)

    if GetResourceState('qbx_core') == 'started' then
        local player = exports.qbx_core:GetPlayer(src)
        if player then
            local current = player.PlayerData.metadata.playtime or 0
            player.Functions.SetMetaData('playtime', current + sessionMinutes)
        end
        return
    end

    if GetResourceState('qb-core') == 'started' and GetResourceState('qbx_core') == 'missing' then
        local player = exports['qb-core']:GetCoreObject({ 'Functions' }).Functions.GetPlayer(src)
        if player then
            local current = player.PlayerData.metadata.playtime or 0
            player.Functions.SetMetaData('playtime', current + sessionMinutes)
        end
        return
    end

    if GetResourceState('es_extended') == 'started' then
        local ESX = exports.es_extended:getSharedObject()
        local player = ESX.GetPlayerFromId(src)
        if player then
            local current = player.getMeta('playtime') or 0
            player.setMeta('playtime', current + sessionMinutes)
        end
        ESX.Players[ESX.GetIdentifier(src)] = nil
        return
    end
end

---Log a player out of their active character without disconnecting them
---@param src number
function Framework.LogoutPlayer(src)
    if GetResourceState('qbx_core') == 'started' then
        exports.qbx_core:Logout(src)
        return
    end

    if GetResourceState('qb-core') == 'started' and GetResourceState('qbx_core') == 'missing' then
        exports['qb-core']:GetCoreObject({ 'Player' }).Player.Logout(src)
        return
    end

    if GetResourceState('es_extended') == 'started' then
        local ESX = exports.es_extended:getSharedObject()
        local player = ESX.GetPlayerFromId(src)
        if player then
            ESX.Players[player.identifier] = nil
        end
        return
    end
end

if GetResourceState('qbx_core') == 'started' then
    RegisterNetEvent('qbx_core:server:playerLoggedOut', function(source)
        TriggerClientEvent('cad-characters:client:initiateMenu', source)
    end)
end

if GetResourceState('qb-core') ~= 'missing' and GetResourceState('qbx_core') == 'missing' then
    local QBCore = exports['qb-core']:GetCoreObject({ 'Commands' })

    QBCore.Commands.Add("logout", "Logout Player (Admin Only)", {}, false, function(source)
        local src = source
        QBCore.Player.Logout(src)
        SetTimeout(1500, function()
            TriggerClientEvent('cad-characters:client:initiateMenu', src)
        end)
    end, "admin")

    QBCore.Commands.Add("deletechar", 'Force Delete Player Character (God Only)', { { name = 'citizenid', help = 'Player\'s Citizenid' } }, false, function(source, args)
        if args and args[1] then
            QBCore.Player.ForceDeleteCharacter(tostring(args[1]))
            TriggerClientEvent("QBCore:Notify", source, 'Successfully deleted '..tostring(args[1]))
        else
            TriggerClientEvent("QBCore:Notify", source, 'Missing argument: citizenid', 'error')
        end
    end, "god")
end