-- NPC customers: while a crew is on duty and the workshop is quiet, AI customers drive in with a
-- broken car, park on a drop-off spot and wait. A mechanic takes the job at the customer (keys +
-- a normal work order in the tablet), repairs the car with the Workshop services and hands it
-- back at the customer, who pays the business. Spots live in the map file (maps/*.lua):
--   npcCustomers = {
--       spawn = vec4(...),  -- optional: road point they drive in from (else the nearest road)
--       spots = { { car = vec4(...), wait = vec4(...) }, ... } -- parking spot + where they stand
--   }
-- Coordinates like /mdev coords prints them (player position). Without the key the first
-- tuning zone is used as a single spot.
Config.NpcCustomers = {
    enabled = true,

    -- only these workshop jobs / map ids get customers (nil = all of them)
    jobs = nil,
    locations = nil,

    -- spawning, rolled per workshop job every `tickSeconds`
    tickSeconds = 60,
    cooldownSeconds = 480,     -- at least this long between two customers of one workshop
    chance = 30,               -- % per roll with one mechanic on duty at the workshop
    chancePerMechanic = 10,    -- + this much for every further mechanic on duty there
    maxChance = 75,
    maxOpen = 2,               -- open NPC jobs per workshop at once (also capped by its spots)
    -- customers queue up: the next one only sets off once the last one is parked, and only to a
    -- spot nothing stands on (a player's car, a car on a lift). Set maxOpen = 1 for strictly one
    -- customer car at the workshop at a time
    queue = true,
    spotClearance = 3.0,       -- metres around a parking spot that must be free of other cars
    maxTotal = 6,              -- across the whole server
    presenceRange = 150.0,     -- an on-duty mechanic must be this close to the workshop
    requireDuty = true,        -- taking a job / handing a car back needs the mechanic on duty
    roadSpawn = { min = 70.0, max = 180.0 }, -- distance of the road point when the map has no spawn

    -- timings (seconds)
    driveTimeout = 90,         -- a customer stuck in traffic is put on the spot after this
    waitTimeout = 600,         -- leaves when nobody takes the job within this time
    jobTimeout = 2700,         -- gives up on a taken job after this long (no pay)
    noStaffTimeout = 180,      -- every customer leaves once no mechanic of the job is on duty this long
    despawnSeconds = 35,       -- how long a customer drives away before being removed

    -- customers
    peds = {
        'a_m_m_business_01', 'a_m_y_business_02', 'a_m_m_bevhills_01', 'a_f_y_business_01',
        'a_f_m_bevhills_02', 'a_m_y_hipster_01', 'a_f_y_hipster_02', 'a_m_m_farmer_01',
        'a_m_y_genstreet_01', 'a_f_y_genhot_01', 'a_m_m_salton_02', 'a_m_y_stbla_02'
    },
    names = {
        first = { 'John', 'Mike', 'Anna', 'Kate', 'Tom', 'Lucy', 'Sam', 'Nina', 'Paul', 'Eva', 'Mark', 'Julia' },
        last = { 'Smith', 'Miller', 'Walker', 'Novak', 'Turner', 'Brooks', 'Reed', 'Hayes', 'Price', 'Fisher' }
    },
    scenario = 'WORLD_HUMAN_STAND_IMPATIENT', -- what they do while waiting
    invincible = true,

    -- cars by tier. `class` is the GTA vehicle class the prices are taken for (Config.ServicePrice:
    -- 1 sedans, 2 SUVs, 4 muscle, 6 sports, 7 super). Cars only (they are created as 'automobile')
    tiers = {
        -- grades = which part grade the customer asks for (Config.Salvage.quality), by weight
        { id = 'economy', weight = 50, class = 1, priceMultiplier = 1.0, grades = { aftermarket = 60, oem = 40 },
          models = { 'asea', 'premier', 'emperor', 'ingot', 'stanier', 'primo', 'asterope', 'glendale', 'tailgater', 'fugitive' } },
        { id = 'suv', weight = 25, class = 2, priceMultiplier = 1.1, grades = { aftermarket = 25, oem = 75 },
          models = { 'baller', 'cavalcade', 'granger', 'landstalker', 'seminole', 'mesa', 'patriot' } },
        { id = 'sports', weight = 18, class = 6, priceMultiplier = 1.2, grades = { oem = 60, performance = 40 },
          models = { 'sultan', 'elegy2', 'jester', 'buffalo', 'feltzer2', 'banshee', 'comet2', 'ninef' } },
        { id = 'super', weight = 7, class = 7, priceMultiplier = 1.4, grades = { oem = 30, performance = 70 },
          models = { 'zentorno', 'entityxf', 't20', 'osiris', 'turismor' } }
    },
    mileage = { min = 40000, max = 160000 }, -- what the tablet shows for their car (km)

    -- what can be wrong with the car: 1-3 of these, picked by weight.
    -- value = what the car is set to (engine/body/tank/wheel health 0-1000, dirt 0-15).
    -- oil / brakes are an overdue service (kept in memory, never written to the database)
    faultCount = { min = 1, max = 3 },
    faults = {
        engine = { weight = 30, value = 380.0 },
        body = { weight = 25, value = 520.0 },
        tank = { weight = 10, value = 400.0 },
        wheels = { weight = 15, value = 350.0, count = 2 }, -- how many wheels are bent
        dirt = { weight = 15, value = 12.0 },
        oil = { weight = 20 },
        brakes = { weight = 15 },
        -- only with diagnosis on: nothing on the car shows these until they are checked
        battery = { weight = 15 },
        coolant = { weight = 15 },
        gearbox = { weight = 10 }
    },
    -- the Workshop service (Config.Services) that repairs each fault; its price is what they pay
    services = {
        engine = 'repair_engine', tank = 'repair_engine', body = 'repair_body',
        wheels = 'tire_change', dirt = 'wash', oil = 'oil_change', brakes = 'brake_service',
        battery = 'battery_replace', coolant = 'coolant_flush', gearbox = 'gearbox_service'
    },

    -- The customer describes what the car does, not what is broken. Taking the job starts nothing:
    -- the mechanic finds the cause in the tablet's Diagnostics app (connected to the car), with
    -- checks and a road test, and books the repair. A repair that was not the cause is done at the
    -- shop's cost: the parts are gone and the customer does not pay for it.
    -- A dented door or a dirty car needs no finding out and stays a plain request.
    diagnosis = {
        enabled = true,
        -- the checks, one per fault they can find. Every fault listed here gets a symptom
        checks = {
            engine = { seconds = 10 }, tank = { seconds = 8 }, wheels = { seconds = 8 }, brakes = { seconds = 6 },
            oil = { seconds = 5 }, battery = { seconds = 5 }, coolant = { seconds = 6 }, gearbox = { seconds = 10 }
        },
        -- what the customer can say, and the faults behind it. One fault picks one of its symptoms
        symptoms = {
            no_power = { 'engine', 'oil', 'gearbox' },
            no_start = { 'battery', 'engine', 'tank' },
            overheating = { 'coolant', 'oil', 'engine' },
            braking = { 'brakes', 'wheels' },
            knocking = { 'wheels', 'brakes' },
            revs_flare = { 'gearbox', 'engine' },
            fuel_use = { 'tank', 'engine' },
            warning_light = { 'oil', 'battery', 'coolant' }
        },
        -- a service that also cures another fault: the engine repair overhauls the gearbox too
        alsoCures = { repair_engine = { 'gearbox' } },
        roadTestMetres = 400,    -- driven in the customer's car, the road test says how it feels
        wrongRepairTip = 0.5     -- share of the tip left after a repair that was not the cause
    },
    -- a fault counts as repaired at or above this health / at or below this dirt
    fixedHealth = 900.0,
    fixedDirt = 3.0,

    pay = {
        multiplier = 1.0,        -- on top of the service prices
        -- tip for quick work, counted from taking the job: full tip up to fastMinutes, none
        -- after slowMinutes
        tip = { maxPercent = 25, fastMinutes = 10, slowMinutes = 30 },
        -- car handed back with something still broken: angry customer pays this share of the
        -- services that were done (0 = nothing at all)
        unfixedPercent = 40,
        -- they only pay for faults a Workshop service repaired at the car. With none of that
        -- done they pay this flat fee for the visit at most. Anyone can take a job and hand the
        -- car straight back, so keep it small (0 = nothing)
        callOutFee = 0
    },
    -- a Workshop service on a customer's car only counts when its last step is finished this
    -- close to the car (metres)
    serviceRange = 30.0,

    handbackRange = 15.0,        -- the car must stand this close to the customer when handed back
    driving = { speed = 12.0, style = 786603 } -- arriving / leaving (m/s, driving style flags)
}
