while not Config do Citizen.Wait(1) end

Config.Scanner = {
    ---@field enabled: boolean [master toggle for the biometric fingerprint scanner feature]
    enabled = true,

    -- Fake ID detection: after a scan the officer is warned when an ID card the suspect carries names somebody
    -- else than the fingerprint owner. items = ID card items to look at, fakeItems = items that are always fake.
    FakeId = { enabled = true, items = { 'id_card', 'idcard', 'driver_license', 'driverlicense' }, fakeItems = { 'fake_id' } },

    ---@field requireItem: boolean [if true the officer must carry the scanner item to take the device out]
    requireItem = false,

    ---@field item: string [inventory item of the handheld scanner - using it takes the device out (registered as a usable item)]
    item = 'fingerprint_scanner',

    ---@field scanDuration: number [how long (ms) the finger stays on the sensor before the database search starts]
    scanDuration = 4000,

    ---@field analyzeTime: number [minimum time (ms) the device "searches the database" before it shows the result]
    analyzeTime = 1800,

    ---@field showMugshot: boolean [show the target ped's mugshot in the result (uses the MugShotBase64 resource, falls back to mugshot records)]
    showMugshot = true,

    ---@field maxDistance: number [max distance (metres) from the target for a valid scan - also the range of the device's subject list]
    maxDistance = 5.0,

    ---@field requireRestrained: boolean [the suspect must be cuffed, have hands up or be down (dead) to be scanned]
    requireRestrained = false,

    ---@field requireConsent: boolean [a free suspect must accept the scan, then gets a close-up of the sensor and presses it himself (cuffed / hands up / down suspects are scanned without asking)]
    requireConsent = true,

    ---@field pressTimeout: number [ms the suspect has to press the sensor after accepting]
    pressTimeout = 20000,

    ---@field allowNpcTargets: boolean [list local NPCs as subjects too - their prints never match ("NO MATCH"), handy to test the device]
    allowNpcTargets = true,

    ---@field historySize: number [scans kept in the device's history (per officer, lost on relog)]
    historySize = 6,

    ---@field scanStepDistance: number [officer steps up to this distance (m) from the suspect before the finger is placed]
    scanStepDistance = 0.7,

    ---@field colors: table [device screen colours, any valid CSS colour string]
    colors = {
        ---@field accent: string [selection, progress bars, fingerprint while scanning]
        accent  = '#3d8bd9',
        ---@field match: string [MATCH tag, clean record]
        match   = 'rgb(84, 235, 147)',
        ---@field warning: string [tickets / past sentences]
        warning = '#d39a1c',
        ---@field danger: string [NO MATCH, WANTED, errors]
        danger  = '#c0392b',
    },

    ---@field prop: table [the handheld device (prop_pj_fpscanner). Button / screen / sensor geometry lives in the GEO table of modules/scanner/client.lua]
    prop = {
        ---@field model: string [model of the device]
        model = 'prop_pj_fpscanner',
        ---@field screenTxd: string [texture dictionary that holds the screen texture]
        screenTxd = 'prop_pj_fpscanner',
        ---@field screenTexture: string [name of the screen texture inside screenTxd - replaced by the DUI page (512 x 384)]
        screenTexture = 'pj_fps_screen',
        ---@field fallback: table|false [used only when the model above is not in the game (not streamed) - the breathalyzer device stands in. false = no fallback]
        fallback = { model = 'prop_pj_breathalyzer', screenTxd = 'prop_pj_breathalyzer', screenTexture = 'pj_breath_screen' },
        ---@field bone: number [ped bone the device is attached to (28422 = right hand)]
        bone = 28422,
        ---@field hold: table [grip while holding / reading the device (holdAnim) - tune in game]
        hold = { pos = vec3(0.010, 0.0, 0.007), rot = vec3(-95.9, 35.4, 86.8) },
        ---@field scan: table [grip while holding the sensor out to the suspect's finger (scanAnim) - tune in game]
        scan = { pos = vec3(0.023, 0.035, -0.030), rot = vec3(-135.0, -90.0, 0.0) },
    },

    ---@field holdAnim: table [officer upper-body loop while holding the device; freezeAt = pose used while the close-up camera is on]
    holdAnim = { dict = 'amb@world_human_drinking@coffee@male@base', clip = 'base', flag = 49, freezeAt = 0.3 },

    ---@field scanAnim: table [officer upper-body loop while holding the sensor out to the suspect (static stations: full-body anim while scanning)]
    scanAnim = { dict = 'weapons@first_person@aim_idle@generic@pistol@pistol_50@', clip = 'aim_med_loop', flag = 49 },

    ---@field subjectAnim: table|false [suspect's anim pressing the finger on the sensor - only played when the suspect is free (not cuffed / hands up / down)]
    subjectAnim = { dict = 'mp_common', clip = 'givetake1_a', flag = 50 },

    ---@field stationAnim: table [animation played on the officer while scanning at a static station - { dict: string, clip: string, flag: number }]
    stationAnim = { dict = 'amb@medic@standing@kneel@base', clip = 'base', flag = 1 },

    ---@field camera: table [close-up camera used to press the buttons with the mouse]
    camera = {
        ---@field distance: number [camera distance (m) straight in front of the screen]
        distance = 0.21,
        ---@field focusZ: number [height on the device (m, from the bottom of the grip) the camera centres on - between the buttons and the top of the screen]
        focusZ = 0.099,
        fov = 42.0,
        ---@field delay: number [ms to wait after the device is raised before the camera is placed]
        delay = 500,
    },

    ---@field sounds: table [GTA frontend sounds]
    sounds = {
        button  = { name = 'NAV_UP_DOWN', set = 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
        start   = { name = 'SELECT', set = 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
        match   = { name = 'Beep_Green', set = 'DLC_HEIST_HACKING_SNAKE_SOUNDS' },
        nomatch = { name = 'Beep_Red', set = 'DLC_HEIST_HACKING_SNAKE_SOUNDS' },
    },

    ---@field getRecords: function [SERVER - extra record flags for the result screen (MDT integration) - (targetId: number, identifier: string, records: table) -> table|nil merged into records: { wanted?: boolean, warrants?: number, ... }]
    getRecords = function(targetId, identifier, records)
        -- Example for an MDT export:
        -- if GetResourceState('my_mdt') == 'started' then
        --     local ok, w = pcall(function() return exports['my_mdt']:getWarrants(identifier) end)
        --     if ok and w then return { warrants = #w, wanted = #w > 0 } end
        -- end
        return nil
    end,

    ---@field onScanComplete: function [CLIENT - called after a scan - (targetId: number (-1 for NPCs), identity: table|nil (nil = no match))]
    onScanComplete = function(targetId, identity)
    end,

    ---@field staticScanners: table [optional fixed scanner stations: the closest person is scanned on a screen UI - list of { coords: vector3, heading?: number, model?: string [prop spawned at coords - omit for an invisible target zone], radius?: number [target zone radius when no model], distance?: number [interact distance], scanRadius?: number [max distance between station and suspect], icon?: string, loadDistance?: number [prop streaming distance] }]
    staticScanners = {
        -- { coords = vector3(473.05, -1007.55, 26.27), heading = 90.0, model = 'prop_laptop_01a' },
        -- { coords = vector3(1853.11, 3686.13, 34.27), radius = 0.6 },
    },
}
