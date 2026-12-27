Config.Maintenance = {
    enabled = true,

    -- vehicles that never need servicing (police, EMS, fire...): no wear, no service HUD, no
    -- service reminders and no breakdowns from skipped services, and Diagnostics shows their
    -- service parts (oil, brakes, gearbox, tyres, battery, coolant, engine block) as healthy.
    -- Crash damage still counts. A vehicle is exempt when its class OR its model is listed.
    exempt = {
        -- GTA vehicle classes: 18 = emergency (police, ambulance, fire truck), 19 = military,
        -- 15 = helicopters, 16 = planes ... e.g. classes = { [18] = true }
        classes = {},
        -- model names (the spawn names), e.g. 'police', 'police2', 'ambulance', 'firetruk'
        models = {
            -- 'police',
            -- 'ambulance',
        }
    },

    -- service intervals in km, by GTA vehicle class (fallback = default).
    -- classes: 4 = muscle, 5 = sports classic, 6 = sport, 7 = super
    oilIntervals = {
        default = 20000,
        [4] = 12000,
        [5] = 12000,
        [6] = 10000,
        [7] = 5000
    },
    brakeIntervals = {
        default = 30000,
        [4] = 20000,
        [5] = 20000,
        [6] = 15000,
        [7] = 10000
    },
    -- an engine block is worn out after this many km; worn engines lose power
    -- and cap their health until the block is replaced (engine swap app - a
    -- swap or a stock rebuild resets the wear)
    engineLife = {
        default = 150000,
        [6] = 120000,
        [7] = 90000
    },
    -- the gearbox wears out over this many km (diagnostics: transmission health and its fault
    -- codes); the Workshop engine repair service also overhauls the gearbox
    transmissionLife = {
        default = 60000
    },
    -- further wear, each counted in km since its own Workshop service
    tyreLife = {                 -- tread: grip fades as it wears (tire change)
        default = 40000,
        [6] = 25000,
        [7] = 18000
    },
    batteryLife = {              -- an old battery struggles to start the car (battery replacement)
        default = 90000
    },
    coolantLife = {              -- old coolant lets the engine overheat when driven hard (coolant flush)
        default = 60000
    },

    -- what a worn car feels like to drive (each symptom also shows as fault codes in Diagnostics)
    symptoms = {
        enabled = true,
        tyreGripLoss = 0.22,     -- grip lost on fully worn tread (wear starts to bite at half life)
        misfireBelow = 450.0,    -- engine health under which the engine stutters now and then
        batteryFailChance = 45,  -- % chance a worn-out battery will not start the engine on entering
        overheatPerSecond = 2.5, -- engine health cooked away per second while overheating
        overheatFloor = 250.0,   -- overheating alone never takes the engine below this (smokes)
        clutchSlipAbove = 0.8,   -- gearbox wear (0-1) where the clutch starts slipping under load
        brakeGrind = true        -- a grinding warning when braking hard on overdue pads
    },

    -- skipping services has consequences while driving:
    check = {
        intervalMs = 60000,   -- how often the dice roll while driving
        overRangeKm = 5000,   -- overdue distance at which the chance maxes out
        oilMaxChance = 35,    -- % per roll at max overdue: engine takes damage
        brakeMaxChance = 30,  -- % per roll at max overdue: brakes fade for a moment
        brakeWearFactor = 0.35 -- how much braking force overdue pads lose at worst
    },

    -- ceramic brakes: the last option of Brakes in the tuning menu. They come with the car's best
    -- brake variant and bite a little harder still; permanent for the plate until another brakes
    -- option (or Stock) is fitted
    ceramicBrakes = {
        brakeForce = 1.1,     -- on top of the best variant: 1.1 = 10% stronger braking
        price = 14000,        -- fitted, by vehicle class group (Config.TuningParts.classGroups)
        classPrices = { sports = 16000, super = 22000, openwheel = 22000 }
    },

    hud = true,               -- minimal on-screen service chips while driving
    hudWarnKm = 750,          -- start warning this many km before a service is due
    -- how often the numbers are read again while driving (ms, 0 = only on entering and after a
    -- service). Your own HUD: export getVehicleStatus or event p_mechanic/client/vehicleStatus
    hudRefreshMs = 120000
}

--- What fitting ceramic brakes costs on a vehicle class (shared by the menu and the server)
function Config.Maintenance.ceramicPrice(classId)
    local c = Config.Maintenance.ceramicBrakes
    local groups = Config.TuningParts and Config.TuningParts.classGroups or {}
    local group = groups[tonumber(classId) or -1]
    return (group and c.classPrices and c.classPrices[group]) or c.price
end
