while not Config do Citizen.Wait(1) end

Config.RadioList = {}

---@field Enabled: boolean [master toggle for the radio list HUD feature]
Config.RadioList.Enabled = true

---@field ToggleKey: string|boolean [key to toggle the radio list HUD (false to disable the keybind)]
Config.RadioList.ToggleKey = 'G'

---@field MoveCommand: string|boolean [chat command to reposition the radio list HUD (false to disable)]
Config.RadioList.MoveCommand = 'radiolist'
-- Block radio transmission (pma-voice) while the player is cuffed
Config.RadioList.BlockWhenCuffed = true

---@field EveryoneCanUse: boolean [true = every player who joins a radio channel (any radio item/resource that uses pma-voice) gets the radio list HUD, RestrictedJobs is ignored; false = only RestrictedJobs]
Config.RadioList.EveryoneCanUse = false

---@field RestrictedJobs: table|boolean [jobs (and min grade) that can see the HUD - { jobName = minGrade } (false = everyone on a channel, same as EveryoneCanUse = true)]
Config.RadioList.RestrictedJobs = {
    ['police'] = 0,
    ['sheriff'] = 0,
}

---@field ChangePageKeys: table [keys to page the user list when more than 5 users connected - { left: string, right: string }]
Config.RadioList.ChangePageKeys = {
    ['left'] = 'LEFT',
    ['right'] = 'RIGHT',
}

---@field ChannelNames: table [friendly names shown beside the channel number, keyed by channel string = name]
Config.RadioList.ChannelNames = {
    ['1'] = 'LSPD',
    ['2'] = 'LSPD',
    ['3'] = 'LSPD',
    ['4'] = 'SHERIFF',
    ['5'] = 'SHERIFF',
}

-- Department-only channels (pma-voice channel checks): players whose job does not match can't
-- join them. true = every police job (Config.Jobs), or a list { 'sheriff' } / map { ['sheriff'] = 0 }.
-- Remove a line to leave that channel open to everyone.
Config.RadioList.ChannelJobs = {
    ['1'] = true,
    ['2'] = true,
    ['3'] = true,
    ['4'] = true,
    ['5'] = true,
}

-- Police scanner for civilians: using the item switches it on/off. While on, the holder gets a
-- short text line for police radio codes and alerts `delay` seconds after they happen
-- (no voice: pma-voice can't relay radio audio with a delay).
Config.RadioList.Scanner = {
    enabled = true,
    item = 'police_scanner',
    delay = 20,
    showStreet = true,  -- false = only the code and label
}

---@field RadialChannels: table [channels offered in the police radial menu - list of { channel: number, label: string, icon: string }]
Config.RadioList.RadialChannels = {
    { channel = 1, label = 'LSPD #1', icon = 'walkie-talkie' },
    { channel = 2, label = 'LSPD #2', icon = 'walkie-talkie' },
    { channel = 3, label = 'LSPD #3', icon = 'walkie-talkie' },
    { channel = 4, label = 'Sheriff #1', icon = 'walkie-talkie' },
    { channel = 5, label = 'Sheriff #2', icon = 'walkie-talkie' },
}

---@field GetBadge: function [SERVER - return the badge/callsign string beside a player (nil to hide) - (playerId: number, identifier: string)]
Config.RadioList.GetBadge = function(playerId, identifier)
    -- callsign set from the action menu (Config.GPS.units); return nil to hide
    return Player(playerId).state.callsign
end

---@field RadioAnimations: table [radio talk animations - list of { label: string, animDict: string, animClip: string, animFlag: number, prop?: table, isDefault?: boolean }]
Config.RadioAnimations = {
    {
        label = 'Holding radio',
        animDict = 'anim@male@holding_radio',
        animClip = 'holding_radio_clip',
        animFlag = 50,
        prop = {
            model = 'prop_cs_hand_radio',
            bone = 6286,
            coords = vector3(0.08, 0.03, -0.01),
            rotation = vector3(-59.99, 15.54, -52.55),
        }
    },
    {
        label = 'Fast talk',
        animDict = 'random@arrests',
        animClip = 'generic_radio_chatter',
        animFlag = 50,
        isDefault = true,
    },
    {
        label = 'Slow talk',
        animDict = 'amb@code_human_police_investigate@idle_a',
        animClip = 'idle_b',
        animFlag = 50,
    }
}

-- ## Radio codes ---------------------------------------------------------------
-- Officers hold the radio code key, pick a code on the wheel and release. The code
-- becomes their status in the radio list, dispatch answers (text + optional sound)
-- and the code is forwarded to the configured units with the officer's location.
--
-- Sounds (`sound` = dispatch answer for the sender, `alertSound` = what receivers hear):
--   { frontend = 'Start_Squelch', set = 'CB_RADIO_SFX' }  -- GTA frontend sound
--   { scanner = 'LAMAR_1_POLICE_LOST' }                   -- unmodified GTA police scanner report (PlayPoliceReport)
--   { file = 'dispatch_copy', volume = 0.5 }              -- your own pre-recorded file: web/build/sounds/dispatch_copy.ogg
--   false                                                 -- silent
--
-- Response text placeholders: {unit} (badge/callsign or name), {name}, {badge}, {code},
-- {label}, {street}, {count} (how many units were notified).
--
-- forward = {
--     channel = true,              -- everyone on the sender's current radio channel (pma-voice)
--     channels = { 1, 2 },         -- these radio channels
--     jobs = true,                 -- every job in Config.Jobs (all police departments)
--     jobs = { 'police', 'ambulance' }  or  { police = 0, sheriff = 2 }  -- jobs (and min grade)
--     includeSelf = false,         -- also show the alert to the sender
-- }

Config.RadioCodes = {
    ---@field Enabled: boolean [master toggle for the radio code wheel]
    Enabled = true,

    ---@field Key: string|boolean [key that opens the radio code wheel ('' = keybind without a default key, players bind it in Settings > Key Bindings > FiveM; false = no keybind). F6 belongs to the police action menu, which also has every code in its Codes category]
    Key = '',

    ---@field HoldToOpen: boolean [true = hold the key, aim at a code and release; false = press to open, click a code]
    HoldToOpen = true,

    ---@field Command: string|boolean [chat command that opens the wheel (false to disable)]
    Command = 'radiocodes',

    ---@field Jobs: table|boolean [who can use radio codes - { jobName = minGrade } (false = Config.Jobs)]
    Jobs = false,

    ---@field RequireDuty: boolean [only on-duty officers can send codes (frameworks without duty always count as on duty)]
    RequireDuty = true,

    ---@field ShowStatusInRadioList: boolean [show each officer's last status code in the radio list HUD]
    ShowStatusInRadioList = true,

    ---@field Animation: table|boolean [short radio animation when a code is sent (false to disable)]
    Animation = { dict = 'random@arrests', clip = 'generic_radio_chatter', duration = 1800 },

    ---@field Dispatch: table [dispatch answer settings]
    Dispatch = {
        ---@field name: string [who answers - shown on the dispatch card]
        name = 'Dispatch',
        ---@field useNui: boolean [true = dispatch cards (top right), false = framework notifications]
        useNui = true,
        ---@field duration: number [how long (ms) a dispatch card stays on screen]
        duration = 7000,
        ---@field responseDelay: number [ms between the code being sent and dispatch answering]
        responseDelay = 900,
        ---@field sound: table|boolean [default sound for dispatch answers (a code's own `sound` wins)]
        sound = { frontend = 'End_Squelch', set = 'CB_RADIO_SFX' },
        ---@field alertSound: table|boolean [default sound for receivers of a forwarded code (a code's own `alertSound` wins)]
        alertSound = { frontend = 'Start_Squelch', set = 'CB_RADIO_SFX' },
    },

    ---@field Blip: table [default blip for codes with attachLocation - { sprite, color, scale, duration (s), route, flash }]
    Blip = { sprite = 161, color = 3, scale = 1.1, duration = 90, route = false, flash = false },

    ---@field Codes: table [codes on the wheel, in order. Fields:
    --- code: string, label: string, icon?: string, color?: 'green'|'blue'|'yellow'|'orange'|'red'|'purple'|'gray',
    --- status?: boolean (default true: the code becomes the officer's status, false = one-off message),
    --- response?: string (dispatch answer, false/nil = no answer), sound?, alertSound?,
    --- forward?: table (see above), attachLocation?: boolean, blip?: table (overrides Config.RadioCodes.Blip),
    --- cooldown?: number (seconds), priority?: 'normal'|'high'|'critical', panic?: boolean (also raises p_policejob:panic)]
    Codes = {
        {
            code = '10-8', label = 'In service', icon = 'circle-check', color = 'green',
            response = 'Copy {unit}, show you 10-8.',
        },
        {
            code = '10-7', label = 'Out of service', icon = 'circle-x', color = 'gray',
            response = '{unit}, 10-4, show you 10-7.',
        },
        {
            code = '10-6', label = 'Busy', icon = 'clock', color = 'yellow',
            response = '10-4 {unit}, show you busy.',
        },
        {
            code = '10-23', label = 'Arrived on scene', icon = 'map-pin', color = 'blue',
            response = '{unit} on scene at {street}, copy.',
        },
        {
            code = '10-11', label = 'Traffic stop', icon = 'car', color = 'blue',
            response = '{unit}, traffic stop at {street}, copy. Advise if you need another unit.',
            forward = { channel = true },
            attachLocation = true,
            blip = { sprite = 56, color = 3, scale = 0.9, duration = 60 },
            cooldown = 10,
        },
        {
            code = '10-15', label = 'Suspect in custody', icon = 'lock', color = 'purple',
            response = '10-4 {unit}, one in custody.',
            forward = { channel = true },
        },
        {
            code = '10-80', label = 'Pursuit in progress', icon = 'run', color = 'orange', priority = 'high',
            response = 'All units, {unit} is in pursuit near {street}. {count} units notified.',
            forward = { channel = true, jobs = true },
            attachLocation = true,
            blip = { sprite = 227, color = 47, scale = 1.2, duration = 120, flash = true },
            cooldown = 30,
            -- alertSound = { scanner = 'LAMAR_1_POLICE_LOST' }, -- example: a GTA scanner report instead of the squelch
        },
        {
            code = '10-78', label = 'Need backup', icon = 'users-group', color = 'red', priority = 'high',
            response = 'Copy {unit}, backup requested at {street}. {count} units notified.',
            forward = { jobs = true },
            attachLocation = true,
            blip = { sprite = 161, color = 1, scale = 1.3, duration = 120, route = true, flash = true },
            cooldown = 30,
        },
        {
            code = '10-99', label = 'Officer down', icon = 'sos', color = 'red', priority = 'critical',
            response = 'All units, officer down at {street}! {count} units notified.',
            forward = { jobs = true, includeSelf = false },
            attachLocation = true,
            blip = { sprite = 303, color = 1, scale = 1.5, duration = 180, route = true, flash = true },
            alertSound = { frontend = 'Beep_Red', set = 'DLC_HEIST_HACKING_SNAKE_SOUNDS' },
            panic = true,
            cooldown = 60,
        },
        {
            code = '10-4', label = 'Acknowledged', icon = 'check', color = 'green',
            status = false,
            response = false,
            forward = { channel = true },
            sound = { frontend = 'Start_Squelch', set = 'CB_RADIO_SFX' },
            cooldown = 3,
        },
    },
}
