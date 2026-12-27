while not Config do Citizen.Wait(1) end

Config.Megaphone = {
    ---@field enabled: boolean [master toggle for the megaphone feature]
    enabled = true,

    ---@field Jobs: nil|boolean|table [who may use it: nil or true = every police job (Config.Jobs from the department maps), false = everyone, or a list { 'police', 'sheriff' } / map { ['police'] = minGrade }]
    Jobs = false,

    ---@field forceRange: number [proximity range (metres) the megaphone voice carries; keep it above your voice script's shouting range (15 in pma-voice)]
    forceRange = 30.0,

    ---@field enableSubmix: boolean [if true applies the audio submix filter for the megaphone effect]
    enableSubmix = true,

    -- Vehicle PA: talk through the car's loudspeaker from an emergency vehicle (no prop or
    -- animation). Toggle with the /p_vehicle_pa command (bind a key in Settings > Key Bindings).
    VehiclePA = {
        enabled = true,
        range = 40.0,
        classes = { [18] = true }, -- vehicle classes that have a PA (18 = emergency)
        key = '',
    },

    -- Preset phrases: pick one while the megaphone or PA is on (/p_megaphone_phrase or the
    -- action menu). Everyone within `range` sees the line above the speaker for `showFor` ms.
    -- `sound` = optional file name (without .ogg) in web/public/sounds, played to listeners.
    Phrases = {
        range = 40.0,
        showFor = 6000,
        cooldown = 3000,
        key = '',
        list = {
            { label = 'Pull over', text = 'Police! Pull over to the right and stop your vehicle!' },
            { label = 'Engine off', text = 'Turn off the engine and put your hands out of the window!' },
            { label = 'Hands up', text = 'Police! Show me your hands, now!' },
            { label = 'Get down', text = 'Get down on the ground!' },
            { label = 'Step out', text = 'Step out of the vehicle slowly!' },
            { label = 'Disperse', text = 'This is the police. Leave the area immediately!' },
            { label = 'Clear the road', text = 'Emergency vehicle, clear the road!' },
        },
    },

    ---@field onStart: function [CLIENT - called when the player starts using the megaphone]
    onStart = function() end,

    ---@field onStop: function [CLIENT - called when the player stops using the megaphone]
    onStop = function() end,
}
