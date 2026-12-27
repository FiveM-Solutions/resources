-- Vehicle records: the service book of every player-owned car (services, repairs, tuning, ECU
-- maps, engine swaps, inspections, accidents, each with the mileage at that moment), odometer
-- tampering, roadworthiness certificates and the police roadside check.
-- Only owned vehicles (Bridge.Vehicles) keep a book; certificates of other cars live in memory.
Config.VehicleRecords = {
    enabled = true,

    book = {
        maxEntries = 150,        -- entries kept per plate; the oldest go first
        -- follow-up writes for the same plate within this many seconds join the entry before
        -- them (a service also stamps the maintenance table, a cart installs item by item)
        mergeWindow = 120,
        -- Workshop app services that leave no trace in the book
        skipServices = { wash = true }
    },

    -- the owner reads the book of the car they sit in or stand next to
    owner = {
        command = 'servicebook', -- false = no command (open it through VehicleRecords.openFor)
        range = 4.0,             -- metres to the car when not sitting in it
        showRange = 3.0          -- how close the other player must be to be shown the book
    },

    odometer = {
        tolerance = 5,           -- km a later reading may sit below an earlier one (rounding)
        -- a rollback leaves the true reading in the car's other control units: the book keeps it
        -- as a hidden reading, so a mechanic's scan flags the car even without earlier entries
        keepTrace = true,

        -- the illegal tool (usable item). The rolled back mileage goes through
        -- Bridge.Vehicles.setMileage, so a mileage HUD with its own cache may write it back
        tool = {
            enabled = true,
            item = 'odometer_tool',
            duration = 12000,    -- ms of fiddling under the dashboard
            maxRollback = 50000, -- km per use
            cooldown = 600,      -- seconds before the same car can be wound back again
            breakChance = 15,    -- % the tool breaks (is removed) after a use
            blockedJobs = { police = true, sheriff = true } -- these jobs cannot use it
        }
    },

    -- major damage of an owned car while driven: the driver's game reports a sharp drop of
    -- body health, the server checks it against its own readings of the car and stores an
    -- accident (insurance claims use these as proof of recent damage)
    accidents = {
        enabled = true,
        threshold = 150,         -- body health lost (of 1000) within one check to count
        pollMs = 250,            -- how often the driver's game samples body health
        syncTolerance = 120,     -- the server's synced body health may sit this much higher
        cooldown = 300,          -- seconds per plate: one crash spree = one entry
        -- the server reads body health and speed of every player-driven car this often (ms) and
        -- keeps this many seconds of readings: the stored damage and speed come from these
        sampleMs = 1000,
        sampleWindow = 8,
        perPlayerHour = 6        -- accidents one driver can put on record per hour (all cars)
    },

    certificate = {
        days = 30,               -- real days a positive inspection keeps the car roadworthy
        negativeRevokes = true   -- a negative inspection ends a running certificate
    },

    police = {
        enabled = true,
        jobs = { 'police', 'sheriff' },
        requireDuty = false,     -- only on-duty officers (Bridge.Framework.CheckJobDuty)
        target = true,           -- "Check vehicle" option on every car
        command = 'checkvehicle', -- false = no command
        range = 4.0,             -- metres to the car
        checkTtl = 300,          -- seconds a check stays open for fines / impound
        -- paid fines go to this society account (false = the money just disappears)
        society = 'police',
        -- what counts as illegal; every violation found can be fined with its own amount
        violations = {
            no_certificate = { enabled = true, fine = 1000 },  -- none or expired
            odometer = { enabled = true, fine = 2500 },        -- inconsistent odometer
            ecu_risk = { enabled = true, fine = 2000, above = 60 }, -- engine risk of the map
            ecu_stage = { enabled = true, fine = 3000, stage = 3 }, -- this stage or higher
            ecu_limiter = { enabled = true, fine = 1500 },     -- speed limiter removed
            ecu_launch = { enabled = false, fine = 1000 },     -- launch control
            ecu_pops = { enabled = false, fine = 500 },        -- pops & bangs map
            ecu_antilag = { enabled = true, fine = 1500 },     -- anti-lag map
            exhaust_decat = { enabled = true, fine = 1500 },   -- catalytic converter removed
            exhaust_straight = { enabled = true, fine = 2500 }, -- straight pipe
            exhaust_valve = { enabled = true, fine = 2500 },   -- valved exhaust, only with the valve open
            nitro = { enabled = true, fine = 5000 },           -- nitrous kit installed
            -- window tint indexes (0 none, 1 pure black, 2 dark smoke, 3 light smoke, 4 stock,
            -- 5 limo, 6 green)
            tint = { enabled = true, fine = 750, levels = { [1] = true, [2] = true, [5] = true } },
            -- the chop shop (config/salvage.lua): a VIN ground off in a rush (digits still
            -- readable), and a fake plate on a car whose VIN still gives it away
            vin_tampered = { enabled = true, fine = 4000 },
            plate_fake = { enabled = true, fine = 3000 }
        },
        -- impound flag hook: called on the server when an officer flags a car. Hand it to your
        -- impound / MDT script here. The event 'p_mechanic:server:vehicleImpoundFlag' fires too.
        ---@type fun(officer: number, plate: string, netId: number, violations: string[])|false
        onImpound = false
    }
}
