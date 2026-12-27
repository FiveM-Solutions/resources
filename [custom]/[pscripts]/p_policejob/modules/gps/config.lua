while not Config do Citizen.Wait(1) end

Config.GPS = {
    ---@field enabled: boolean [master toggle for the GPS system]
    enabled = true,

    ---@field requiredItem: boolean [if true the GPS turns off when the player removes the GPS item]
    requiredItem = true,

    ---@field requiredItemName: string [inventory item name for the GPS]
    requiredItemName = 'gps',

    ---@field showHeading: boolean [show the heading arrow on GPS blips]
    showHeading = true,

    ---@field updateInterval: number [how often (ms) GPS positions are refreshed]
    updateInterval = 3000,

    ---@field itemCheckInterval: number [how often (ms) the server verifies tracked officers still carry requiredItemName - inventory lookups are far more expensive than position reads, so this runs less often than updateInterval]
    itemCheckInterval = 15000,

    ---@field panic: table [panic button settings]
    panic = {
        ---@field enabled: boolean [enable the panic button feature]
        enabled = true,
        ---@field duration: number [how long (seconds) the panic blip flashes]
        duration = 60,
        ---@field blip: table [panic blip appearance - { sprite: number, color: number, scale: number, flash: boolean }]
        blip = { sprite = 526, color = 1, scale = 1.5, flash = true },
        ---@field sound: boolean [play a sound on a panic alert]
        sound = true,
        -- also send a dispatch call (Police.alert) and reach every on-duty officer, not only those with GPS on
        dispatch = true,
        cooldown = 30, -- seconds between panics per officer
        -- officers get "[command] - watch bodycam" when the officer in trouble has a bodycam on
        watchCommand = 'p_panic_watch',
    },

    -- Unit callsign and status, set from the action menu (or /p_unit). Shown on GPS blips and as
    -- the badge in the radio list. `color` = blip colour while in that status (nil = normal colour).
    units = {
        enabled = true,
        command = 'p_unit',
        statuses = {
            { id = 'available', label = 'Available' },
            { id = 'enroute',   label = 'En route', color = 5 },
            { id = 'onscene',   label = 'On scene', color = 47 },
            { id = 'busy',      label = 'Busy',     color = 1 },
            { id = 'break',     label = 'On break', color = 40 },
        },
    },

    ---@field types: table [blip style per vehicle type, keyed by type - set enabled=false to hide that type]
    types = {
        ['walk']  = { enabled = true, sprite = 1,   color = 38, sirenColor = 49, scale = 1.1 },
        ['car']   = { enabled = true, sprite = 56,  color = 38, sirenColor = 49, scale = 1.1 },
        ['boat']  = { enabled = true, sprite = 427, color = 38, sirenColor = 49, scale = 1.1 },
        ['heli']  = { enabled = true, sprite = 43,  color = 38, sirenColor = 49, scale = 1.1 },
        ['plane'] = { enabled = true, sprite = 423, color = 38, sirenColor = 49, scale = 1.1 },
    },

    ---@field jobs: table [optional per-job blip style, keyed by job name - { prefix: string, color: number, sirenColor: number, scale: number }; any field omitted (or a job not listed) falls back to the `types` style above. Jobs listed here are also granted GPS access, even when they are not part of Config.Jobs]
    jobs = {
        -- ['police']  = { prefix = '[LSPD]', color = 29, sirenColor = 49, scale = 1.1 },
        -- ['sheriff'] = { prefix = '[BCSO]', color = 56 },
    },
}
