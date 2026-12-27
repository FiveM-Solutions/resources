---Channel membership (display roster) and strict server-side access control.
---Only members of a channel receive its roster deltas - no global broadcasts.
RadioServer = {
    channels = {}, -- [freq] = { [src] = name }
    memberOf = {}, -- [src] = freq
}

local channels = RadioServer.channels
local memberOf = RadioServer.memberOf

---Server-side access check. NEVER trusts client claims for restricted channels.
---@param src number
---@param freq number
---@return boolean
function RadioServer.canAccess(src, freq)
    local entry = Utils.channelEntry(freq)
    if not entry or (not entry.jobs and not entry.gangs) then
        return true
    end

    local player = Framework and Framework.getPlayer and Framework.getPlayer(src)
    if not player then
        -- Standalone fallback using Ace permissions if player object is absent
        if IsPlayerAceAllowed(src, 'command') or IsPlayerAceAllowed(src, 'radio.bypass') then
            return true
        end
        return false
    end

    local jobName = player.job and player.job.name
    local jobGrade = player.job and player.job.grade
    local onDuty = player.job and player.job.onDuty ~= false
    local gangName = player.gang and player.gang.name

    return Utils.canAccess(freq, jobName, onDuty, gangName, jobGrade)
end

local function sanitizeName(name, src)
    if type(name) == 'string' then
        name = name:gsub('[%c<>]', ''):match('^%s*(.-)%s*$'):sub(1, 24)
        if name ~= '' then return name end
    end
    return ('Unit %d'):format(src)
end

local function notifyMembers(freq, op, src, name)
    local members = channels[freq]
    if not members then return end
    for id in pairs(members) do
        if id ~= src then
            TriggerClientEvent('kael_radio:client:member', id, op, src, name)
        end
    end
end

function RadioServer.leave(src)
    local freq = memberOf[src]
    if not freq then return end
    memberOf[src] = nil

    local members = channels[freq]
    if not members then return end
    members[src] = nil
    if next(members) == nil then
        channels[freq] = nil
    else
        notifyMembers(freq, 'remove', src)
    end
end

---@return { id: number, name: string }[] roster of the joined channel
function RadioServer.join(src, freq, name)
    RadioServer.leave(src)
    name = sanitizeName(name, src)

    local members = channels[freq]
    if not members then
        members = {}
        channels[freq] = members
    end

    notifyMembers(freq, 'add', src, name)
    members[src] = name
    memberOf[src] = freq

    local roster = {}
    for id, memberName in pairs(members) do
        roster[#roster + 1] = { id = id, name = memberName }
    end
    return roster
end

function RadioServer.rename(src, name)
    local freq = memberOf[src]
    if not freq then return end
    name = sanitizeName(name, src)
    channels[freq][src] = name
    notifyMembers(freq, 'update', src, name)
end

function RadioServer.connected()
    local list = {}
    for src in pairs(memberOf) do list[#list + 1] = src end
    return list
end

---Validates current channel membership after job / gang / duty changes.
function RadioServer.recheckPlayer(src)
    local freq = memberOf[src]
    if not freq then return end
    if not RadioServer.canAccess(src, freq) then
        RadioServer.leave(src)
        TriggerClientEvent('kael_radio:client:leave', src, 'restricted')
        TriggerClientEvent('kael_radio:client:notify', src, 'channel_restricted', 'error')
    end
end

RegisterNetEvent('kael_radio:server:leave', function()
    RadioServer.leave(source)
end)

RegisterNetEvent('kael_radio:server:setName', function(name)
    RadioServer.rename(source, name)
end)

AddEventHandler('playerDropped', function()
    RadioServer.leave(source)
end)

---------------------------------------------------------------------------
-- Voice channel checks: blocks unauthorized joining directly via voice
---------------------------------------------------------------------------

local function registerVoiceChecks()
    local voiceRes = Config.Voice.resource or 'pma-voice'
    if not Config.Voice.enforceChannelChecks or GetResourceState(voiceRes) ~= 'started' then return end

    if exports[voiceRes] and exports[voiceRes].addChannelCheck then
        for freq, entry in pairs(Config.Channels) do
            if (entry.jobs or entry.gangs) and math.type(freq) == 'integer' then
                pcall(function()
                    exports[voiceRes]:addChannelCheck(freq, function(src)
                        return RadioServer.canAccess(src, freq)
                    end)
                end)
            end
        end
    end
end

AddEventHandler('onResourceStart', function(resource)
    local voiceRes = Config.Voice.resource or 'pma-voice'
    if resource == voiceRes then registerVoiceChecks() end
end)

CreateThread(function()
    Wait(1000)
    registerVoiceChecks()
end)
