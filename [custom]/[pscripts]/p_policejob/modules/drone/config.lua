while not Config do Citizen.Wait(1) end

Config.Drone = {
    ---@field Enabled: boolean [master toggle for the police drone]
    Enabled = true,

    ---@field Model: string [drone prop (base game). 'ch_prop_casino_drone_02a' is a ~0.8 m quadcopter; 'xs_prop_arena_drone_02' is a smaller one]
    Model = 'ch_prop_casino_drone_02a',

    ---@field Item: string|false [usable item that launches the drone in front of the officer (registered as a usable item); false = no item launch]
    Item = 'police_drone',

    ---@field TrunkLaunch: boolean [add a "Launch drone" target option at the trunk of police vehicles]
    TrunkLaunch = true,

    ---@field VehicleClasses: table [vehicle classes that count as police vehicles for the trunk launch (18 = emergency). Vehicles from the police garage always count]
    VehicleClasses = { [18] = true },

    ---@field BatterySeconds: number [flight time on a full battery]
    BatterySeconds = 300,
    ---@field LowBattery: number [battery % at which the low battery warning shows]
    LowBattery = 20,
    ---@field AutoReturnBattery: number [battery % at which the drone flies home on its own]
    AutoReturnBattery = 10,

    ---@field MaxRange: number [max distance (m) from the operator before the drone returns home on its own. Keep it under ~400 (OneSync culling range)]
    MaxRange = 300.0,
    ---@field WeakSignal: number [share of MaxRange (0-1) at which the weak signal warning shows]
    WeakSignal = 0.9,
    ---@field MaxHeight: number [max height (m) above the ground]
    MaxHeight = 120.0,

    ---@field Speed: number [horizontal speed (m/s)]
    Speed = 14.0,
    ---@field VerticalSpeed: number [climb / descent speed (m/s)]
    VerticalSpeed = 6.0,
    ---@field ReturnSpeed: number [speed (m/s) while flying home on autopilot]
    ReturnSpeed = 16.0,
    ---@field Acceleration: number [how fast the drone reaches the wanted speed (higher = snappier)]
    Acceleration = 3.0,
    ---@field LaunchHeight: number [the drone climbs to this height (m) after launch]
    LaunchHeight = 3.0,

    ---@field FovMin: number [maximum zoom (smallest FOV)]
    FovMin = 10.0,
    ---@field FovMax: number [minimum zoom (largest FOV)]
    FovMax = 70.0,
    ---@field FovStep: number [FOV change per scroll tick]
    FovStep = 3.0,
    ---@field RotateSpeed: number [mouse sensitivity]
    RotateSpeed = 4.0,
    ---@field PitchMin: number [lowest camera pitch (looking down)]
    PitchMin = -89.0,
    ---@field PitchMax: number [highest camera pitch]
    PitchMax = 20.0,

    ---@field ThermalMaxThickness: number [0.0 - 10000.0, how thick surfaces can be before they block thermal vision]
    ThermalMaxThickness = 10000.0,

    ---@field MarkDistance: number [max distance (m) from the drone at which a ped / vehicle can be marked]
    MarkDistance = 200.0,
    ---@field MarkDuration: number [seconds the mark (outline + blip) stays for other officers]
    MarkDuration = 60,
    ---@field MarkShareRadius: number [officers within this distance (m) of the marked target get the blip]
    MarkShareRadius = 1000.0,
    ---@field MarkBlip: table [blip shown to officers for a marked target]
    MarkBlip = { sprite = 1, colour = 1, scale = 0.9 },
    ---@field MarkOutline: table [outline colour of marked targets - { r, g, b, a }. Only drawn on objects: the outline native crashes the game on peds and vehicles, so those get the blip and HUD box only]
    MarkOutline = { 255, 60, 60, 255 },

    ---@field Keys: table [drone keybinds (ox_lib key names); movement is W/A/S/D, Space (up), Left Ctrl (down), mouse (look), scroll (zoom)]
    Keys = {
        ---@field vision: string [cycle Normal -> Night Vision -> Thermal]
        vision = 'N',
        ---@field mark: string [mark / unmark the ped or vehicle in the centre of the view]
        mark = 'E',
        ---@field home: string [fly home and land at the operator (press again to cancel)]
        home = 'H',
        ---@field land: string [land where the drone is and end the flight]
        land = 'BACK',
        ---@field follow: string [follow the marked ped / vehicle on autopilot (press again to stop)]
        follow = 'F',
    },

    ---@field FollowHeight: number [height (m) above the target while following]
    FollowHeight = 25.0,

    ---@field Battery: table [battery carried between flights: a flight starts with what the last one left, it recharges while the drone is packed, a spare battery item swaps in a full one]
    Battery = {
        ---@field Item: string|false [spare battery item (false = every flight starts full)]
        Item = 'drone_battery',
        ---@field RechargePerMinute: number [% recharged per minute while packed away]
        RechargePerMinute = 10,
    },

    ---@field Jammer: table [criminal counter: a usable jammer that knocks police drones out of the sky around it]
    Jammer = {
        ---@field Item: string|false [jammer item (false = off)]
        Item = 'drone_jammer',
        ---@field Radius: number [jam radius (m)]
        Radius = 80.0,
        ---@field Seconds: number [how long one use jams]
        Seconds = 60,
        ---@field Consume: boolean [remove the item on use]
        Consume = true,
        ---@field AlertPolice: boolean [officers get an alert that a jammer is active]
        AlertPolice = true,
    },

    ---@field onStart: function [CLIENT - called when a flight starts - (drone: entity)]
    onStart = function(drone) end,

    ---@field onStop: function [CLIENT - called when a flight ends]
    onStop = function() end,
}
