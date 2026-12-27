while not Config do Citizen.Wait(1) end

-- Traffic stop: F6 action menu > Vehicle > Traffic stop on the vehicle in front (or the
-- command below). Pull over > licence & registration > run plate > check licence >
-- ticket (modules/tickets), warning or release. HUD only: a step strip with key hints.
Config.TrafficStop = {
    ---@field Enabled: boolean [master toggle for traffic stops]
    Enabled = true,

    ---@field Command: string|false [chat command that starts a stop on the vehicle in front (useful with Config.ActionMenu.Style = 'ox'), false = action menu only]
    Command = 'trafficstop',

    ---@field Distance: number [max distance (metres) to the vehicle in front when starting a stop]
    Distance = 25.0,

    ---@field DocsDistance: number [max distance (metres) between the officer (on foot) and the stopped vehicle to ask for documents / order the driver out]
    DocsDistance = 4.0,

    ---@field EndDistance: number [the stop ends by itself when the officer and the vehicle get this far apart (metres)]
    EndDistance = 80.0,

    ---@field PullOverTimeout: number [ms an NPC driver gets to come to a stop]
    PullOverTimeout = 15000,

    ---@field RunPlateTime: number [ms the plate check takes]
    RunPlateTime = 3000,

    ---@field NpcFleeChance: number [0-100 chance that an NPC driver flees instead of pulling over]
    NpcFleeChance = 10,

    ---@field LicenceClasses: table [player licences (p_bridge getPlayerLicenses names) shown as driving classes on the licence card - { [licenceName] = class }. No match = "No licence"]
    LicenceClasses = {
        drive = 'B',
        driver = 'B',
        drive_bike = 'A',
        drive_truck = 'C',
    },

    ---@field Npc: table [generated documents of NPC drivers (kept per plate while the resource runs)]
    Npc = {
        ---@field FirstNames: table
        FirstNames = { 'Hector', 'Ava', 'Marcus', 'Lena', 'Tyrone', 'Sofia', 'Dale', 'Nina', 'Victor', 'Rosa', 'Kenny', 'Maya' },
        ---@field LastNames: table
        LastNames = { 'Ramos', 'Kowalski', 'Bennett', 'Ortiz', 'Fletcher', 'Nguyen', 'Walsh', 'Duarte', 'Hayes', 'Moreno', 'Price', 'Silva' },
        ---@field Classes: table [possible licence class sets, one is picked]
        Classes = { { 'B' }, { 'B', 'A1' }, { 'B', 'C' } },
        ---@field ExpiredChance: number [0-100 chance the licence is expired]
        ExpiredChance = 15,
        ---@field SuspendedChance: number [0-100 chance the licence is suspended]
        SuspendedChance = 5,
        ---@field NoLicenceChance: number [0-100 chance the driver has no licence at all]
        NoLicenceChance = 5,
        ---@field MaxPoints: number [highest number of penalty points an NPC can have]
        MaxPoints = 11,
    },

    ---@field Keys: table [keys while a stop is active - { control = GTA control id, label = key shown in the hint }. These controls are blocked for other uses during the stop (T / Y also open the chat)]
    Keys = {
        docs    = { control = 38,  label = 'E' }, -- ask for licence & registration
        out     = { control = 47,  label = 'G' }, -- order the driver out of the vehicle
        ticket  = { control = 245, label = 'T' }, -- ticket (opens the tickets menu for players)
        warning = { control = 246, label = 'Y' }, -- warning, then release
        release = { control = 73,  label = 'X' }, -- release / end the stop
    },
}
