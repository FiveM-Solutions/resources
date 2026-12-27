while not Config do Citizen.Wait(1) end

-- Department item deliveries (modules/delivery). A boss orders equipment in the "Procurement" app of the
-- boss menu PC (Config.BossMenu.Mode = 'native'), pays from the society account, and an armoured truck
-- with NPC guards drives it from a depot to the station. Criminals can buy tips from an informant, stop
-- the truck, breach its rear doors and carry the crates away. Police see the convoy live on the map.
Config.Delivery = {
    ---@field Enabled: boolean [master toggle for orders, convoys, the informant and the robbery]
    Enabled = true,

    ---@field OrderGrades: table | nil [minimum job grade that may place orders, per job - { [jobName] = grade }; nil = the same grades as Config.BossMenu.Grades]
    OrderGrades = nil,

    ---@field DailyOrderCap: number [orders one department (job) may place per real day (server date); 0 = unlimited]
    DailyOrderCap = 3,

    ---@field OnePerDepartment: boolean [only one order per department may be scheduled / on the road at a time]
    OnePerDepartment = true,

    ---@field MaxUnits: number [most item units (sum of all quantities) in one order]
    MaxUnits = 200,

    ---@field AllowCancel: boolean [a boss may cancel an order before the truck leaves the depot; the items (and insurance) are refunded, the tier fee is kept]
    AllowCancel = true,

    ---@field Catalogue: table [what can be ordered - { name = item, price = per unit, category = 'weapons'|'ammo'|'equipment'|..., max = most units per order (optional) }. Item labels come from the inventory]
    Catalogue = {
        { name = 'WEAPON_COMBATPISTOL', price = 60, category = 'weapons', max = 20 },
        { name = 'WEAPON_STUNGUN', price = 60, category = 'weapons', max = 20 },
        { name = 'WEAPON_PUMPSHOTGUN', price = 70, category = 'weapons', max = 10 },
        { name = 'WEAPON_CARBINERIFLE', price = 650, category = 'weapons', max = 10 },
        { name = 'WEAPON_NIGHTSTICK', price = 60, category = 'weapons', max = 20 },
        { name = 'WEAPON_FLASHLIGHT', price = 10, category = 'weapons', max = 20 },
        { name = 'ammo-9', price = 4, category = 'ammo', max = 500 },
        { name = 'ammo-rifle', price = 6, category = 'ammo', max = 500 },
        { name = 'ammo-shotgun', price = 5, category = 'ammo', max = 300 },
        { name = 'vest_normal', price = 150, category = 'equipment', max = 20 },
        { name = 'vest_strong', price = 320, category = 'equipment', max = 10 },
        { name = 'handcuffs', price = 60, category = 'equipment', max = 30 },
        { name = 'radio', price = 30, category = 'equipment', max = 30 },
        { name = 'spikestrip', price = 120, category = 'equipment', max = 10 },
    },

    ---@field Tiers: table [delivery options the boss picks from - fee = flat price on top of the items, window = { min, max } real minutes from the order until the truck leaves the depot (random), guards = guards in the truck (stockade: max 3), escort = an escort car with its own driver + escortGuards follows the truck]
    Tiers = {
        standard = { fee = 1500, window = { 20, 40 }, guards = 1, escort = false, escortGuards = 0 },
        escorted = { fee = 6000, window = { 25, 45 }, guards = 3, escort = true, escortGuards = 3 },
    },

    ---@field Insurance: table [optional insurance bought with the order - price = share of the item value it costs, refund = share of the value of every crate that never reaches the department (robbed, lost, destroyed) paid back to the society]
    Insurance = { enabled = true, price = 0.15, refund = 0.75 },

    ---@field DeliverTo: string ['armoury' = add the items to the department armoury stock (needs Armoury.addStock from modules/departments/server_armoury.lua; falls back to the stash when missing) | 'stash' = put them in the delivery stash of the department]
    DeliverTo = 'stash',

    ---@field Metadata: boolean [give delivered / looted items metadata { department, shipment } and weapons a `serial` (inventories without metadata ignore it) - lets evidence trace stolen department gear]
    Metadata = true,

    ---@field Departments: table [per job: where the truck unloads - label, dropoff = vec4 the truck drives to and parks on, stash = { coords, label, slots, weight } the officers open (DeliverTo 'stash' and the fallback), armoury = armoury key '<map>:<index>' (DeliverTo 'armoury'). A job without an entry uses `default`. Coords below are for fm-mrpd - verify them in-game]
    Departments = {
        default = {
            label = 'LSPD',
            dropoff = vec4(455.85, -1019.05, 28.30, 90.0),
            stash = { coords = vec3(452.30, -1001.60, 30.70), label = 'Delivered supplies', slots = 80, weight = 1000000 },
            armoury = 'fm-mrpd:1',
        },
        -- sheriff = { label = 'BCSO', dropoff = vec4(...), stash = { coords = vec3(...) }, armoury = 'other-map:1' },
    },

    ---@field Depots: table [where trucks leave from (one is picked at random) - label (said by the informant), coords = vec4 on a road, route = optional list of vec3 waypoints towards the station (the truck drives them in order; they also shape the route while nobody is near, so put one at every big turn). Record points with /deliverypoint (Bridge debug on)]
    Depots = {
        { label = 'the docks', coords = vec4(1197.30, -3253.60, 5.90, 90.0), route = {} },
        { label = 'the Murrieta Heights warehouses', coords = vec4(1001.80, -2366.20, 30.50, 175.0), route = {} },
        { label = 'the La Mesa rail yard', coords = vec4(905.60, -1564.80, 30.80, 0.0), route = {} },
    },

    ---@field Convoy: table [the convoy - models, driving and the off-screen simulation]
    Convoy = {
        TruckModel = 'stockade',
        EscortModel = 'granger',
        DriverModel = 's_m_m_security_01',
        GuardModel = 's_m_m_security_01',
        ---@field GuardWeapons: table [one is picked per guard]
        GuardWeapons = { 'WEAPON_CARBINERIFLE', 'WEAPON_PUMPSHOTGUN', 'WEAPON_COMBATPISTOL' },
        GuardArmour = 50,
        GuardAccuracy = 35,         -- 0-100
        GuardHealth = 200,          -- 100 = dies from little, 200 = normal for armed NPCs
        DriveSpeed = 18.0,          -- m/s while driving normally (about 65 km/h)
        FleeSpeed = 28.0,           -- m/s once attacked while the truck still can drive
        DrivingStyle = 786603,      -- normal, obeys traffic
        FleeStyle = 787004,         -- ignores lights, overtakes
        ---@field VirtualSpeed: number [m/s the convoy moves along its route while no player is near (no entity exists then); keep it close to the real average speed]
        VirtualSpeed = 13.0,
        ---@field SpawnDistance: number [metres: the truck is created when a player comes this close to its simulated position]
        SpawnDistance = 300.0,
        ---@field DespawnDistance: number [metres: an undisturbed truck goes back to the simulation when every player is further than this]
        DespawnDistance = 420.0,
        WaypointRadius = 35.0,      -- metres from a waypoint that count as reached
        ArriveRadius = 25.0,        -- metres from the dropoff that count as delivered
        ---@field StuckSeconds: number [the truck has to move 4 m in this time or the owner client runs a recovery (reverse + new route)]
        StuckSeconds = 25,
        ---@field MaxTravelMinutes: number [a convoy still on the road this long after leaving is marked lost (insurance pays)]
        MaxTravelMinutes = 45,
        ---@field DisabledEngineHealth: number [engine health below which the truck gives up and stops]
        DisabledEngineHealth = 250.0,
        ---@field BurstTyres: number [burst tyres (spikes, shots) that stop the truck]
        BurstTyres = 2,
        ---@field CalmDownSeconds: number [an attacked truck that can still drive resumes its route when no attacker was near for this long]
        CalmDownSeconds = 90,
        ---@field CleanupSeconds: number [finished / robbed convoys are deleted once nobody is within 150 m, or at the latest after this]
        CleanupSeconds = 600,
    },

    ---@field Blip: table [live convoy blip for police (every job of Config.Jobs) and informant GPS buyers]
    Blip = { sprite = 67, color = 3, alertColor = 1, intelColor = 1, scale = 0.9, interval = 3000 },

    ---@field Informant: table [the NPC criminals buy tips from]
    Informant = {
        enabled = true,
        model = 'g_m_m_chicold_01',
        coords = vec4(-1159.65, -1521.35, 4.35, 35.0),
        scenario = 'WORLD_HUMAN_SMOKING',
        ---@field access: table [who may talk to him - mode 'notpolice' = everyone except Config.Jobs, 'list' = only `jobs` / `gangs` below (gangs: qb / qbox)]
        access = { mode = 'notpolice', jobs = { 'unemployed' }, gangs = { 'ballas', 'vagos', 'families', 'lostmc' } },
        ---@field account: string [money account the tips are paid from: 'money' (cash) | 'bank']
        account = 'money',
        ---@field tip: table [tier 1: vague info (where from, when, which way) - price]
        tip = { price = 2500 },
        ---@field intel: table [tier 2: the route on the map + live GPS of the truck for `gpsSeconds` - price and / or an item; removeItem = take the item]
        intel = { price = 12000, item = nil, removeItem = false, gpsSeconds = 240 },
    },

    ---@field Robbery: table [stopping, breaching and looting the truck]
    Robbery = {
        ---@field BreachItems: table [items that open the rear doors - skill = ox_lib skillcheck difficulties, seconds = work time, burn = extra seconds before the doors open (thermite), remove = take the item]
        BreachItems = {
            { item = 'thermite', label = 'Thermite', skill = { 'easy', 'medium', 'medium' }, seconds = 8, burn = 15, remove = true },
            { item = 'drill', label = 'Drill', skill = { 'easy', 'medium', 'medium', 'hard' }, seconds = 40, burn = 0, remove = false },
        },
        ---@field PoliceCanBreach: boolean [officers may breach too (normally they secure the truck instead)]
        PoliceCanBreach = false,
        ---@field UnitsPerCrate: number [item units packed into one crate]
        UnitsPerCrate = 25,
        ---@field MaxCrates: number [most crates per truck (bigger orders pack more per crate)]
        MaxCrates = 8,
        CrateModel = 'hei_prop_heist_box',
        ---@field OpenCrateSeconds: number [time to break a carried crate open and take its items]
        OpenCrateSeconds = 6,
        ---@field VehicleCrates: number [most crates one vehicle can hold]
        VehicleCrates = 6,
        ---@field SecureSeconds: number [time an officer needs to secure a stopped / breached truck (the crates still inside go to the department)]
        SecureSeconds = 10,
        ---@field AlertJobs: table | nil [jobs alerted when a convoy is attacked - { 'police', ... }; nil = every job of Config.Jobs]
        AlertJobs = nil,
    },

    -- Police escort: when a truck leaves the depot officers of that department are asked to escort it.
    -- Every officer who stays within `radius` metres of the truck for at least `minMinutes` gets `reward`
    -- (paid from the society when society = true, otherwise from nowhere) once it arrives.
    Escort = { enabled = true, radius = 80.0, minMinutes = 3, reward = 500, account = 'bank', society = true },

    -- GPS trackers hidden in crates: a stolen crate (carried, dropped or in a vehicle) shows on the police map
    -- for `minutes` (chance per crate). Breaking the crate open removes it.
    CrateTracker = { enabled = true, chance = 0.5, minutes = 15, interval = 10, sprite = 478, color = 1 },
}
