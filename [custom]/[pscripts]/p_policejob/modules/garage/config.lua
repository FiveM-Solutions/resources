while not Config do Citizen.Wait(1) end

-- Garage locations are defined in maps/departments/*.lua under `garages`.
Config.Garage = {
    -- Livery / extras / mods applied to job vehicles taken out of the garage, per model name.
    -- Officers can also save their own with /savepreset while sitting in a vehicle (stored on their PC,
    -- it wins over the preset here). Example:
    -- ['police'] = { livery = 1, extras = { [1] = true, [2] = false }, mods = { [11] = 3, [12] = 2 } },
    Presets = {
    },
    PresetCommand = 'savepreset',

    ---@field Enabled: boolean [master toggle for the police garage feature]
    Enabled = true,

    ---@field maxDistance: number [max distance (metres) to interact with the garage ped/point]
    maxDistance = 10.0,

    ---@field PerDepartment: boolean [bind owned (bought) vehicles to a single garage: a vehicle only shows/spawns in the garage it belongs to, and storing it in another allowed garage moves it there. New purchases are bound to the shop's garage when the vehicleShops map entry sets `garage = '<garageKey>'`. Legacy rows without a garage stay visible everywhere until first stored. Also enforces the garage's allowedJobs from the map file]
    PerDepartment = false,

    ---@field ShowParked: boolean [show stored owned vehicles physically parked in the garage, on the bays listed in the garage's `parkingSpots` (maps/departments/*.lua). Officers walk up to a parked car and use "Take Out"; storing a car puts it on a free bay. Garages without parkingSpots (and spawnerMode garages) work as before. Adds a `parking_spot` column to the owned vehicles table automatically]
    ShowParked = true,

    ---@field ParkedVisibility: string ['own' = each officer only sees their own stored cars (private, every officer gets every bay); 'job' = everyone in the job sees the whole fleet stored there (bays are shared, so there must be enough of them). Only the owner can take a car out in both modes]
    ParkedVisibility = 'own',

    ---@field ParkedStreamDistance: number [parked cars are spawned (client-side only) when the player is within this many metres of the garage's bays and removed when they leave]
    ParkedStreamDistance = 80.0,

    ---@field SpotCommand: string | false [placement helper: prints the vehicle's (or your) position as `vector4(...)` to the F8 console and copies it, ready for `parkingSpots`. Allowed with Bridge debug on or the ace `p_policejob.garagespot`. false = disabled]
    SpotCommand = 'garagespot',

    ---@field CustomImages: table [optional per-model preview images, keyed by vehicle model = image URL]
    CustomImages = {
        -- ['police'] = 'https://example.com/police.jpg',
    },
}
