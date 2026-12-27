while not Config do Citizen.Wait(1) end

Config.Tape = {
    ---@field enabled: boolean [police tape stretched between points the officer aims at]
    enabled = true,

    ---@field command: string|false [chat command that starts it; it is also in the scene template list (/scene)]
    command = 'tape',

    ---@field item: string|false [inventory item one tape takes, false = free]
    item = false,

    ---@field defaultMinutes: number [timer offered when a tape is finished]
    defaultMinutes = 15,

    ---@field maxMinutes: number [longest timer an officer can set]
    maxMinutes = 120,

    ---@field allowPermanent: boolean [0 minutes = stays until an officer takes it down]
    allowPermanent = true,

    ---@field maxPoints: number [points of one tape]
    maxPoints = 8,

    ---@field maxLength: number [longest piece between two points (metres)]
    maxLength = 25.0,

    ---@field maxPerOfficer: number [tapes one officer can have up at once]
    maxPerOfficer = 5,

    ---@field height: number [a point aimed at the ground is put this high (metres), on a pole]
    height = 1.05,

    ---@field pole: string|false [prop under a point aimed at the ground, false = none]
    pole = 'prop_roadpole_01a',

    ---@field drawDistance: number [metres]
    drawDistance = 70.0,
}
