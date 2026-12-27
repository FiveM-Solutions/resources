while not Config do Citizen.Wait(1) end

Config.Breathalyzer = {
    ---@field Enabled: boolean [master toggle for the breathalyzer feature]
    Enabled = true,

    ---@field thresholds: table [BAC limits - { warning: number (yellow), overLimit: number (red) }]
    thresholds = {
        warning = 0.05,
        overLimit = 0.08,
    },

    -- Printed receipt: the officer gets a paper item with the result, which can be filed into a case
    -- on the case board like an evidence bag. item = nil turns it off.
    Receipt = { item = 'breath_receipt' },

    ---@field unit: string [unit printed next to the result on the device screen]
    unit = '%BAC',

    ---@field decimals: number [decimals shown on the device screen]
    decimals = 3,

    ---@field colors: table [device screen colours per state, any valid CSS colour string]
    colors = {
        ---@field idle: string [READY text and results below the warning limit]
        idle      = 'rgb(84, 235, 147)',
        ---@field testing: string [accent colour: selection, progress bars, blow graph]
        testing   = '#3d8bd9',
        ---@field warning: string [results between warning and overLimit]
        warning   = '#d39a1c',
        ---@field overLimit: string [results at/above overLimit, refusals]
        overLimit = '#c0392b',
    },

    ---@field requireConsent: boolean [if true the suspect must accept the test (cuffed / hands up suspects can't refuse)]
    requireConsent = true,

    ---@field range: number [how far (m) a subject can be to show up on the device's subject list]
    range = 3.0,

    ---@field sampleTime: number [how long (ms) the subject blows into the device]
    sampleTime = 4500,

    ---@field analyzeTime: number [how long (ms) the device "analyzes" before it shows the result]
    analyzeTime = 2200,

    ---@field historySize: number [tests kept in the device's history (per officer, lost on relog)]
    historySize = 5,

    ---@field allowNpcTargets: boolean [list local NPCs as subjects too (random result, no consent) - handy to test animations]
    allowNpcTargets = true,

    ---@field npcLevel: function [CLIENT - BAC value returned for NPC subjects]
    npcLevel = function()
        local r = math.random()
        if r < 0.55 then return 0.0 end
        if r < 0.8 then return math.random(10, 60) / 1000 end
        return math.random(70, 190) / 1000
    end,

    ---@field prop: table [the device prop held by the officer]
    prop = {
        model = `prop_pj_breathalyzer`,
        ---@field bone: number [ped bone the device is attached to (28422 = right hand)]
        bone = 28422,
        ---@field hold: table [grip while holding / reading the device (holdAnim)]
        hold = { pos = vec3(0.0, 0.0, 0.0), rot = vec3(-95.9, 35.4, 86.8) },
        ---@field test: table [grip while holding it up to the suspect's mouth (testAnim)]
        test = { pos = vec3(0.03, 0.0, -0.02), rot = vec3(-135.0, -90.0, 0.0) },
    },

    ---@field holdAnim: table [officer upper-body loop while holding the device; freezeAt = pose used while the close-up camera is on]
    holdAnim = { dict = 'amb@world_human_drinking@coffee@male@base', clip = 'base', flag = 49, freezeAt = 0.3 },

    ---@field testAnim: table [officer upper-body loop while holding the device up to the suspect's mouth]
    testAnim = { dict = 'weapons@first_person@aim_idle@generic@pistol@pistol_50@', clip = 'aim_med_loop', flag = 49 },

    ---@field testDistance: number [officer steps up to this distance (m) from the suspect before the test]
    testDistance = 0.6,

    ---@field camera: table [close-up camera used to press the buttons with the mouse]
    camera = {
        ---@field distance: number [camera distance (m) straight in front of the screen]
        distance = 0.20,
        ---@field focusZ: number [height on the device (m, from the grip) the camera centres on]
        focusZ = 0.062,
        fov = 42.0,
        ---@field delay: number [ms to wait after the device is raised before the camera is placed]
        delay = 500,
    },

    ---@field sounds: table [blow sound is a .ogg in web/build/sounds; the others are GTA frontend sounds]
    sounds = {
        blow    = { name = 'breath_blow', volume = 0.55, range = 8.0 },
        button  = { name = 'NAV_UP_DOWN', set = 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
        start   = { name = 'SELECT', set = 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
        pass    = { name = 'Beep_Green', set = 'DLC_HEIST_HACKING_SNAKE_SOUNDS' },
        fail    = { name = 'Beep_Red', set = 'DLC_HEIST_HACKING_SNAKE_SOUNDS' },
    },

    ---@field getDrunkLevel: function [CLIENT - returns the local player's current BAC/drunk value; add a branch for your drunk script]
    getDrunkLevel = function()
        -- Every branch is pcall-guarded: an export that errors (missing/renamed
        -- on some versions) must never kill the callback - the officer's device
        -- would hang on "analyzing" waiting for a response.
        if GetResourceState('rcore_drunk') == 'started' then
            local ok, value = pcall(function() return exports['rcore_drunk']:GetMilligramsAlcoholInBlood() end)
            if ok and value then return value end
        elseif GetResourceState('devcore_needs') == 'started' then
            local ok, value = pcall(function() return exports['devcore_needs']:GetAlcoholValue() end)
            if ok and value then return value end
        elseif GetResourceState('nrg_alcoeffect') == 'started' then
            local ok, value = pcall(function() return exports['nrg_alcoeffect']:GetDrunkLevel() end)
            if ok and value then return value end
        elseif GetResourceState('pixel-consumables') == 'started' then
            local ok, value = pcall(function() return exports['pixel-consumables']:GetBACLevel() end)
            if ok and value then return value end
        elseif GetResourceState('Renewed-Drunk') == 'started' then
            local ok, value = pcall(function() return exports['Renewed-Drunk']:getDrunk() end)
            if ok and value then return value end
        elseif GetResourceState('brutal_drugs') == 'started' then
            local ok, value = pcall(function() return exports['brutal_drugs']:GetAlcoholLevel() end)
            if ok and value then return value end
        elseif GetResourceState('jl_drunksystem') == 'started' then
            local ok, value = pcall(function() return exports['jl_drunksystem']:GetDrunkLevel() end)
            if ok and value then return value end
        elseif GetResourceState('okok-drinks') == 'started' then
            local ok, value = pcall(function() return exports['okok-drinks']:GetAlcohol() end)
            if ok and value then return value end
        elseif GetResourceState('codem-drugsystem') == 'started' then
            local ok, value = pcall(function() return exports['codem-drugsystem']:GetAlcoholLevel() end)
            if ok and value then return value end
        elseif GetResourceState('qb-smallresources') == 'started' then
            local QBCore = exports['qb-core'] and exports['qb-core']:GetCoreObject()
            if QBCore then
                local data = QBCore.Functions.GetPlayerData()
                if data and data.metadata and data.metadata.alcohol then
                    return data.metadata.alcohol
                end
            end
        elseif GetResourceState('esx_status') == 'started' then
            -- Guarded + time-limited: a missing 'drunk' status (or no handler
            -- response) must not hang the callback forever.
            local p = promise.new()
            local done = false
            local function resolveOnce(v)
                if done then return end
                done = true
                p:resolve(tonumber(v) or 0)
            end
            TriggerEvent('esx_status:getStatus', 'drunk', function(status)
                local ok, value = pcall(function() return status and status.getPercent() end)
                resolveOnce(ok and value or 0)
            end)
            SetTimeout(1000, function() resolveOnce(0) end)
            return Citizen.Await(p)
        end

        -- Fallback: many drunk scripts publish a value on the player entity state.
        local state = LocalPlayer and LocalPlayer.state
        if state then
            if state.bac then return state.bac end
            if state.alcohol then return state.alcohol end
            if state.drunk then return state.drunk end
        end

        return 0
    end,

    ---@field onTestStart: function [CLIENT - called when a test starts - (targetId: number)]
    onTestStart = function(targetId)
    end,

    ---@field onTestComplete: function [CLIENT - called when a test completes - (targetId: number, result: number)]
    onTestComplete = function(targetId, result)
    end,

    ---@field onOpen: function [CLIENT - called when the device is taken out]
    onOpen = function()
    end,

    ---@field onClose: function [CLIENT - called when the device is put away]
    onClose = function()
    end,

    ---@field onTestStart_Server: function [SERVER - called when a test starts - (playerId: number, targetId: number)]
    onTestStart_Server = function(playerId, targetId)
    end,

    ---@field onTestComplete_Server: function [SERVER - called when a test completes - (playerId: number, targetId: number, result: number)]
    onTestComplete_Server = function(playerId, targetId, result)
    end,
}
