while not Config do Citizen.Wait(1) end

Config.BossMenu = {
    ---@field Enabled: boolean [master toggle: adds the "Boss Menu" target at every `bossmenu` point of the department maps]
    Enabled = true,

    ---@field Mode: string ['native' = the built-in station PC boss menu of this script, 'bridge' = open your own boss menu script through p_bridge (Bridge.BossMenu.openMenu, set Config.BossMenu in p_bridge/config.lua)]
    Mode = 'native',

    ---@field Style: string [look of the native boss menu PC screen: 'win98' = classic Windows 98 desktop, 'mdt' = modern command terminal with a lock screen]
    Style = 'win98',

    ---@field Screen: table [native mode: resolution of the PC screen (a DUI drawn on the monitor of each `bossmenu` point) - match the monitor's aspect, about 2x the size it covers on screen so text stays sharp: the fm-mrpd desk monitor = 2048x1510, 4:3 = 2048x1536, 16:10 = 2048x1280, 16:9 = 2048x1152; the UI scales with it]
    Screen = { width = 2048, height = 1510 },

    ---@field ScreenInset: number [native mode: metres the picture is pulled in from the screen corners on every side so it never covers the monitor bezel; a map point can override it with `inset = 0.0`]
    ScreenInset = 0.0,

    ---@field ScreenOffset: number [native mode: metres the picture floats in front of the monitor glass; raise it if the monitor model shows through, lower it if the picture looks detached when seen from the side]
    ScreenOffset = 0.003,

    ---@field ScreenLabel: string [native mode: department name on the idle screen that every player near the PC sees]
    ScreenLabel = 'LSPD',

    ---@field DrawDistance: number [native mode: players closer than this (metres) to a `bossmenu` point see the screen on its monitor]
    DrawDistance = 12.0,

    ---@field CursorSensitivity: number [native mode: mouse cursor speed on the PC screen - share of the screen width moved per unit of game mouse input, independent of resolution; lower = slower]
    CursorSensitivity = 0.1,

    ---@field CameraFov: number [native mode: field of view of the camera that frames the monitor while the PC is used]
    CameraFov = 40.0,

    ---@field Monitors: table [native mode: monitor props a `bossmenu` point can spawn (`monitor = { model, coords = vec4 }`) - { [model] = { topLeft, topRight, bottomLeft } } screen corners as offsets from the prop]
    Monitors = {
    },

    ---@field Grades: table [minimum job grade that may open the boss menu, per job - { [jobName] = grade }. Jobs not listed here get no boss menu]
    Grades = {
        ['police'] = 4,
        ['sheriff'] = 4,
    },

    ---@field HireDistance: number [native mode: max distance (metres) between the boss and a citizen to hire them; nearby citizens within it are listed in the Recruitment app]
    HireDistance = 10.0,

    ---@field PointDistance: number [native mode: the server refuses boss menu actions when the boss is further than this (metres) from every `bossmenu` point]
    PointDistance = 5.0,

    ---@field MaxTransfer: number [native mode: largest single deposit / withdrawal of society money]
    MaxTransfer = 1000000,

    -- native mode: "Audit" app (hire / fire / promote / funds log, pay per grade) and "Budget" app (society
    -- money in and out per week, by module). false = both apps off.
    Audit = { keepDays = 60 },

    -- Duty pay from the society account: every `interval` minutes each on-duty officer gets the amount set
    -- for their grade in the Audit app (all grades start at 0 = nothing is paid until a boss sets it).
    -- Leave it off if your framework already pays police salaries.
    Payroll = { enabled = true, interval = 15, account = 'bank' },
}

-- Certifications: bosses grant / revoke them per officer in the "Certifications" app of the
-- station PC (native mode). Anything can then require one with `cert = '<id>'`:
--   armoury items  (maps/departments > armouries > items:  { name = 'WEAPON_CARBINERIFLE', cert = 'swat', ... })
--   garage vehicles (maps/departments > garages > vehicles: ['polmav'] = { label = 'Air-1', cert = 'air' },
--                    preconfiguredVehicles: { model = 'polmav', cert = 'air', ... })
--   K9              (Config.K9.cert)
--   helicam         (Config.Helicam.Cert)
-- Nothing requires a cert by default. Checked server-side; a missing cert shows the officer a notice.
-- Has its own toggle: requirements still apply with the boss menu off or in 'bridge' mode.
Config.Certs = {
    ---@field Enabled: boolean [master toggle: certificate table (p_policejob_certs), the Certifications boss PC app and every `cert` requirement. Disabled = `cert` fields are ignored]
    Enabled = true,

    ---@field List: table [certificates - list of { id: string, label: string, short: string, days?: number }. `days` = validity after granting (expires), nil = never expires. `id` is what `cert = '<id>'` refers to]
    List = {
        { id = 'k9', label = 'K9 Handler', short = 'K9' },
        { id = 'air', label = 'Air Support', short = 'AIR' },
        { id = 'swat', label = 'SWAT', short = 'SWAT' },
        { id = 'fto', label = 'Field Training Officer', short = 'FTO' },
        { id = 'marksman', label = 'Marksman', short = 'DMR', days = 180 },
        { id = 'traffic', label = 'Traffic Unit', short = 'TU' },
    },
}
