while not Config do Citizen.Wait(1) end

-- All location data (coords, cells, NPCs, etc.) lives in maps/prisons/<mapName>.lua
-- Set the map name in config/shared.lua > Config.PrisonMap
Config.Prison = {
    ---@field Enabled: boolean [master toggle for the prison feature]
    Enabled = true,

    ---@field Jobs: table [jobs that can manage the prison (send to jail, management) - { jobName = minGrade }]
    Jobs = {
        ['police'] = 0,
        -- ['sheriff'] = 0,
    },

    ---@field Commands: table [admin/staff chat commands. Each entry can be toggled on/off and renamed. `restricted` is the ACE permission needed (set to false to allow everyone, or e.g. 'group.admin').]
    Commands = {
        ---@field enabled: boolean [master switch for every command below]
        enabled = true,

        ---@field restricted: string|boolean [ACE permission required for all commands ('group.admin', 'group.mod', ... or false for no restriction)]
        restricted = 'group.admin',

        ---@field allowJobs: boolean [also let players with a job from Config.Prison.Jobs (at its min grade) use these commands; false = only the ACE above]
        allowJobs = true,

        ---@field jobDistance: number|false [max distance (metres) between an officer and the player they /jail; false = no limit. Admins (ACE above) are never limited]
        jobDistance = 10.0,

        ---@field jail: table [/jail [id] [type] [length] [reason] - type is one of 'prison' | 'community' | 'life' (length is in minutes, ignored for 'life')]
        jail = { enabled = true, name = 'jail' },

        ---@field unjail: table [/unjail [id] - release the player with the given server id]
        unjail = { enabled = true, name = 'unjail' },

        ---@field jailtime: table [/jailtime [id] - show the remaining sentence for a player (omit id to check yourself)]
        jailtime = { enabled = true, name = 'jailtime' },

        ---@field prisoners: table [/prisoners - list every currently jailed player]
        prisoners = { enabled = true, name = 'prisoners' },
    },

    ---@field Cells: table [cell assignment - { assignAutomatically: boolean, maxPerCell: number }]
    Cells = {
        assignAutomatically = true,
        maxPerCell = 1,
    },

    ---@field CellStash: table [hidden per-cell stash inmates can use]
    CellStash = {
        ---@field enabled: boolean [enable cell stashes]
        enabled = true,
        ---@field slots: number [item slots in the stash]
        slots = 2,
        ---@field maxWeight: number [max stash weight in grams]
        maxWeight = 8000,
        ---@field label: string [stash display name]
        label = 'Hidden Stash',
        ---@field icon: string [target icon]
        icon = 'fa-solid fa-box-archive',
        ---@field offset: vector3 [interaction point offset from the cell anchor coords]
        offset = vec3(0.25, 1.1, -0.4),
        ---@field radius: number [interaction zone radius in metres]
        radius = 0.5,
    },

    ---@field JailLocker: table [per-citizen jail locker: officers open any locker by citizen id at the department, players open their own at the prison]
    JailLocker = {
        ---@field enabled: boolean [enable the jail locker feature]
        enabled = true,
        ---@field stashPrefix: string [prefix for the per-citizen locker stash ids]
        stashPrefix = 'p_policejob_jail_locker',
        ---@field onJail: string|false [what happens to the inmate's items on arrest - 'locker' moves them into their jail locker, 'wipe' deletes them, false leaves them. 'locker' needs an inventory whose bridge accepts stash ids in addItem (e.g. ox_inventory)]
        onJail = 'locker',
        ---@field keepItems: table [items the inmate keeps on arrest, keyed by item name = true]
        keepItems = {
            -- ['water'] = true,
        },
        ---@field slots: number [item slots per locker]
        slots = 50,
        ---@field maxWeight: number [max locker weight in grams]
        maxWeight = 500000,
        -- Access point locations live in the prison map file
        -- (maps/prisons/<map>.lua > jailLocker.policePoint / .prisonPoint).
    },

    ---@field Zone: table [keep inmates inside the prison: an ox_lib sphere zone teleports them back on exit. Players cleared through the EscapeJail export are never touched]
    Zone = {
        ---@field enabled: boolean [enable the leave-zone teleport-back]
        enabled = true,
        ---@field radius: number [zone radius (metres) around the centre - keep it large enough to cover every inmate job location]
        radius = 200.0,
        ---@field center: vector3|nil [zone centre override; defaults to the map's spawn location]
        center = vec3(1704.9158, 2581.3906, 59.8839),
    },

    ---@field HudPosition: string [where the jail / community service timer is shown - 'top-right' | 'top-left' | 'top-center' | 'center-right' | 'center-left' | 'bottom-right' | 'bottom-left' | 'bottom-center']
    HudPosition = 'top-center',

    ---@field HudStyle: string ['default' = badge, time left, progress bar and the cell / reason line, 'minimal' = one quiet line: a small icon, the clock and a hairline of the time served]
    HudStyle = 'default',

    ---@field HudToggleKey: string|false [default key for showing/hiding the jail HUD (/jailhud), false = no default key]
    HudToggleKey = 'F10',

    ---@field Solitary: table [solitary confinement - { enabled: boolean, maxTime: number(minutes) }]
    Solitary = {
        enabled = true,
        maxTime = 60,
    },

    ---@field Mugshot: table [intake mugshot scene - { enabled: boolean, outfit: table|nil, duration: number(ms) }]
    Mugshot = {
        enabled = true,
        outfit = nil,
        duration = 5000,
    },

    ---@field Commissary: table [legal prison shop - { enabled: boolean, items: { name, price, description? }[] } - label is fetched from the inventory via p_bridge, description is a fallback if the inventory has none]
    Commissary = {
        enabled = true,
        items = {
            { name = 'burger', price = 5, description = 'Basic food' },
            { name = 'water', price = 3, description = 'Stay hydrated' },
            { name = 'bandage', price = 15, description = 'Basic medical' },
            { name = 'cigarette', price = 25, description = 'Smoke break' },
            { name = 'phone', price = 100, description = 'One-time use phone' },
        },
    },

    ---@field IllegalShop: table [black-market prison shop - { enabled: boolean, items: { name, price, description? }[] } - label is fetched from the inventory via p_bridge, description is a fallback if the inventory has none]
    IllegalShop = {
        enabled = true,
        items = {
            { name = 'lockpick', price = 200, description = 'Might come in handy' },
            { name = 'shiv', price = 150, description = 'Improvised weapon' },
            { name = 'radio', price = 300, description = 'Communication device' },
        },
    },

    ---@field Hospital: table [prison infirmary - dead inmates are moved to a free bed and treated instead of respawning outside the prison. Bed locations come from the map file (`hospital.beds`). Revival auto-detects the running ambulance job (see Editable.reviveSystems in editable/client.lua)]
    Hospital = {
        ---@field enabled: boolean [enable the prison infirmary]
        enabled = true,
        ---@field treatTime: number [seconds a dead inmate lies in the bed before being revived]
        treatTime = 30,
    },

    ---@field PrisonJobs: table [inmate work jobs (task locations come from the map file)]
    PrisonJobs = {
        ---@field enabled: boolean [enable inmate jobs]
        enabled = true,
        ---@field creatorAccess: table [job names allowed to edit job locations - list of strings]
        creatorAccess = { 'police', 'sheriff' },
        ---@field stopsPerJob: number [number of randomised task stops per shift]
        stopsPerJob = 5,
        ---@field minigame: table [per-job minigame settings]
        minigame = {
            ---@field perJob: table [minigame per job id.
            --- In-world games (a station of real props at every task stop, worked with the mouse like the p_mechanic minigames): 'laundry' | 'kitchen' | 'cleaning' | 'plates' | 'garden' | 'carwash'
            --- Flat 2D games: 'scrub' | 'wash' | 'rhythm']
            perJob = {
                cleaning = 'cleaning',
                laundry  = 'laundry',
                kitchen  = 'kitchen',
                plates   = 'plates',
                garden   = 'garden',
                carwash  = 'carwash',
            },
            ---@field default: string [fallback minigame when a job id is not listed]
            default = 'scrub',
            ---@field difficulty: number [in-world games, 1-3: more laundry / vegetables / trash, more stirring, and from 2 the shirt's hem shows from the start (remember: sleeves first)]
            difficulty = 1,
            ---@field useCustom: boolean [if true call customRun instead of the built-in minigames]
            useCustom = false,
            ---@field customRun: function [custom minigame, must return a boolean success - (jobDef: table)]
            customRun = function(jobDef)
                return true
            end,
        },
        ---@field world: table [in-world job stations (props from stream/prop_pj_*). A task point in the map file can be a vec4 to fix which way its station faces; a vec3 station turns to face the inmate and away from walls]
        world = {
            ---@field maxStrikes: number [mistakes before the task fails and has to be started again]
            maxStrikes = 3,
            ---@field washTime: number [seconds the washer runs]
            washTime = 6,
            ---@field shirts: table [laundry bundles to wash and fold, per difficulty 1-3 (max 6)]
            shirts = { 4, 5, 6 },
            ---@field vegetables: table [vegetables to cut for the soup, per difficulty 1-3 (max 4)]
            vegetables = { 2, 3, 4 },
            ---@field trash: table [pieces of trash to bag, per difficulty 1-3]
            trash = { 4, 5, 6 },
            -- Each garden stop supplies one shared batch. Kitchen duty can still use pantry stock.
            gardenCapacity = 50,
            -- Local, locked display vehicle. The wash targets are measured on this sedan.
            washVehicle = 'police',
            ---@field mapFurniture: table [use the prison map's own furniture. Where the MLO already has a counter / table at a station's spot (same height within tolerance), that prop is not spawned and the board, vegetables, pot and shirts go on the map's one. Where the map has none, the station spawns its own as before. A vec3 task point looks for such furniture within 3 m first; a vec4 one is used exactly where it is]
            mapFurniture = {
                ---@field enabled: boolean [false: every station always spawns its own furniture]
                enabled = true,
                ---@field parts: table [which station props may be the map's: kitchen_counter, fold_table, stove (the pot then stands on the map's stove or counter top; the gas knob the inmate turns is still the station's own, on its front)]
                parts = { kitchen_counter = true, fold_table = true, stove = true },
                ---@field jobs: table [per job, false keeps spawning its own furniture - { laundry = boolean, kitchen = boolean }]
                jobs = { laundry = true, kitchen = true },
                ---@field tolerance: number [how much higher or lower (metres) the map's top may be than the station prop's]
                tolerance = 0.12,
            },
            ---@field kitchen: table [the kitchen job: a shift cooks one meal, one task of it at each stop]
            kitchen = {
                ---@field tasks: table|false [the task at each stop, in order (repeated when stopsPerJob is longer): 'prep' chop the vegetables, 'cook' cook them, 'serve' fill the trays, 'wash' wash the dirty trays, 'wipe' wipe the counter down, 'soup' the whole soup at one stop (the old kitchen game). false: every stop is the whole soup]
                tasks = { 'prep', 'cook', 'serve', 'wash', 'wipe' },
                ---@field dishes: table [the meals, one picked at random a shift - { id: string, label: string, veg: table (carrot, potato, onion, tomato, pepper), cook: 'pot' | 'pan', colour: {r,g,b} (the served meal), bread: boolean (a roll on each tray) }]
                dishes = {
                    { id = 'soup', label = 'Vegetable soup', veg = { 'carrot', 'potato', 'onion', 'tomato', 'pepper' }, cook = 'pot', colour = { 205, 120, 52 }, bread = true },
                    { id = 'stew', label = 'Potato stew', veg = { 'potato', 'carrot', 'onion' }, cook = 'pot', colour = { 150, 96, 50 }, bread = true },
                    { id = 'fry', label = 'Pepper and tomato fry', veg = { 'pepper', 'tomato', 'onion' }, cook = 'pan', colour = { 185, 70, 42 }, bread = false },
                },
                ---@field portions: table [trays to serve, per difficulty 1-3 (max 3)]
                portions = { 2, 3, 3 },
                ---@field wash: table [dirty trays to wash, per difficulty 1-3 (max 6)]
                wash = { 3, 4, 5 },
                ---@field stains: table [stains to wipe off the counter, per difficulty 1-3]
                stains = { 4, 5, 6 },
            },
        },
        ---@field dirtProps: table [decorative dirt props scattered at the active task point (not used by the in-world cleaning station, which has its own trash)]
        dirtProps = {
            ---@field enabled: boolean [enable dirt props]
            enabled = true,
            ---@field jobs: table [job ids that spawn dirt - { jobId = boolean }]
            jobs = { cleaning = true },
            ---@field models: table [prop models scattered at random - list of strings]
            models = {
                'prop_rub_binbag_03',
                'prop_rub_binbag_01',
                'prop_cardbordbox_01',
                'prop_rub_carrier_01',
                'prop_paper_bag_01',
            },
            ---@field count: number [props per task point]
            count = 5,
            ---@field radius: number [scatter radius (metres) around the point]
            radius = 1.6,
        },
        ---@field stopBlip: table [current task blip - { sprite: number, color: number, scale: number, label: string }]
        stopBlip = { sprite = 280, color = 5, scale = 0.9, label = 'Prison Task' },
        ---@field stopMarker: table [marker over the current task: p_bridge's marker (job name, distance, a line down onto the station) - { enabled, height, color: {r,g,b,a}, drawDistance }; type and size are for the plain game marker used with an older p_bridge]
        stopMarker = {
            enabled = true,
            type = 2,
            size = 0.35,
            height = 1.4,
            color = { r = 255, g = 170, b = 40, a = 200 },
            drawDistance = 60.0,
        },
        ---@field defaultJobs: table [available inmate jobs - { id, label, description, payment, duration, timeReduction, animation }[]
        --- payment: paid PER COMPLETED TASK, so a full shift pays payment * stopsPerJob (the job menu shows it as "$15 x 5")
        --- duration: cooldown in seconds before the same job can be taken again
        --- timeReduction: months taken off the sentence for a FINISHED shift (not per task). 1 month = 1 in-game minute]
        defaultJobs = {
            {
                id = 'plates',
                label = 'Licence Plate Press',
                description = 'Cut, file, stamp, ink and stack plates',
                payment = 12,
                duration = 40,
                timeReduction = 6,
                animation = { dict = 'mini@repair', clip = 'fixing_a_ped' },
            },
            {
                id = 'garden',
                label = 'Garden Plot',
                description = 'Weed, plant, water and harvest vegetables for the prison kitchen',
                payment = 12,
                duration = 40,
                timeReduction = 6,
                animation = { dict = 'mini@repair', clip = 'fixing_a_ped' },
            },
            {
                id = 'carwash',
                label = 'Fleet Car Wash',
                description = 'Soap, scrub, clean the wheels, rinse and dry a patrol car',
                payment = 10,
                duration = 30,
                timeReduction = 5,
                animation = { dict = 'mini@repair', clip = 'fixing_a_ped' },
            },
            {
                id = 'cleaning',
                label = 'Cleaning Duty',
                description = 'Clean the prison facilities',
                payment = 10,
                duration = 30,
                timeReduction = 5,
                animation = { dict = 'anim@amb@drug_field_workers@rake@male_a@base', clip = 'base' },
            },
            {
                id = 'laundry',
                label = 'Laundry Service',
                description = 'Wash and fold prison uniforms',
                payment = 15,
                duration = 45,
                timeReduction = 8,
                animation = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinic_loop_mechandplayer' },
            },
            {
                id = 'kitchen',
                label = 'Kitchen Duty',
                description = 'Help prepare meals',
                payment = 12,
                duration = 40,
                timeReduction = 6,
                animation = { dict = 'mini@repair', clip = 'fixing_a_player' },
            },
        },
    },

    ---@field PrisonLife: table [NPC prison life - { enabled: boolean, trading: { enabled: boolean, distance: number } }]
    PrisonLife = {
        enabled = true,
        trading = {
            enabled = true,
            distance = 3.0,
        },
    },

    ---@field CommunityService: table [community service flow (locations come from the map file)]
    CommunityService = {
        ---@field enabled: boolean [enable community service]
        enabled = true,
        ---@field isolatePlayer: boolean [put the player in their own routing bucket so they cannot see or interact with other players]
        isolatePlayer = true,
        ---@field bucketBase: number [base value for the per-player routing bucket (bucket = base + server id)]
        bucketBase = 10000,
        ---@field trashProp: string|table [prop at each task point the player interacts with - a list uses the first model that is streamed]
        trashProp = { 'prop_pj_trash_pile', 'prop_rub_binbag_03' },
        ---@field bagProp: string [bag prop attached to the player's hand after collecting]
        bagProp = 'prop_cs_rub_binbag_01',
        ---@field dumpsterProp: string|table [dumpster prop spawned at the throw point - a list uses the first model that is streamed]
        dumpsterProp = { 'prop_pj_dumpster', 'prop_dumpster_01a' },
        ---@field activePiles: number [how many trash piles are active at once]
        activePiles = 3,
        ---@field generatedSpots: number [candidate trash spots generated around a site's location when the map entry has no hand-placed taskLocations]
        generatedSpots = 8,
        ---@field generatedMinRadius: number [minimum distance (metres) of generated spots from the site centre]
        generatedMinRadius = 8.0,
        ---@field generatedRadius: number [maximum distance (metres) of generated spots from the site centre]
        generatedRadius = 28.0,
        ---@field scatter: number [random scatter (metres) applied to each pile]
        scatter = 1.2,
        ---@field requiredPickups: number [trash items to grab in the minigame]
        requiredPickups = 6,
        ---@field minigameTime: number [seconds allowed for the minigame]
        minigameTime = 16,
        ---@field pickupAnim: table [pickup animation - { dict: string, clip: string }]
        pickupAnim = { dict = 'pickup_object', clip = 'pickup_low' },
        ---@field pickupDuration: number [pickup progress bar duration in milliseconds]
        pickupDuration = 4000,
        ---@field carryAnim: table [carry animation - { dict: string, clip: string }]
        carryAnim  = { dict = 'anim@heists@narcotics@trash', clip = 'idle' },
        ---@field throwAnim: table [throw-away animation - { dict: string, clip: string }]
        throwAnim  = { dict = 'pickup_object', clip = 'putdown_low' },
        ---@field throwDuration: number [throw progress bar duration in milliseconds]
        throwDuration = 2500,
        ---@field respawnDelay: number [how long (ms) before a cleaned pile respawns]
        respawnDelay = 4000,
        ---@field markers: table [floating markers above trash piles and the dumpster - { enabled, type, size, height, dumpsterHeight, drawDistance, pileColor: {r,g,b,a}, dumpsterColor: {r,g,b,a} }]
        markers = {
            enabled = true,
            type = 2,
            size = 0.35,
            height = 1.2,
            dumpsterHeight = 1.9,
            drawDistance = 80.0,
            pileColor = { r = 80, g = 200, b = 80, a = 200 },
            dumpsterColor = { r = 40, g = 120, b = 255, a = 200 },
        },
        ---@field tasks: table [community service task definitions - { id, label, animation: { dict, clip }, duration }[]]
        tasks = {
            {
                id = 'trash_pickup',
                label = 'Trash Pickup',
                animation = { dict = 'anim@amb@drug_field_workers@rake@male_a@base', clip = 'base' },
                duration = 15,
            },
        },
        ---@field tasksPerMinute: number [how many tasks count toward the sentence per minute]
        tasksPerMinute = 2,
    },

    ---@field Minigames: table [global minigame settings - { enabled: boolean, useExternal: boolean, externalExport: function }]
    Minigames = {
        enabled = true,
        useExternal = false,
        externalExport = function()
            return true
        end,
    },

    ---@field OfficerTasks: table [guard duty tasks (patrol waypoints come from the map file)]
    OfficerTasks = {
        ---@field enabled: boolean [enable officer tasks]
        enabled = true,
        ---@field tasks: table [guard task definitions - { id, label, description, icon, duration: number(ms), animation: { dict, clip }|nil }[]]
        tasks = {
            {
                id = 'cell_inspection',
                label = 'Cell Inspection',
                description = 'Inspect cells for contraband',
                icon = 'fa-solid fa-magnifying-glass',
                duration = 15000,
                animation = { dict = 'anim@gangops@facility@servers@bodysearch@', clip = 'player_search' },
            },
            {
                id = 'patrol_route',
                label = 'Patrol Route',
                description = 'Walk the patrol route through the prison',
                icon = 'fa-solid fa-person-walking',
                duration = 0,
                animation = nil,
            },
        },
    },

    ---@field PrisonOutfit: table [clothing applied on intake (set to nil to skip) - { male: table, female: table } of component = drawable]
    PrisonOutfit = {
        male = {
            ['tshirt_1'] = 15,  ['tshirt_2'] = 0,
            ['torso_1'] = 146,  ['torso_2'] = 0,
            ['decals_1'] = 0,   ['decals_2'] = 0,
            ['arms'] = 1,
            ['pants_1'] = 98,   ['pants_2'] = 0,
            ['shoes_1'] = 35,   ['shoes_2'] = 0,
        },
        female = {
            ['tshirt_1'] = 15,  ['tshirt_2'] = 0,
            ['torso_1'] = 153,  ['torso_2'] = 0,
            ['decals_1'] = 0,   ['decals_2'] = 0,
            ['arms'] = 1,
            ['pants_1'] = 99,   ['pants_2'] = 0,
            ['shoes_1'] = 35,   ['shoes_2'] = 0,
        },
    },

    ---@field Sentence: table [sentence timing - { minTime: number, maxTime: number, timeUnit: string, tickRate: number(seconds per tick) }]
    Sentence = {
        minTime = 1,
        maxTime = 120,
        timeUnit = 'minutes',
        tickRate = 60,
    },

    ---@field onPlayerJailed: function [CLIENT - called when the player is jailed - (playerId: number, sentenceData: table)]
    onPlayerJailed = function(playerId, sentenceData)
    end,

    ---@field onPlayerReleased: function [CLIENT - called when the player is released - (playerId: number)]
    onPlayerReleased = function(playerId)
    end,

    ---@field onPlayerJailed_Server: function [SERVER - called when a player is jailed - (playerId: number, targetId: number, sentenceData: table)]
    onPlayerJailed_Server = function(playerId, targetId, sentenceData)
    end,

    ---@field onPlayerReleased_Server: function [SERVER - called when a player is released - (playerId: number)]
    onPlayerReleased_Server = function(playerId)
    end,

    ---@field onPlayerEscaped_Server: function [SERVER - called when a prisoner escapes (EscapeJail export) - wire your dispatch resource here - (playerId: number|nil, sentenceData: table)]
    onPlayerEscaped_Server = function(playerId, sentenceData)
    end,
}
