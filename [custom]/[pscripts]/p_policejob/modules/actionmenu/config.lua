while not Config do Citizen.Wait(1) end

-- Police action menu: one menu (F6) for every police action - citizen and vehicle
-- interactions, forensics, scene, K9, radio channels, radio codes and tools.
-- It replaces the ox_lib F6 menu and the ox_lib radial entry. Actions run the same
-- target options / commands / module functions as the rest of the script, and show
-- why they are unavailable (no player nearby, target not cuffed, item missing...).
Config.ActionMenu = {
    ---@field Style: string [menu style - 'radial' (two rings: categories inside, actions outside), 'dock' (side panel with tabs) or 'ox' (legacy ox_lib F6 menu + ox_lib radial entry, see Config.Interactions.PoliceMenu)]
    Style = 'radial',

    ---@field Key: string|boolean [default key that opens the menu (players can rebind it in Settings > Key Bindings > FiveM; false = command only)]
    Key = 'F6',

    ---@field Command: string [chat command that opens the menu]
    Command = 'policemenu',

    ---@field PlayerDistance: number [max distance (m) for the closest player the citizen actions target]
    PlayerDistance = 3.0,

    ---@field VehicleDistance: number [max distance (m) for the closest vehicle the vehicle actions target]
    VehicleDistance = 5.0,

    ---@field RefreshInterval: number [ms between context refreshes while the menu is open (closest player / vehicle, enabled actions)]
    RefreshInterval = 300,
    ---@field DriveWhileOpen: boolean [in a vehicle the player keeps driving with the menu open (the mouse picks; letters do not type a search, Q/E/F do nothing in the menu)]
    DriveWhileOpen = true,

    ---@field AllowDutyToggle: boolean [adds Go on duty / Go off duty to the General category (otherwise duty is only changed at the duty points). With Config.RequireDuty the menu then also opens off duty, with every other action disabled]
    AllowDutyToggle = false,

    ---@field MaxPins: number [how many actions a player can pin (pins are saved per player on their PC)]
    MaxPins = 10,

    ---@field DefaultPins: table [action ids pinned until the player changes the pins - see the ids in modules/actionmenu/client.lua]
    DefaultPins = { 'CuffPlayer', 'SearchPlayer', 'StartDragPlayer', 'PutInVehicle', 'ticket', 'objects', 'mdt' },

    ---@field Categories: table [show / hide whole categories]
    Categories = {
        citizen = true,   -- cuff, search, drag, carry, tape, hood, band, jail, ticket
        forensics = true, -- gunpowder, blood, fingerprints, scanner, breathalyzer, drug test, vehicle evidence
        vehicle = true,   -- put in / take out, force door, impound, clamp, tracker, trunk
        scene = true,     -- objects, traffic zones
        k9 = true,        -- deploy + commands (needs Config.K9.enabled)
        radio = true,     -- channels from Config.RadioList.RadialChannels, leave, radio animation
        codes = true,     -- Config.RadioCodes.Codes (needs Config.RadioCodes.Enabled)
        general = true,   -- MDT, radar, siren panel, megaphone, night / thermal vision, hands up
    },

    ---@field HideUnavailable: table [true = an action that can't be used right now is left out of the menu instead of being shown greyed out with the reason. Categories left empty are hidden too]
    HideUnavailable = {
        target = true,     -- needs a player / vehicle that isn't nearby (vehicle actions only show next to a vehicle)
        self = true,       -- needs you on foot / in a vehicle / with a K9 deployed (or not)
        item = true,       -- needs an item you don't carry (breathalyzer, drug test kit...)
        condition = false, -- the target is in the wrong state (Uncuff on a free player, Remove tape with no tape...)
    },

    ---@field Hidden: table [action ids to leave out of the menu, e.g. { 'ZipPlayer', 'thermalvision' }]
    Hidden = {},

    ---@field MaxRecent: number [how many recently used actions the "Recent" ring / list shows (saved per player on their PC); 0 = off]
    MaxRecent = 6,

    ---@field Restrict: table [actions only some grades / jobs may use: [actionId] = min grade (any police job) or a job list / { [job] = minGrade } map]
    Restrict = {
        -- ['JailPlayer'] = 2,                                 -- grade 2+ of any police job
        -- ['impound'] = { ['police'] = 1, ['sheriff'] = 3 },
    },

    ---@field HiddenForJob: table [action ids hidden for one department, e.g. { ['sheriff'] = { 'impound', 'clamp' } }]
    HiddenForJob = {},
}
