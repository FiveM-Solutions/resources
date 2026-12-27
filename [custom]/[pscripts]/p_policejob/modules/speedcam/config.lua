while not Config do Citizen.Wait(1) end

Config.Speedcam = {
    ---@field enabled: boolean [master toggle for the speed camera feature]
    enabled = true,

    ---@field IgnoredJobs: table [jobs ignored by speedcams, keyed by jobName = boolean (empty to ignore none)]
    IgnoredJobs = {
        ['police'] = true,
        ['sheriff'] = true,
        ['ambulance'] = true,
    },

    ---@field placementMode: string ['gizmo' = full move/rotate editor (requires the object_gizmo resource, falls back to raycast if it isn't running), 'raycast' = aim with the camera, scroll to rotate, E to place]
    placementMode = 'gizmo',

    ---@field raycastDistance: number [max placement distance (metres) in raycast mode]
    raycastDistance = 20.0,

    ---@field Models: table [prop models treated as speedcams, keyed by model = display name]
    Models = {
        ['prop_cctv_pole_03'] = 'CCTV Pole 1',
        ['prop_cctv_pole_01'] = 'CCTV Pole 2',
        ['prop_cctv_pole_02'] = 'CCTV Pole 3',
    },

    ---@field Unit: string [unit shown on the fine notification - 'KMH' or 'MPH']
    Unit = 'KMH',

    ---@field Blip: table [speedcam blip appearance - { sprite: number, color: number, scale: number, label: string }]
    Blip = {
        sprite = 604,
        color = 0,
        scale = 0.85,
        label = 'Speed Camera'
    },

    ---@field Sound: table [detection sound - { enabled: boolean, volume: number }]
    Sound = {
        enabled = true,
        volume = 0.3,
    },

    -- How the fine is given: 'ticket' = an unpaid traffic ticket (Config.Tickets) the driver pays at the
    -- front desk, 'instant' = taken from the bank right away (old behaviour).
    FineMode = 'ticket',

    -- Photo: a screenshot of the driver's view is uploaded (media provider in config/server.lua) and
    -- linked in the ticket notes and the hit record. Needs screenshot-basic or screencapture.
    Photo = true,

    -- Mobile speed camera: officers set one up on a tripod from the action menu. It works like a fixed
    -- camera (sensor `sensorAhead` metres in front of it) until it is picked up or `minutes` pass.
    Mobile = {
        enabled = true,
        model = 'prop_worklight_03b',
        minutes = 30,
        fine = 200,
        fineMultiplier = true,
        sensorAhead = 15.0,
        sensorRadius = 8.0,
        perOfficer = 1,
    },

    ---@field OnSpeedingDetected: function [SERVER - called on a speeding violation - (playerId: number, totalFine: number, vehicleSpeed: number, speedLimit: number, vehicle: number). Return false to skip the fine (e.g. stolen vehicle)]
    OnSpeedingDetected = function(playerId, totalFine, vehicleSpeed, speedLimit, vehicle)
        -- Example: don't fine a driver in a vehicle that isn't theirs
        -- if not exports.myscript:IsVehicleOwnedBy(vehicle, playerId) then
        --     return false
        -- end
        return true
    end,
}
