---Core radio state and actions. Every state change goes through here so the
---voice channel, the NUI and the server roster never drift apart.
Radio = {
    loaded = false,
    identifier = nil,
    charName = nil,
    job = nil,
    onDuty = false,
    gang = nil,
    dead = false,
    hasRadio = false,

    uiOpen = false,
    opening = false,

    connected = false,  -- holds a channel
    channel = 0,
    joining = false,
    jammed = false,     -- connected but the voice channel is suspended by a jammer
    members = {},       -- [serverId] = name for our channel

    volume = Config.Voice.defaultVolume,
    lastVolume = Config.Voice.defaultVolume,
    battery = 100,
    serial = nil,
    recent = {},
    settings = nil,
}

local KVP_KEY = 'settings'
local THEMES = { cyan = true, emerald = true, amber = true, violet = true, crimson = true }
local MAX_RECENT = 12
local booted = false

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------

local function batteryEnabled()
    return Config.Battery.enabled and Utils.inventory() ~= false
end

local function clock()
    return ('%02d:%02d'):format(GetClockHours(), GetClockMinutes())
end

local function street()
    local coords = GetEntityCoords(cache.ped)
    local hash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    return GetStreetNameFromHashKey(hash)
end

local function sanitizeName(name)
    if type(name) ~= 'string' then return nil end
    name = name:gsub('[%c<>]', ''):match('^%s*(.-)%s*$')
    if name == '' then return nil end
    return name:sub(1, 24)
end

local function playGameSound(name)
    if not Radio.uiOpen then PlaySoundFrontend(-1, name, 'MP_RADIO_SFX', true) end
end

local notifyTypes = { info = 'inform', success = 'success', error = 'error', warning = 'warning' }

function Radio.notify(text, kind)
    kind = kind or 'info'
    local mode = Config.Notify.mode
    if mode == 'nui' or (mode == 'auto' and Radio.uiOpen) then
        return Nui.send('notify', { text = text, kind = kind, duration = Config.Notify.duration })
    end
    lib.notify({
        title = 'Kael Radio',
        description = text,
        type = notifyTypes[kind] or 'inform',
        duration = Config.Notify.duration,
        position = Config.Notify.position,
    })
end

function Radio.push(patch)
    Nui.send('state', patch)
end

---------------------------------------------------------------------------
-- Settings (per character, stored in client KVP)
---------------------------------------------------------------------------

local store do
    local ok, decoded = pcall(json.decode, GetResourceKvpString(KVP_KEY) or '{}')
    store = ok and type(decoded) == 'table' and decoded or {}
end

local function defaults()
    return {
        name = nil,
        theme = Config.UI.defaultTheme,
        volume = Config.Voice.defaultVolume,
        radioScale = 50,
        hudScale = 50,
        walk = false,
        micClicks = Config.Voice.micClicks,
        uiSounds = true,
        showHud = true,
        hudPos = { x = 15, y = 40 },
        radioPos = { x = 10, y = 15 },
        favourites = {},
    }
end

local function isBool(v) return type(v) == 'boolean', v end
local function scale(v)
    v = tonumber(v)
    return v ~= nil, v and math.floor(math.max(25, math.min(75, v)))
end
local function position(v)
    if type(v) ~= 'table' or not tonumber(v.x) or not tonumber(v.y) then return false end
    return true, { x = math.max(0, math.min(4000, tonumber(v.x))), y = math.max(0, math.min(4000, tonumber(v.y))) }
end

-- Settings the page may change, each returning (valid, value).
local validators = {
    theme = function(v) return THEMES[v] == true, v end,
    radioScale = scale,
    hudScale = scale,
    walk = isBool,
    micClicks = isBool,
    uiSounds = isBool,
    showHud = isBool,
    hudPos = position,
    radioPos = position,
    _migratedClicks = isBool,
}

function Radio.loadSettings()
    local saved = type(store[Radio.identifier]) == 'table' and store[Radio.identifier] or {}
    local settings = defaults()

    for key in pairs(validators) do
        if saved[key] ~= nil then
            local ok, value = validators[key](saved[key])
            if ok then settings[key] = value end
        end
    end
    if saved._migratedClicks ~= true and Config.Voice.micClicks then
        settings.micClicks = true
        settings._migratedClicks = true
    end
    settings.name = sanitizeName(saved.name)

    if type(saved.favourites) == 'table' then
        for _, freq in ipairs(saved.favourites) do
            freq = Utils.frequency(freq)
            if freq and not Utils.contains(settings.favourites, freq) then
                settings.favourites[#settings.favourites + 1] = freq
            end
        end
    end

    local volume = tonumber(saved.volume)
    if volume then
        settings.volume = math.floor(math.max(Config.Voice.minVolume, math.min(Config.Voice.maxVolume, volume)))
    end

    Radio.settings = settings
    Radio.volume = settings.volume
    Radio.lastVolume = settings.volume > 0 and settings.volume or Config.Voice.defaultVolume
end

local saveToken = 0
function Radio.saveSettings(immediate)
    if not Radio.identifier or not Radio.settings then return end
    saveToken = saveToken + 1
    local token = saveToken
    local function write()
        if token ~= saveToken or not Radio.identifier then return end
        store[Radio.identifier] = Radio.settings
        SetResourceKvp(KVP_KEY, json.encode(store))
    end
    if immediate then write() else SetTimeout(1000, write) end
end

function Radio.resetSettings()
    if not Radio.identifier then return end
    store[Radio.identifier] = nil
    SetResourceKvp(KVP_KEY, json.encode(store))
    saveToken = saveToken + 1
    Radio.loadSettings()
    Voice.setMicClicks(Radio.settings.micClicks)
    Voice.setVolume(Radio.volume)
    Radio.push({ settings = Radio.settings, volume = Radio.volume, favourites = Radio.favouriteLists(), name = Radio.displayName() })
    Radio.notify(locale('settings_reset'), 'success')
end

---@param patch table partial settings from the page
function Radio.updateSettings(patch)
    local settings = Radio.settings
    if not settings then return end
    local changed = {}

    for key, value in pairs(patch) do
        local validate = validators[key]
        if validate then
            local ok, clean = validate(value)
            if ok then
                settings[key] = clean
                changed[key] = true
            end
        end
    end

    if next(changed) == nil then return end
    if changed.micClicks then Voice.setMicClicks(settings.micClicks) end
    if changed.walk and Radio.uiOpen then
        Nui.setFocus(true, Radio.walkEnabled())
        Radio.startWalkLoop()
    end
    Radio.saveSettings()
end

function Radio.walkEnabled()
    return Config.UI.allowWalking and Radio.settings ~= nil and Radio.settings.walk == true
end

function Radio.displayName()
    return (Radio.settings and Radio.settings.name) or Radio.charName or ('Unit %d'):format(cache.serverId)
end

function Radio.setName(name)
    if not Radio.settings then return end
    Radio.settings.name = sanitizeName(name)
    Radio.saveSettings()
    local display = Radio.displayName()
    if Radio.connected then TriggerServerEvent('kael_radio:server:setName', display) end
    Radio.push({ name = display })
    Radio.notify(locale('name_saved'), 'success')
end

---------------------------------------------------------------------------
-- Player data / access
---------------------------------------------------------------------------

function Radio.setPlayer(data)
    if not data and Framework and Framework.getPlayerData then
        local ok, result = pcall(Framework.getPlayerData)
        data = ok and result or nil
    end
    if type(data) ~= 'table' then return false end

    local id = data.identifier or data.citizenid or data.cid
    if id and id ~= '' then
        Radio.identifier = id
    end
    if data.name and data.name ~= '' then
        Radio.charName = data.name
    end
    if data.firstName then
        Radio.charName = ('%s %s'):format(data.firstName, data.lastName or '')
    end
    if data.job then
        Radio.job = data.job.name
        Radio.jobGrade = data.job.grade or 0
        Radio.onDuty = data.job.onDuty ~= false
    end
    if data.gang then
        Radio.gang = data.gang.name
        Radio.gangGrade = data.gang.grade or 0
    end
    return Radio.identifier ~= nil and Radio.identifier ~= ''
end

function Radio.hasAccess(freq)
    return Utils.canAccess(freq, Radio.job, Radio.onDuty, Radio.gang, Radio.jobGrade)
end

---Leaves the channel if a job / duty / gang change removed access.
function Radio.revalidate()
    if Radio.connected and not Radio.hasAccess(Radio.channel) then
        Radio.notify(locale('access_revoked', Radio.channel), 'error')
        Radio.leave({ silent = true })
    end
    Radio.push({ favourites = Radio.favouriteLists() })
end

function Radio.favouriteLists()
    local auto = {}
    for freq, entry in pairs(Config.Channels) do
        if (entry.jobs or entry.gangs) and Radio.hasAccess(freq) then auto[#auto + 1] = freq end
    end
    table.sort(auto)
    return { auto = auto, user = Radio.settings and Radio.settings.favourites or {} }
end

function Radio.setFavourite(value, state)
    local freq = Utils.frequency(value)
    local favourites = Radio.settings and Radio.settings.favourites
    if not freq or not favourites then return end

    for i = 1, #favourites do
        if favourites[i] == freq then
            if state then return end
            table.remove(favourites, i)
            Radio.saveSettings()
            return Radio.push({ favourites = Radio.favouriteLists() })
        end
    end

    if not state then return end
    favourites[#favourites + 1] = freq
    Radio.saveSettings()
    Radio.push({ favourites = Radio.favouriteLists() })
end

local function addRecent(freq)
    for i = #Radio.recent, 1, -1 do
        if Radio.recent[i] == freq then table.remove(Radio.recent, i) end
    end
    table.insert(Radio.recent, 1, freq)
    Radio.recent[MAX_RECENT + 1] = nil
end

---------------------------------------------------------------------------
-- Inventory
---------------------------------------------------------------------------

local function getClientInventoryItems()
    if GetResourceState('ox_inventory') == 'started' then
        local ok, items = pcall(function() return exports.ox_inventory:GetPlayerItems() end)
        if ok and type(items) == 'table' then return items end
    end
    if GetResourceState('qs-inventory') == 'started' then
        local ok, items = pcall(function() return exports['qs-inventory']:getUserinventory() end)
        if ok and type(items) == 'table' then return items end
    end
    if exports.qbx_core and exports.qbx_core.GetPlayerData then
        local ok, pData = pcall(function() return exports.qbx_core:GetPlayerData() end)
        if ok and pData and type(pData.items) == 'table' then return pData.items end
    end
    if GetResourceState('qb-core') == 'started' then
        local ok, QBCore = pcall(function() return exports['qb-core']:GetCoreObject() end)
        if ok and QBCore and QBCore.Functions and QBCore.Functions.GetPlayerData then
            local pData = QBCore.Functions.GetPlayerData()
            if pData and type(pData.items) == 'table' then return pData.items end
        end
    end
    if GetResourceState('es_extended') == 'started' then
        local ok, ESX = pcall(function() return exports['es_extended']:getSharedObject() end)
        if ok and ESX and ESX.GetPlayerData then
            local pData = ESX.GetPlayerData()
            if pData and type(pData.inventory) == 'table' then return pData.inventory end
            if pData and type(pData.items) == 'table' then return pData.items end
        end
    end
    if Framework and Framework.inventory and Framework.inventory.playerItems then
        local ok, items = pcall(Framework.inventory.playerItems)
        if ok and type(items) == 'table' then return items end
    end
    return nil
end

function Radio.checkItem()
    if not Utils.inventory() or not Config.Inventory.requireItem then
        Radio.hasRadio = true
        return
    end

    if GetResourceState('ox_inventory') == 'started' then
        local items = getClientInventoryItems()
        if not items then
            -- Fallback: inventory not loaded yet; allow client to attempt open while server validates
            Radio.hasRadio = true
            return
        end

        local has = false
        for _, name in ipairs(Config.Inventory.radioItems) do
            local count = 0
            local ok, result = pcall(function()
                return exports.ox_inventory:Search('count', name)
            end)
            if ok and type(result) == 'number' then
                count = result
            else
                local okCount, resCount = pcall(function()
                    return exports.ox_inventory:GetItemCount(name)
                end)
                if okCount and type(resCount) == 'number' then
                    count = resCount
                end
            end

            if count and count > 0 then
                has = true
                break
            end
        end
        Radio.hasRadio = has
        if not has then
            Radio.close()
            if Radio.connected then Radio.leave() end
        end
        return
    end

    local items = getClientInventoryItems()
    if not items then
        -- Fallback: allow client to attempt open; server will validate via Battery.hasRadio
        Radio.hasRadio = true
        return
    end

    local has = false
    for _, item in pairs(items) do
        if item and Utils.contains(Config.Inventory.radioItems, item.name) then
            local count = item.count or item.amount or 1
            if count > 0 then
                has = true
                break
            end
        end
    end

    Radio.hasRadio = has
    if not has then
        Radio.close()
        if Radio.connected then Radio.leave() end
    end
end

local checkQueued = false
function Radio.queueItemCheck()
    if checkQueued then return end
    checkQueued = true
    SetTimeout(500, function()
        checkQueued = false
        if Radio.loaded then Radio.checkItem() end
    end)
end

---------------------------------------------------------------------------
-- NUI sync
---------------------------------------------------------------------------

local uiConfig do
    local channels = {}
    for freq, entry in pairs(Config.Channels) do
        channels[tostring(freq)] = { label = entry.label, restricted = entry.jobs ~= nil or entry.gangs ~= nil }
    end
    uiConfig = {
        frequency = Config.Frequency,
        volume = { min = Config.Voice.minVolume, max = Config.Voice.maxVolume },
        channels = channels,
        presets = Config.UI.presets,
        bootDuration = Config.UI.bootDuration,
        clock = Config.UI.clock,
        hud = Config.UI.hud,
        allowWalking = Config.UI.allowWalking,
    }
end

local function rosterList()
    local list = {}
    for id, name in pairs(Radio.members) do list[#list + 1] = { id = id, name = name } end
    return list
end

function Radio.snapshot()
    return {
        connected = Radio.connected,
        channel = Radio.channel,
        jammed = Radio.jammed,
        volume = Radio.volume,
        battery = Radio.battery,
        batteryEnabled = batteryEnabled(),
        serial = Radio.serial,
        favourites = Radio.favouriteLists(),
        recent = Radio.recent,
        settings = Radio.settings,
        name = Radio.displayName(),
        street = street(),
        time = clock(),
    }
end

---Full resync - page (re)loaded or player loaded.
function Radio.syncNui()
    if not Nui.ready then return end
    Nui.send('init', { locale = lib.getLocales(), config = uiConfig, selfId = cache.serverId })
    if not Radio.loaded then return end
    Nui.send('state', Radio.snapshot())
    Nui.send('roster', { channel = Radio.channel, members = rosterList() })
    for _, id in ipairs(Voice.talkers()) do
        Nui.send('talking', { id = id, state = true })
    end
end

---------------------------------------------------------------------------
-- UI open / close
---------------------------------------------------------------------------

local walkLoop = false
function Radio.startWalkLoop()
    if walkLoop or not (Radio.uiOpen and Radio.walkEnabled()) then return end
    walkLoop = true
    CreateThread(function()
        -- Per-frame is required for DisableControlAction; runs only while open with walking enabled.
        while Radio.uiOpen and Radio.walkEnabled() do
            DisableControlAction(0, 1, true)   -- look left/right
            DisableControlAction(0, 2, true)   -- look up/down
            DisableControlAction(0, 24, true)  -- attack
            DisableControlAction(0, 25, true)  -- aim
            DisableControlAction(0, 106, true) -- vehicle mouse control
            DisableControlAction(0, 199, true) -- pause
            DisableControlAction(0, 200, true) -- pause (ESC)
            DisableControlAction(0, 257, true) -- attack 2
            DisableControlAction(0, 263, true) -- melee
            DisablePlayerFiring(cache.playerId, true)
            Wait(0)
        end
        walkLoop = false
    end)
end

local function startClock()
    if Config.UI.clock ~= 'game' then return end
    CreateThread(function()
        local last
        while Radio.uiOpen do
            local now = clock()
            if now ~= last then
                last = now
                Radio.push({ time = now })
            end
            Wait(2000)
        end
    end)
end

---Asks the server to open the radio (it validates the item and returns battery data).
function Radio.requestOpen()
    if Radio.uiOpen then return Radio.close() end
    if not Radio.loaded then
        Radio.onLoaded()
    end
    if not Radio.loaded or Radio.opening or Radio.dead or IsPedFatallyInjured(cache.ped) then return end
    if not Radio.hasRadio then return Radio.notify(locale('no_radio'), 'error') end

    Radio.opening = true
    SetTimeout(3000, function() Radio.opening = false end)
    TriggerServerEvent('kael_radio:server:open')
end

---@param data { battery?: number, serial?: string }
function Radio.open(data)
    Radio.opening = false
    if not Radio.loaded then
        Radio.onLoaded()
    end
    if Radio.uiOpen or not Radio.loaded or not Nui.ready then return end
    if Radio.dead or IsPedFatallyInjured(cache.ped) then return end

    data = type(data) == 'table' and data or {}
    Radio.battery = tonumber(data.battery) or 100
    Radio.serial = data.serial

    Radio.uiOpen = true
    Prop.start()
    Nui.setFocus(true, Radio.walkEnabled())

    local mode = Config.UI.bootAnimation
    local boot = mode == 'always' or (mode == 'first' and not booted)
    booted = true

    Nui.send('open', { state = Radio.snapshot(), boot = boot })
    startClock()
    Radio.startWalkLoop()
end

function Radio.close()
    if not Radio.uiOpen then return end
    Radio.uiOpen = false
    Nui.setFocus(false)
    Prop.stop()
    Nui.send('close')
end

---------------------------------------------------------------------------
-- Connection
---------------------------------------------------------------------------

---@return boolean ok, string? reason
function Radio.join(value)
    local freq = Utils.frequency(value)
    if not freq then
        Radio.notify(locale('invalid', tostring(value)), 'error')
        return false, 'invalid'
    end
    if Radio.joining then
        Radio.notify(locale('busy'), 'warning')
        return false, 'busy'
    end
    if Radio.connected and freq == Radio.channel then
        Radio.notify(locale('already', freq), 'warning')
        return false, 'already'
    end
    if not Voice.available() then
        Radio.notify(locale('voice_unavailable'), 'error')
        return false, 'voice'
    end
    if batteryEnabled() and Radio.battery <= 0 then
        Radio.notify(locale('battery_empty'), 'error')
        return false, 'battery'
    end
    if not Radio.hasAccess(freq) then
        Radio.notify(locale('restricted', freq), 'error')
        return false, 'restricted'
    end

    Radio.joining = true
    local ok, reason, roster = lib.callback.await('kael_radio:server:join', false, freq, Radio.displayName())
    Radio.joining = false

    if not ok then
        reason = reason or 'failed'
        local key = (reason == 'restricted' and 'restricted') or (reason == 'battery' and 'battery_empty')
            or (reason == 'no_radio' and 'no_radio') or 'failed'
        Radio.notify(locale(key, freq), 'error')
        if reason == 'battery' then Radio.battery = 0 Radio.push({ battery = 0 }) end
        return false, reason
    end

    local wasConnected = Radio.connected
    Voice.clearTalking()

    if not wasConnected then
        Voice.setEnabled(true)
        Voice.setVolume(Radio.volume)
    end

    if not Voice.setChannel(freq) then
        TriggerServerEvent('kael_radio:server:leave')
        if wasConnected then
            Radio.leave({ silent = true, skipServer = true })
        else
            Voice.setEnabled(false)
        end
        Radio.notify(locale('voice_unavailable'), 'error')
        return false, 'voice'
    end

    Radio.connected = true
    Radio.channel = freq
    Radio.jammed = false
    Radio.members = {}
    for _, member in ipairs(type(roster) == 'table' and roster or {}) do
        Radio.members[member.id] = member.name
    end
    addRecent(freq)

    Nui.send('roster', { channel = freq, members = rosterList() })
    Radio.push({ connected = true, channel = freq, jammed = false, recent = Radio.recent })
    Radio.notify(locale('joined', freq), 'success')
    playGameSound('Retune_High')
    return true
end

---@param opts? { silent?: boolean, skipServer?: boolean }
function Radio.leave(opts)
    if not Radio.connected then return end
    opts = opts or {}

    Radio.connected = false
    Radio.channel = 0
    Radio.jammed = false
    Radio.members = {}

    Voice.setChannel(0)
    Voice.setEnabled(false)
    Voice.clearTalking()

    if not opts.skipServer then TriggerServerEvent('kael_radio:server:leave') end

    Nui.send('roster', { channel = 0, members = {} })
    Radio.push({ connected = false, channel = 0, jammed = false })

    if not opts.silent then
        playGameSound('Off_High')
        Radio.notify(locale('left'))
    end
end

---Suspends / restores the voice channel while connected inside a jammer.
function Radio.setJammed(state)
    state = state == true and Radio.connected
    if Radio.jammed == state then return end
    Radio.jammed = state

    Voice.setChannel(state and 0 or Radio.channel)
    if state then Voice.clearTalking() end

    Radio.push({ jammed = state })
    Radio.notify(locale(state and 'signal_lost' or 'signal_restored'), state and 'warning' or 'success')
end

---------------------------------------------------------------------------
-- Roster (server pushes deltas for our channel)
---------------------------------------------------------------------------

function Radio.memberUpdate(op, id, name)
    if not Radio.connected or not id then return end
    if op == 'remove' then
        if Radio.members[id] == nil then return end
        Radio.members[id] = nil
        Voice.forget(id)
    else
        Radio.members[id] = name
    end
    Nui.send('member', { op = op, id = id, name = name })
end

---------------------------------------------------------------------------
-- Volume / battery / death
---------------------------------------------------------------------------

function Radio.setVolume(value, notify)
    local volume = tonumber(value)
    if not volume then return end
    volume = math.floor(math.max(Config.Voice.minVolume, math.min(Config.Voice.maxVolume, volume)))

    Radio.volume = volume
    if volume > 0 then Radio.lastVolume = volume end
    if Radio.settings then
        Radio.settings.volume = volume
        Radio.saveSettings()
    end

    Voice.setVolume(volume)
    Radio.push({ volume = volume })
    if notify then Radio.notify(locale('volume', volume)) end
end

function Radio.toggleMute()
    if Radio.volume > 0 then
        Radio.setVolume(0)
        Radio.notify(locale('muted'))
    else
        Radio.setVolume(Radio.lastVolume)
        Radio.notify(locale('unmuted'))
    end
end

function Radio.setBattery(level)
    level = tonumber(level)
    if not level then return end
    Radio.battery = level
    Radio.push({ battery = level })
    if level <= 0 and Radio.connected then
        Radio.leave({ silent = true })
        Radio.notify(locale('battery_empty'), 'error')
    end
end

---One-shot reaction to the player dying (native death event).
function Radio.onDeath()
    Radio.close()
    if Config.Voice.leaveOnDeath then Radio.leave() end
end

---Framework "downed" flag (dead / last stand metadata or state bags).
function Radio.setDead(state)
    state = state == true
    if Radio.dead == state then return end
    Radio.dead = state
    if state then Radio.onDeath() end
end

---------------------------------------------------------------------------
-- Lifecycle
---------------------------------------------------------------------------

function Radio.onLoaded()
    if not Radio.setPlayer() then
        return false
    end

    Radio.loaded = true
    Radio.dead = false
    Radio.loadSettings()
    Voice.setMicClicks(Radio.settings.micClicks)
    Voice.setVolume(Radio.volume)
    Radio.checkItem()
    Radio.syncNui()
    return true
end

function Radio.onUnloaded()
    Radio.close()
    Radio.leave({ silent = true })
    Radio.loaded = false
    Radio.identifier = nil
    Radio.settings = nil
    Radio.recent = {}
    Radio.hasRadio = false
end
