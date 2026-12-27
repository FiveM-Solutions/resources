---@alias TextFormat 'identifier' | 'name_identifier' | 'name_ping' | 'name' | 'id' | 'citizenid' | 'character_name'
---@alias Framework 'qbx_core' | 'qb-core' | 'ox_core' | 'es_extended' | nil

---Finds which framework is running
---@return Framework
local function GetFramework()
    for _, name in ipairs({ 'qbx_core', 'qb-core', 'ox_core', 'es_extended' }) do
        if GetResourceState(name) == 'started' then return name end
    end
    return nil
end

---Builds the player text from a format
---@param playerSrc integer
---@param format TextFormat
---@return string
local function formatPlayerText(playerSrc, format)
    local playerId = tostring(playerSrc)
    local identifier = GetPlayerIdentifierByType(playerId, Config.UseIdentifier)

    if format == 'name_identifier' then
        return ('%s (%s)'):format(GetPlayerName(playerId), identifier or 'Could not load')
    elseif format == 'name_ping' then
        return ('%s (%d)'):format(GetPlayerName(playerId), GetPlayerPing(playerId))
    elseif format == 'name' then
        return GetPlayerName(playerId)
    elseif format == 'id' then
        return playerId
    elseif format == 'citizenid' then
        return GetCharacterId(playerSrc) or 'Unknown'
    elseif format == 'character_name' then
        return GetCharacterName(playerSrc) or GetPlayerName(playerId)
    end

    return identifier or 'Unknown'
end

---Text shown in the list
---@param playerSrc integer
---@param player? table Framework player data
---@return string
function GetText(playerSrc, player)
    return formatPlayerText(playerSrc, Config.TextFormat or 'identifier')
end

---Text shown above the head
---@param playerSrc integer
---@param player? table Framework player data
---@return string
function GetTextOverHead(playerSrc, player)
    return formatPlayerText(playerSrc, Config.TextOverHeadFormat or 'id')
end

---Card color for a player (nil uses the default color)
---@param playerSrc integer
---@param player? table Framework player data
---@return string?
function GetPlayerColor(playerSrc, player)
    local src = tostring(playerSrc)

    -- Staff are red
    if IsPlayerAceAllowed(src, 'command') or IsPlayerAceAllowed(src, 'admin') then
        return '#DB0F0F'
    end

    -- Priority color from cad-queue (use the same identifier type there)
    if GetResourceState('cad-queue') == 'started' then
        local identifier = GetPlayerIdentifierByType(src, Config.UseIdentifier)
        local prio = exports['cad-queue']:GetPrio(identifier) ---@type { label: string, name: string, points: number }?
        if not prio then return nil end
        if prio.name == 'police' then return '#06214C' end
        if prio.name == 'ambulance' then return '#DE264F' end
    end

    return nil
end

---@type table<string, string>
local cachedImages = {}

---Gets the avatar url from Steam or Discord
---@param playerSrc integer
---@param player? table Framework player data
---@return string|false
function GetImage(playerSrc, player)
    local identifier = GetPlayerIdentifierByType(tostring(playerSrc), Config.UseIdentifier)
    if not identifier then return false end
    if cachedImages[identifier] then return cachedImages[identifier] end

    local id = select(2, string.strsplit(':', identifier))
    if not id then return false end

    local p = promise.new()
    local done = false

    ---@param url? string
    local function finish(url)
        if done then return end
        done = true
        p:resolve(url)
    end

    if Config.UseIdentifier == 'steam' then
        local url = ('http://api.steampowered.com/ISteamUser/GetPlayerSummaries/v0002/?key=%s&steamids=%s')
            :format(Config.SteamAPIKey, tonumber(id, 16))
        PerformHttpRequest(url, function(status, response)
            local ok, body = pcall(json.decode, response or '')
            local info = ok and body and body.response and body.response.players and body.response.players[1]
            finish(status == 200 and info and info.avatarmedium or nil)
        end, 'GET', '', { ['Content-Type'] = 'application/json' })
    elseif Config.UseIdentifier == 'discord' then
        PerformHttpRequest(('https://discord.com/api/v10/users/%s'):format(id), function(_, response)
            local ok, body = pcall(json.decode, response or '')
            if ok and body and body.id and body.avatar then
                finish(('https://cdn.discordapp.com/avatars/%s/%s'):format(body.id, body.avatar))
            else
                finish(nil)
            end
        end, 'GET', '', {
            ['Content-Type'] = 'application/json',
            ['Authorization'] = ('Bot %s'):format(Config.DiscordBotToken)
        })
    else
        return false
    end

    -- Do not wait longer than 2 seconds
    SetTimeout(2000, function() finish(nil) end)

    local url = Citizen.Await(p)
    if url then cachedImages[identifier] = url end
    return url or false
end

---All loaded players from the framework
---@return table<integer|string, table>
function GetAllPlayers()
    local framework = GetFramework()

    if framework == 'qbx_core' then
        return exports.qbx_core:GetQBPlayers()
    elseif framework == 'qb-core' then
        return exports['qb-core']:GetCoreObject().Functions.GetQBPlayers()
    elseif framework == 'ox_core' then
        local Ox = require '@ox_core.lib.init'
        return Ox.GetPlayers()
    elseif framework == 'es_extended' then
        return exports.es_extended:getSharedObject().GetExtendedPlayers()
    end

    -- No framework: use everyone online
    local players = {}
    for _, src in ipairs(GetPlayers()) do
        players[tonumber(src)] = false
    end
    return players
end

---Counts on duty players for each job in Config.Jobs
---@return table<string, integer>?
function GetJobCounts()
    local framework = GetFramework()
    local jobCounts = {} ---@type table<string, integer>

    if framework == 'qbx_core' or framework == 'qb-core' then
        for _, player in pairs(GetAllPlayers()) do
            local job = player.PlayerData.job
            if Config.Jobs[job.name] and job.onduty then
                jobCounts[job.name] = (jobCounts[job.name] or 0) + 1
            end
        end
    elseif framework == 'ox_core' then
        local Ox = require '@ox_core.lib.init'
        for name in pairs(Config.Jobs) do
            jobCounts[name] = Ox.GetGroupActivePlayers(name) or 0
        end
    elseif framework == 'es_extended' then
        local ESX = exports.es_extended:getSharedObject()
        for name in pairs(Config.Jobs) do
            jobCounts[name] = ESX.GetNumPlayers('job', name)
        end
    else
        return nil
    end

    return jobCounts
end

---Character id from the framework
---@param playerSrc integer
---@return string?
function GetCharacterId(playerSrc)
    local framework = GetFramework()

    if framework == 'qbx_core' then
        local player = exports.qbx_core:GetPlayer(playerSrc)
        return player and player.PlayerData.citizenid or nil
    elseif framework == 'qb-core' then
        local player = exports['qb-core']:GetCoreObject().Functions.GetPlayer(playerSrc)
        return player and player.PlayerData.citizenid or nil
    elseif framework == 'es_extended' then
        local player = exports.es_extended:getSharedObject().GetPlayerFromId(playerSrc)
        return player and player.identifier or nil
    elseif framework == 'ox_core' then
        local Ox = require '@ox_core.lib.init'
        local player = Ox.GetPlayer(playerSrc)
        return player and tostring(player.charId) or nil
    end

    return nil
end

---Character first and last name from the framework
---@param playerSrc integer
---@return string?
function GetCharacterName(playerSrc)
    local framework = GetFramework()

    if framework == 'qbx_core' or framework == 'qb-core' then
        local player = framework == 'qbx_core'
            and exports.qbx_core:GetPlayer(playerSrc)
            or exports['qb-core']:GetCoreObject().Functions.GetPlayer(playerSrc)
        local info = player and player.PlayerData.charinfo
        return info and ('%s %s'):format(info.firstname, info.lastname) or nil
    elseif framework == 'es_extended' then
        local player = exports.es_extended:getSharedObject().GetPlayerFromId(playerSrc)
        return player and player.getName() or nil
    elseif framework == 'ox_core' then
        local Ox = require '@ox_core.lib.init'
        local player = Ox.GetPlayer(playerSrc)
        if not player then return nil end
        local first = player.get and player.get('firstName') or player.firstName
        local last = player.get and player.get('lastName') or player.lastName
        return first and ('%s %s'):format(first, last or '') or nil
    end

    return nil
end

-- Tell the playerlist when a player has loaded
local framework = GetFramework()

if framework == 'qbx_core' or framework == 'qb-core' then
    AddEventHandler('QBCore:Server:PlayerLoaded', function(player)
        TriggerEvent('cad-playerlist:playerLoaded', player.PlayerData.source, player)
    end)
elseif framework == 'es_extended' then
    AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
        TriggerEvent('cad-playerlist:playerLoaded', playerId, xPlayer)
    end)
elseif framework == 'ox_core' then
    local Ox = require '@ox_core.lib.init'
    AddEventHandler('ox:playerLoaded', function(playerId)
        TriggerEvent('cad-playerlist:playerLoaded', playerId, Ox.GetPlayer(playerId))
    end)
else
    AddEventHandler('playerJoining', function()
        TriggerEvent('cad-playerlist:playerLoaded', source, nil)
    end)
end
