while not Config do Citizen.Wait(1) end

Config.VehicleRadar = {
    ---@field enabled: boolean [master toggle for the in-vehicle speed radar feature]
    enabled = true,

    ---@field restrictToAllowedVehicles: boolean [if true the radar only works in vehicles listed in AllowedVehicles]
    restrictToAllowedVehicles = false,

    ---@field AllowedVehicles: table [vehicle model names allowed to use the radar, keyed by model = boolean (empty = any)]
    AllowedVehicles = {
        -- ['police'] = true,
        -- ['police2'] = true,
        -- ['police3'] = true,
        -- ['police4'] = true,
        -- ['sheriff'] = true,
        -- ['sheriff2'] = true,
    },

    ---@field Unit: string [speed unit shown in the UI - 'mph' or 'kmh']
    Unit = 'mph',

    ---@field MaxDistance: number [maximum detection distance (metres) for either antenna]
    MaxDistance = 75.0,

    ---@field ConeDot: number [cone tightness - 1.0 = straight line, 0.0 = full 180° hemisphere (higher keeps cross-traffic out)]
    ConeDot = 0.55,

    ---@field MinTargetSpeed: number [minimum reported target speed; anything lower is treated as no target]
    MinTargetSpeed = 1.0,

    ---@field MinFastSpeed: number [minimum speed (UI units) for a target to register a "FAST" reading]
    MinFastSpeed = 35,

    ---@field DefaultMode: string [default direction filter - 'BOTH', 'SAME' (same as patrol) or 'OPP' (opposing)]
    DefaultMode = 'BOTH',

    ---@field UpdateInterval: number [how often (ms) the radar refreshes the UI]
    UpdateInterval = 150,

    ---@field Keys: table [radar keybinds (FiveM/ox_lib key names)]
    Keys = {
        ---@field toggle: string [toggle radar on/off]
        toggle    = 'F7',
        ---@field lockFront: string [lock/unlock the front antenna]
        lockFront = 'OEM_4',
        ---@field lockRear: string [lock/unlock the rear antenna]
        lockRear  = 'OEM_6',
        ---@field cycleMode: string [cycle direction filter BOTH -> SAME -> OPP]
        cycleMode = 'OEM_5',
    },

    ---@field EditCommand: string [command that opens the UI in edit mode to drag/resize the radar (nil/empty to disable)]
    EditCommand = 'radarconfig',

    ---@field Sounds: table [UI sound file names under web/public/sounds (nil disables that sound)]
    Sounds = {
        lock    = 'radar_lock',
        mode    = 'radar_beep',
        powerOn = 'radar_power',
    },

    ---@field Alpr: table [plate reader (ALPR): while the radar is on, the plates of the front / rear targets are checked on the server and a small card pops up top-right on a hit. The radar lock key of that side locks the plate and keeps the card up]
    Alpr = {
        ---@field Enabled: boolean [turn the plate reader on / off]
        Enabled = true,

        ---@field Checks: table [what counts as a hit - turn single checks off here]
        Checks = {
            ---@field stolen: boolean [vehicles GTA marks as stolen (an NPC car a player broke into / jacked) + plates CustomCheck reports as 'stolen']
            stolen = true,
            ---@field bolo: boolean [an active BOLO / flag on the plate in p_mdt (only when p_mdt is started)]
            bolo = true,
            ---@field wanted: boolean [the registered owner has an active warrant - p_mdt warrants when p_mdt is started, otherwise warrants issued on the case board (modules/evidences)]
            wanted = true,
            ---@field impound: boolean [the plate is still listed in the police impound lot (fee not paid)]
            impound = true,
            ---@field tickets: boolean [unpaid traffic tickets issued on this plate (modules/tickets)]
            tickets = true,
        },

        -- hits with these flags are also sent to every on-duty officer as an alert with a blip
        AlertFlags = { stolen = true, bolo = true, wanted = true },

        ---@field Cooldown: number [seconds before the same plate is looked up and can alert again (results are cached per plate on the server for this long)]
        Cooldown = 120,

        ---@field CheckInterval: number [ms between two plate lookups of one officer (throttle)]
        CheckInterval = 1000,

        ---@field ShowTime: number [ms the hit card stays up while the plate is not locked]
        ShowTime = 8000,

        ---@field Sound: string|nil [UI sound played on a hit (web/public/sounds, nil = silent)]
        Sound = 'radar_beep',

        ---@field CustomCheck: function|false [SERVER - your own check (e.g. a stolen vehicle script) - (plate: string, owner: string|nil [owner identifier, nil = not owned]) -> list of flags: 'stolen' | 'bolo' | 'wanted' | 'impound' | 'tickets' or any text, shown as is. false = off]
        CustomCheck = false,
        -- CustomCheck = function(plate, owner)
        --     if exports['my_stolen_cars']:isStolen(plate) then return { 'stolen' } end
        -- end,
    },

    ---@field onToggleOn: function [CLIENT - called when the radar is toggled on]
    onToggleOn = function() end,

    ---@field onToggleOff: function [CLIENT - called when the radar is toggled off]
    onToggleOff = function() end,

    ---@field onLock: function [CLIENT - called when an antenna locks - (side: string 'front'|'rear', snapshot: { tgt, fast })]
    onLock = function(side, snapshot) end,

    ---@field onUnlock: function [CLIENT - called when an antenna releases its lock - (side: string 'front'|'rear')]
    onUnlock = function(side) end,
}
