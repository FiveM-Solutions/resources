Config.Tuning = {
    requireJob = true,
    adminGroups = { admin = true, superadmin = true },
    applyMode = 'order', -- 'instant' or 'order' (collect parts + manual install)
    openControl = 38,    -- key that opens the tuning menu from the driver seat (38 = E)
    laborRate = 0.15,
    -- true = only boss grades (Config.Jobs[job].bossGrades) can pay for tuning from the workshop account,
    -- everyone else has to bill a customer in "Who pays" (stops employees tuning their own cars on business money)
    workshopPayBossOnly = false,
    projectItem = 'tuning_project',
    installDuration = 6000,
    -- a fitted mod taken back to the factory part (the "Stock" option of every mod slot): labour only
    removePrice = 350,
    -- false = bulletproof tyres can't be bought in the tuning menu, and a tyre change
    -- (workshop service) fits normal tyres again on cars that already have them
    bulletproofTires = true,
    -- vehicle extras (lightbars, push bars, ladders... the model's own extra parts) in the
    -- exterior section, one entry per extra with on / off. Turning an extra on or off makes
    -- the game repair the car, so it is fitted like any other part
    extras = { enabled = true, price = 250 },

    -- price = base + step * optionIndex (capped at cap when set); 'default' used for unlisted categories
    priceRules = {
        default = { base = 900, step = 150 },
        engine = { base = 3500, step = 4800 },
        brakes = { base = 2000, step = 3000 },
        transmission = { base = 3000, step = 4000 },
        suspension = { base = 1500, step = 2600 },
        armor = { base = 4000, step = 7000 },
        turbo = { base = 15000, step = 0 },
        hydraulics = { base = 6000, step = 1500 },
        spoiler = { base = 800, step = 250, cap = 6000 },
        front_bumper = { base = 1000, step = 200, cap = 6000 },
        rear_bumper = { base = 1000, step = 200, cap = 6000 },
        side_skirts = { base = 900, step = 180, cap = 5000 },
        exhaust = { base = 1200, step = 220, cap = 6000 },
        frame = { base = 1200, step = 200, cap = 5000 },
        grille = { base = 700, step = 120, cap = 4000 },
        hood = { base = 1400, step = 220, cap = 6000 },
        fenders = { base = 1600, step = 250, cap = 6000 },
        fenders_right = { base = 1600, step = 250, cap = 6000 },
        roof = { base = 1500, step = 220, cap = 6000 },
        headlights = { base = 1200, step = 100 },
        window_tint = { base = 600, step = 300 },
        plate = { base = 300, step = 60 },
        plate_holder = { base = 250, step = 60, cap = 2000 },
        plate_vanity = { base = 350, step = 60, cap = 2000 },
        horn = { base = 400, step = 45, cap = 2600 },
        livery = { base = 1800, step = 120, cap = 5000 },
        rims = { base = 1800, step = 140, cap = 5200 },
        rims_rear = { base = 1500, step = 120, cap = 4500 },
        tires = { base = 1500, step = 900 },
        interior_trim = { base = 900, step = 130, cap = 4000 },
        ornaments = { base = 500, step = 90, cap = 2500 },
        dashboard = { base = 800, step = 130, cap = 3500 },
        dial_design = { base = 600, step = 110, cap = 3000 },
        door_speakers = { base = 700, step = 150, cap = 3000 },
        seats = { base = 1100, step = 160, cap = 5000 },
        steering_wheel = { base = 900, step = 140, cap = 4000 },
        shifter = { base = 500, step = 90, cap = 2500 },
        plaques = { base = 400, step = 80, cap = 2000 },
        speakers = { base = 900, step = 180, cap = 4000 },
        trunk = { base = 1200, step = 200, cap = 5000 },
        engine_block = { base = 1300, step = 180, cap = 5000 },
        air_filter = { base = 900, step = 140, cap = 4000 },
        struts = { base = 1000, step = 160, cap = 4000 },
        arch_cover = { base = 900, step = 150, cap = 4000 },
        aerials = { base = 500, step = 90, cap = 2500 },
        exterior_trim = { base = 900, step = 140, cap = 4000 },
        tank = { base = 800, step = 130, cap = 3500 },
        windows = { base = 900, step = 150, cap = 4000 }
    },

    -- palette colour price by finish group
    colorPrices = {
        metallic = 700,
        matte = 850,
        util = 550,
        worn = 550,
        metal = 1200,
        normal = 650
    },

    -- custom RGB (hex picker) price; category must be listed here to allow custom colours
    customPrices = {
        primary_color = 1200,
        secondary_color = 1200,
        tyre_smoke = 1100,
        neon = 1300
    },

    colorCategories = {
        primary_color = true,
        secondary_color = true,
        pearlescent = true,
        wheel_color = true,
        interior_color = true,
        dashboard_color = true,
        tyre_smoke = true,
        neon = true
    },

    -- Customer tuning orders: customers configure their car in the tuning zone and submit
    -- an order that lands in the mechanic tablet. Config.Tuning.applyMode picks the pipeline:
    --  'instant' -> accept + payment, then the mechanic applies everything at the vehicle
    --  'order'   -> accept + payment + signed document, then a task list with minigames per part
    Orders = {
        enabled = true,
        customerAccess = true,     -- players without the workshop job can open the menu to order
        -- customers ask first: the workshop's mechanics nearby get an accept/decline dialog and
        -- the menu opens for the customer once one of them accepts
        customerApproval = {
            enabled = true,
            range = 80.0,          -- metres from the customer a mechanic must be to get the request
            requireDuty = false,   -- only on-duty mechanics (Bridge.Framework.CheckJobDuty)
            timeout = 60,          -- seconds the request waits for an answer
            cooldown = 20,         -- seconds between two requests of the same customer
            validFor = 300         -- seconds the customer can reopen the menu after being let in
        },
        maxPending = 3,            -- open (not done/cancelled) orders per customer
        paymentTimeout = 120,      -- seconds the payment dialog stays valid
        signatureTimeout = 180,    -- seconds the signature request stays valid
        requireSignature = true,   -- 'order' mode: customer must sign before installation
        taskMinDuration = 2500,    -- ms a task must at least take before the server accepts it
        applyDuration = 8000,      -- 'instant' mode: progress duration when applying the order
        requirePartPickup = false, -- true = each part is also carried from storage to the car as a
                                   -- box before its job (one trip per part); false = the parts are
                                   -- taken from the stash all at once (listed by name under the task
                                   -- list) and the jobs follow one after another
        -- every real part (turbo, engine kit, gearbox, bodywork...) is carried from storage to
        -- the car before its minigame; jobs with nothing to carry are left out automatically
        -- (paint, respray, ECU flash, engine swap). Override single categories here:
        -- carryParts = { horn = false, stance = true }
        carryParts = {},
        boltProp = 'p_bolt',       -- model used for the real 3D lug nuts on wheel jobs;
                                   -- drop a bolt .ydr into p_mechanic/stream/ and put its
                                   -- model name here. Invalid model = flat point markers

        -- what the mechanic plays while a part is being installed (workbench games, the
        -- plain-progress fallback and the instant apply); no prop is attached
        installAnim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinic_loop_mechandplayer' },

        -- category -> pool of install-task activities ('default' for the rest)
        -- world minigames: 'cables', 'battery', 'bolts', 'fuses', 'torque', 'circuit', 'stance',
        -- 'brakepads', 'tirechange', 'oildrain', 'oilfill', 'nitro', 'tuneup', 'turbo',
        -- 'airfilter', 'gearbox', 'muffler'
        -- 'gearbox' / 'muffler' are done under the car: with it not up on a lift (modules/lifters)
        --              they turn into 'torque' / 'fit'
        -- 'fit'     -> visual part: fetch it from storage (carried box), seat it at its
        --              real spot on the vehicle, then tighten the screws there
        -- 'paint'   -> spray the real car: hold the mouse button and aim at the bodywork, cover
        --              every side (wheels for wheel colour); body colours fade in as you go
        -- 'respray' -> not a minigame: spray-can animation + progress bar (interior colours)
        -- 'film'    -> window tint / livery film laid on the real window or door (games/bodywork.lua)
        -- 'welding' -> a patch welded onto the sill (games/bodywork.lua)
        -- 'progress' -> no minigame at all: install animation + progress bar. Turn the minigame
        --              off for one part with e.g. turbo = { 'progress' }, or for all with
        --              default = { 'progress' }
        minigames = {
            default = { 'bolts', 'torque' },
            -- coils out, valve cover off, new spark plugs torqued in, cover and coils back
            engine = { 'tuneup' },
            -- under the car on the lift: linkage, propshaft and crossmember off, the gearbox down on the
            -- transmission jack and swapped, turned to line its splines up, all bolted back, oil in
            transmission = { 'transmission' },
            -- wheel off, caliper off, new pads in, wheel back on
            brakes = { 'brakepads' },
            -- the stance job (coilovers corner by corner) set to the kit's ride height; with a stance
            -- in the same order one game does both (Config.Tuning.jobSpan)
            suspension = { 'stance' },
            struts = { 'fit' },
            armor = { 'welding' }, -- armour plates welded in along the sills
            -- oil line and V-band off, old turbo unbolted, new gasket and turbo, all torqued back
            turbo = { 'turbo' },
            hydraulics = { 'fit' },
            engine_block = { 'tuneup' },
            -- airbox unclipped, filter swapped, lid clipped down
            air_filter = { 'airfilter' },
            -- the stock airbox out, coupler, pipe, MAF and cone filter in (games/bayjobs.lua)
            intake_type = { 'intake' },
            -- drivetrain swap: the gearbox side of the job
            drivetrain = { 'transmission' },
            headlights = { 'cables', 'fuses', 'battery' },
            neon = { 'cables', 'fuses', 'circuit' },
            tyre_smoke = { 'fuses', 'circuit' },
            horn = { 'cables', 'fuses' },
            speakers = { 'cables', 'circuit' },
            door_speakers = { 'cables', 'circuit' },
            dial_design = { 'circuit', 'cables' },
            steering_wheel = { 'fit' },
            seats = { 'fit' },
            spoiler = { 'fit' },
            front_bumper = { 'fit' },
            rear_bumper = { 'fit' },
            side_skirts = { 'fit' },
            -- under the car on the lift: flange nuts soaked and off, hangers levered off, the old
            -- cat-back down and the new one up, new gasket, hangers on, nuts torqued
            exhaust = { 'catback' },
            exhaust_type = { 'catback' },
            frame = { 'welding' }, -- frame / cage work: welded
            grille = { 'fit' },
            hood = { 'fit' },
            fenders = { 'fit' },
            fenders_right = { 'fit' },
            roof = { 'fit' },
            trunk = { 'fit' },
            arch_cover = { 'fit' },
            aerials = { 'fit' },
            exterior_trim = { 'fit' },
            tank = { 'fit' },
            windows = { 'fit' },
            interior_trim = { 'fit' },
            ornaments = { 'fit' },
            window_tint = { 'film' }, -- film laid on, squeegeed, heated, trimmed and measured
            livery = { 'film' },
            -- sprayed onto the real car with a spray gun, all the way round
            primary_color = { 'paint' },
            secondary_color = { 'paint' },
            pearlescent = { 'paint' },
            wheel_color = { 'paint' },
            chameleon = { 'paint' },
            -- taking a chameleon off puts the car's saved colours back: a quick respray
            chameleon_remove = { 'respray' },
            interior_color = { 'respray' },
            dashboard_color = { 'respray' },
            rims = { 'fit' },
            rims_rear = { 'fit' },
            tires = { 'fit' },
            -- coilovers corner by corner: wheel off, ride height on the spring collar, camber at the
            -- hub, a spacer for a wider track, wheel back on (more corners on harder jobs)
            stance = { 'stance' },
            -- ECU maps are written on the workshop PC; a stage from an order placed before that (or
            -- the 'menu' workflow) is plugged in at the car. An engine swap is a job round the workshop
            -- with its hoist (games/swapjob.lua)
            ecu = { 'cables' },
            engine_swap = { 'engineswap' },
            -- nitrous: the kit; a single cart option can have its own pool
            nitro = { 'nitro' },
            nitro_refill = { 'bolts' },
            nitro_remove = { 'bolts' },
            -- drift chip: a piggyback module between the ECU and its harness in the engine bay
            -- (games/driftchip.lua); taking it out is just the wiring
            drift_chip = { 'driftchip' },
            drift_chip_remove = { 'cables' },
            plate = { 'fit' },
            plate_holder = { 'fit' },
            plate_vanity = { 'fit' }
        },

        -- respray task: base progress duration in ms (+2000 per difficulty level)
        resprayDuration = 6000,

        -- paint jobs ('paint'): before any spraying the ordered colour is matched at the mixing
        -- bench - toners poured into the cup on the scale until the mix matches the colour card.
        -- The formula sheet gives the toners and their grams on easy jobs, only the toners on
        -- medium ones and nothing on hard ones; harder jobs also put more toners on the rack.
        colourMatch = {
            enabled = true,
            chameleon = false,        -- chameleon pigments come ready-mixed: no matching for them
            need = { 90, 93, 95 },    -- match % the mix needs, by job difficulty (1-3)
            capacity = 300            -- grams the cup takes before it has to be tipped out
        },

        -- paint jobs ('paint'): how hard the spraying at the car is. speed multiplies how fast a
        -- pass covers, size the area the gun / sander / polisher covers at once, finishAt how much
        -- of a panel has to be covered before the rest counts as done (spots the camera can't
        -- reach on odd bodywork are filled in with it)
        paint = {
            speed = 1.0,
            size = 1.0,
            finishAt = 0.94
        }
    },

    -- wheel geometry kit; height/track in metres, camber in radians (0.35 rad ~ 20 deg)
    Stance = {
        enabled = true,
        price = 4500,             -- charged for the whole setup, whatever is adjusted
        individualPrice = 2000,   -- surcharge when each wheel is dialled in separately
        minWheels = 4,            -- bikes have no left/right axle pair, so they are skipped
        limits = {
            height = { min = -0.25, max = 0.20, step = 0.005 },
            camber = { min = -0.35, max = 0.35, step = 0.005 },
            track = { min = -0.08, max = 0.25, step = 0.005 },
            -- wheel size / width: fraction of the rim's stock size (0.1 = +10%). Visual only, and the
            -- game takes them on custom rims only (stock rims stay as they are). Remove a line to
            -- hide its slider
            wheelSize = { min = -0.2, max = 0.4, step = 0.01 },
            wheelWidth = { min = -0.3, max = 0.6, step = 0.01 }
        }
    }
}

-- Full GTA vehicle colour palette: { colorId, hex, group, name EN, name PL }
Config.Tuning.Colors = {
    { 0, '#0d1116', 'metallic', 'Black', 'Czarny' },
    { 1, '#1c1d21', 'metallic', 'Graphite Black', 'Grafitowy' },
    { 2, '#32383d', 'metallic', 'Black Steel', 'Czarna stal' },
    { 3, '#454b4f', 'metallic', 'Dark Silver', 'Ciemne srebro' },
    { 4, '#999da0', 'metallic', 'Silver', 'Srebrny' },
    { 5, '#c2c4c6', 'metallic', 'Blue Silver', 'Niebieskie srebro' },
    { 6, '#979a97', 'metallic', 'Steel Gray', 'Stalowy szary' },
    { 7, '#637380', 'metallic', 'Shadow Silver', 'Cieniowane srebro' },
    { 8, '#63625c', 'metallic', 'Stone Silver', 'Kamienne srebro' },
    { 9, '#3c3f47', 'metallic', 'Midnight Silver', 'Nocne srebro' },
    { 10, '#444e54', 'metallic', 'Gun Metal', 'Gun metal' },
    { 11, '#1d2129', 'metallic', 'Anthracite Grey', 'Antracytowy' },
    { 12, '#13181f', 'matte', 'Black', 'Czarny' },
    { 13, '#26282a', 'matte', 'Gray', 'Szary' },
    { 14, '#515554', 'matte', 'Light Grey', 'Jasnoszary' },
    { 15, '#151921', 'util', 'Black', 'Czarny' },
    { 16, '#1e2429', 'util', 'Black Poly', 'Czarny poly' },
    { 17, '#333a3c', 'util', 'Dark Silver', 'Ciemne srebro' },
    { 18, '#8c9095', 'util', 'Silver', 'Srebrny' },
    { 19, '#39434d', 'util', 'Gun Metal', 'Gun metal' },
    { 20, '#506272', 'util', 'Shadow Silver', 'Cieniowane srebro' },
    { 21, '#1e232f', 'worn', 'Black', 'Czarny' },
    { 22, '#363a3f', 'worn', 'Graphite', 'Grafitowy' },
    { 23, '#a0a199', 'worn', 'Silver Grey', 'Srebrnoszary' },
    { 24, '#d3d3d3', 'worn', 'Silver', 'Srebrny' },
    { 25, '#b7bfca', 'worn', 'Blue Silver', 'Niebieskie srebro' },
    { 26, '#778794', 'worn', 'Shadow Silver', 'Cieniowane srebro' },
    { 27, '#c00e1a', 'metallic', 'Red', 'Czerwony' },
    { 28, '#da1918', 'metallic', 'Torino Red', 'Czerwony Torino' },
    { 29, '#b6111b', 'metallic', 'Formula Red', 'Czerwony Formula' },
    { 30, '#a51e23', 'metallic', 'Blaze Red', 'Czerwony Blaze' },
    { 31, '#7b1a22', 'metallic', 'Graceful Red', 'Czerwony Graceful' },
    { 32, '#8e1b1f', 'metallic', 'Garnet Red', 'Czerwony granat' },
    { 33, '#6f1818', 'metallic', 'Desert Red', 'Pustynna czerwień' },
    { 34, '#49111d', 'metallic', 'Cabernet Red', 'Czerwony Cabernet' },
    { 35, '#b60f25', 'metallic', 'Candy Red', 'Czerwony Candy' },
    { 36, '#d44a17', 'metallic', 'Sunrise Orange', 'Pomarańczowy Sunrise' },
    { 37, '#c2944f', 'metallic', 'Classic Gold', 'Klasyczne złoto' },
    { 38, '#f78616', 'metallic', 'Orange', 'Pomarańczowy' },
    { 39, '#cf1f21', 'matte', 'Red', 'Czerwony' },
    { 40, '#732021', 'matte', 'Dark Red', 'Ciemnoczerwony' },
    { 41, '#f27d20', 'matte', 'Orange', 'Pomarańczowy' },
    { 42, '#ffc91f', 'matte', 'Yellow', 'Żółty' },
    { 43, '#9c1016', 'util', 'Red', 'Czerwony' },
    { 44, '#de0f18', 'util', 'Bright Red', 'Jaskrawoczerwony' },
    { 45, '#8f1e17', 'util', 'Garnet Red', 'Czerwony granat' },
    { 46, '#a94744', 'worn', 'Red', 'Czerwony' },
    { 47, '#b16c51', 'worn', 'Golden Red', 'Złota czerwień' },
    { 48, '#371c25', 'worn', 'Dark Red', 'Ciemnoczerwony' },
    { 49, '#132428', 'metallic', 'Dark Green', 'Ciemnozielony' },
    { 50, '#122e2b', 'metallic', 'Racing Green', 'Zieleń wyścigowa' },
    { 51, '#12383c', 'metallic', 'Sea Green', 'Morska zieleń' },
    { 52, '#31423f', 'metallic', 'Olive Green', 'Oliwkowy' },
    { 53, '#155c2d', 'metallic', 'Green', 'Zielony' },
    { 54, '#1b6770', 'metallic', 'Gasoline Green', 'Zieleń benzynowa' },
    { 55, '#66b81f', 'matte', 'Lime Green', 'Limonkowy' },
    { 56, '#22383e', 'util', 'Dark Green', 'Ciemnozielony' },
    { 57, '#1d5a3f', 'util', 'Green', 'Zielony' },
    { 58, '#2d423f', 'worn', 'Dark Green', 'Ciemnozielony' },
    { 59, '#45594b', 'worn', 'Green', 'Zielony' },
    { 60, '#65867f', 'worn', 'Sea Wash', 'Morski' },
    { 61, '#222e46', 'metallic', 'Midnight Blue', 'Nocny niebieski' },
    { 62, '#233155', 'metallic', 'Dark Blue', 'Ciemnoniebieski' },
    { 63, '#304c7e', 'metallic', 'Saxony Blue', 'Niebieski Saxony' },
    { 64, '#47578f', 'metallic', 'Blue', 'Niebieski' },
    { 65, '#637ba7', 'metallic', 'Mariner Blue', 'Niebieski Mariner' },
    { 66, '#394762', 'metallic', 'Harbor Blue', 'Niebieski Harbor' },
    { 67, '#d6e7f1', 'metallic', 'Diamond Blue', 'Diamentowy błękit' },
    { 68, '#76afbe', 'metallic', 'Surf Blue', 'Błękit Surf' },
    { 69, '#345e72', 'metallic', 'Nautical Blue', 'Niebieski Nautical' },
    { 70, '#0b9cf1', 'metallic', 'Bright Blue', 'Jaskrawoniebieski' },
    { 71, '#2f2d52', 'metallic', 'Purple Blue', 'Fioletowoniebieski' },
    { 72, '#282c4d', 'metallic', 'Spinnaker Blue', 'Niebieski Spinnaker' },
    { 73, '#2354a1', 'metallic', 'Ultra Blue', 'Niebieski Ultra' },
    { 74, '#6ea3c6', 'metallic', 'Light Blue', 'Jasnoniebieski' },
    { 75, '#112552', 'util', 'Dark Blue', 'Ciemnoniebieski' },
    { 76, '#1b203e', 'util', 'Midnight Blue', 'Nocny niebieski' },
    { 77, '#275190', 'util', 'Blue', 'Niebieski' },
    { 78, '#608592', 'util', 'Sea Foam Blue', 'Morska piana' },
    { 79, '#2446a8', 'util', 'Lightning Blue', 'Błękit błyskawicy' },
    { 80, '#4271e1', 'util', 'Maui Blue', 'Niebieski Maui' },
    { 81, '#3b39e0', 'util', 'Bright Blue', 'Jaskrawoniebieski' },
    { 82, '#1f2852', 'matte', 'Dark Blue', 'Ciemnoniebieski' },
    { 83, '#253aa7', 'matte', 'Blue', 'Niebieski' },
    { 84, '#1c3551', 'matte', 'Midnight Blue', 'Nocny niebieski' },
    { 85, '#4c5f81', 'worn', 'Dark Blue', 'Ciemnoniebieski' },
    { 86, '#58688e', 'worn', 'Blue', 'Niebieski' },
    { 87, '#74b5d8', 'worn', 'Light Blue', 'Jasnoniebieski' },
    { 88, '#ffcf20', 'metallic', 'Taxi Yellow', 'Żółty taxi' },
    { 89, '#fbe212', 'metallic', 'Race Yellow', 'Żółty wyścigowy' },
    { 90, '#916532', 'metallic', 'Bronze', 'Brązowy metalik' },
    { 91, '#e0e13d', 'metallic', 'Yellow Bird', 'Żółty Bird' },
    { 92, '#98d223', 'metallic', 'Lime', 'Limonkowy' },
    { 93, '#9b8c78', 'metallic', 'Champagne', 'Szampański' },
    { 94, '#503218', 'metallic', 'Pueblo Beige', 'Beż Pueblo' },
    { 95, '#473f2b', 'metallic', 'Dark Ivory', 'Ciemna kość słoniowa' },
    { 96, '#221b19', 'metallic', 'Choco Brown', 'Czekoladowy brąz' },
    { 97, '#653f23', 'metallic', 'Golden Brown', 'Złoty brąz' },
    { 98, '#775c3e', 'metallic', 'Light Brown', 'Jasnobrązowy' },
    { 99, '#ac9975', 'metallic', 'Straw Beige', 'Słomkowy beż' },
    { 100, '#6c6b4b', 'metallic', 'Moss Brown', 'Mchowy brąz' },
    { 101, '#402e2b', 'metallic', 'Biston Brown', 'Brąz Biston' },
    { 102, '#a4965f', 'metallic', 'Beechwood', 'Bukowy' },
    { 103, '#46231a', 'metallic', 'Dark Beechwood', 'Ciemny bukowy' },
    { 104, '#752b19', 'metallic', 'Choco Orange', 'Czekoladowy pomarańcz' },
    { 105, '#bfae7b', 'metallic', 'Beach Sand', 'Piasek plażowy' },
    { 106, '#dfd5b2', 'metallic', 'Sun Bleached Sand', 'Spłowiały piasek' },
    { 107, '#f7edd5', 'metallic', 'Cream', 'Kremowy' },
    { 108, '#3a2a1b', 'util', 'Brown', 'Brązowy' },
    { 109, '#785f33', 'util', 'Medium Brown', 'Średni brąz' },
    { 110, '#b5a079', 'util', 'Light Brown', 'Jasnobrązowy' },
    { 111, '#fffff6', 'metallic', 'White', 'Biały' },
    { 112, '#eaeaea', 'metallic', 'Frost White', 'Mroźna biel' },
    { 113, '#b0ab94', 'worn', 'Honey Beige', 'Miodowy beż' },
    { 114, '#453831', 'worn', 'Brown', 'Brązowy' },
    { 115, '#2a282b', 'worn', 'Dark Brown', 'Ciemnobrązowy' },
    { 116, '#726c57', 'worn', 'Straw Beige', 'Słomkowy beż' },
    { 117, '#6a747c', 'metal', 'Brushed Steel', 'Szczotkowana stal' },
    { 118, '#354158', 'metal', 'Brushed Black Steel', 'Szczotkowana czarna stal' },
    { 119, '#9ba0a8', 'metal', 'Brushed Aluminium', 'Szczotkowane aluminium' },
    { 120, '#5870a1', 'metal', 'Chrome', 'Chrom' },
    { 121, '#eae6de', 'worn', 'Off White', 'Złamana biel' },
    { 122, '#dfddd0', 'util', 'Off White', 'Złamana biel' },
    { 123, '#f2ad2e', 'worn', 'Orange', 'Pomarańczowy' },
    { 124, '#f9a458', 'worn', 'Light Orange', 'Jasnopomarańczowy' },
    { 125, '#83c566', 'metallic', 'Securicor Green', 'Zieleń Securicor' },
    { 126, '#f1cc40', 'worn', 'Taxi Yellow', 'Żółty taxi' },
    { 127, '#4cc3da', 'metallic', 'Police Blue', 'Policyjny błękit' },
    { 128, '#4e6443', 'matte', 'Green', 'Zielony' },
    { 129, '#bcac8f', 'matte', 'Brown', 'Brązowy' },
    { 130, '#f8b658', 'worn', 'Deep Orange', 'Głęboki pomarańcz' },
    { 131, '#fcf9f1', 'matte', 'White', 'Biały' },
    { 132, '#fffffb', 'worn', 'White', 'Biały' },
    { 133, '#81844c', 'worn', 'Olive Army Green', 'Oliwkowy wojskowy' },
    { 134, '#ffffff', 'normal', 'Pure White', 'Czysta biel' },
    { 135, '#f21f99', 'normal', 'Hot Pink', 'Różowy hot' },
    { 136, '#fdd6cd', 'normal', 'Salmon Pink', 'Łososiowy róż' },
    { 137, '#df5891', 'metallic', 'Vermillion Pink', 'Cynobrowy róż' },
    { 138, '#f6ae20', 'normal', 'Orange', 'Pomarańczowy' },
    { 139, '#b0ee6e', 'normal', 'Green', 'Zielony' },
    { 140, '#08e9fa', 'normal', 'Blue', 'Niebieski' },
    { 141, '#0a0c17', 'metallic', 'Black Blue', 'Czarnoniebieski' },
    { 142, '#0c0d18', 'metallic', 'Black Purple', 'Czarnofioletowy' },
    { 143, '#0e0d14', 'metallic', 'Black Red', 'Czarnoczerwony' },
    { 144, '#9f9e8a', 'normal', 'Hunter Green', 'Zieleń myśliwska' },
    { 145, '#621276', 'metallic', 'Purple', 'Fioletowy' },
    { 146, '#0b1421', 'metallic', 'Very Dark Blue', 'Bardzo ciemny niebieski' },
    { 147, '#11141a', 'metallic', 'Modshop Black', 'Czarny Modshop' },
    { 148, '#6b1f7b', 'matte', 'Purple', 'Fioletowy' },
    { 149, '#1e1d22', 'matte', 'Dark Purple', 'Ciemnofioletowy' },
    { 150, '#bc1917', 'metallic', 'Lava Red', 'Czerwień lawy' },
    { 151, '#2d362a', 'matte', 'Forest Green', 'Leśna zieleń' },
    { 152, '#696748', 'matte', 'Olive Drab', 'Oliwkowy' },
    { 153, '#7a6c55', 'matte', 'Desert Brown', 'Pustynny brąz' },
    { 154, '#c3b492', 'matte', 'Desert Tan', 'Pustynny piaskowy' },
    { 155, '#5a6352', 'matte', 'Foliage Green', 'Zieleń listowia' },
    { 156, '#81827f', 'metal', 'Default Alloy', 'Stop aluminiowy' },
    { 157, '#afd6e4', 'metallic', 'Epsilon Blue', 'Błękit Epsilon' },
    { 158, '#7a6440', 'metal', 'Pure Gold', 'Czyste złoto' },
    { 159, '#7f6a48', 'metal', 'Brushed Gold', 'Szczotkowane złoto' }
}

Config.Tuning.ColorById = {}
for i = 1, #Config.Tuning.Colors do
    local c = Config.Tuning.Colors[i]
    Config.Tuning.ColorById[c[1]] = c
end

function Config.Tuning.getModPrice(category, index)
    local rule = Config.Tuning.priceRules[category] or Config.Tuning.priceRules.default
    local price = math.floor((rule.base or 0) + (rule.step or 0) * (index or 0))
    if rule.cap then price = math.min(price, rule.cap) end
    return price
end

function Config.Tuning.getColorPrice(colorId)
    local color = Config.Tuning.ColorById[colorId]
    if not color then return nil end
    return Config.Tuning.colorPrices[color[3]] or 650
end

local STANCE_FIELDS = {
    height = 'height',
    camberFront = 'camber',
    camberRear = 'camber',
    trackFront = 'track',
    trackRear = 'track',
    wheelSize = 'wheelSize',
    wheelWidth = 'wheelWidth'
}

local MAX_STANCE_WHEELS = 10

local function clampStance(value, limit)
    value = tonumber(value)
    if not limit then return 0.0 end
    if not value or value ~= value then return 0.0 end
    if value < limit.min then
        value = limit.min
    elseif value > limit.max then
        value = limit.max
    end
    return math.floor(value * 1000 + 0.5) / 1000
end

function Config.Tuning.getStanceDefaults()
    return {
        height = 0.0,
        camberFront = 0.0,
        camberRear = 0.0,
        trackFront = 0.0,
        trackRear = 0.0,
        wheelSize = 0.0,
        wheelWidth = 0.0,
        individual = false,
        wheels = {}
    }
end

--- Clamps every value to the configured limits; returns nil for anything that is not a table
function Config.Tuning.sanitizeStance(stance)
    if type(stance) ~= 'table' then return nil end
    local limits = Config.Tuning.Stance.limits
    local clean = { individual = stance.individual == true, wheels = {} }

    for field, limit in pairs(STANCE_FIELDS) do
        clean[field] = clampStance(stance[field], limits[limit])
    end

    if clean.individual then
        local wheels = type(stance.wheels) == 'table' and stance.wheels or {}
        for i = 1, MAX_STANCE_WHEELS do
            local wheel = wheels[i]
            if type(wheel) == 'table' then
                clean.wheels[i] = {
                    camber = clampStance(wheel.camber, limits.camber),
                    track = clampStance(wheel.track, limits.track)
                }
            end
        end
    end

    return clean
end

--- True when the setup is factory geometry, i.e. nothing left to store or install
function Config.Tuning.isStanceDefault(stance)
    if type(stance) ~= 'table' then return true end

    for field in pairs(STANCE_FIELDS) do
        if (tonumber(stance[field]) or 0.0) ~= 0.0 then return false end
    end

    if stance.individual and type(stance.wheels) == 'table' then
        for _, wheel in pairs(stance.wheels) do
            if type(wheel) == 'table' then
                if (tonumber(wheel.camber) or 0.0) ~= 0.0 or (tonumber(wheel.track) or 0.0) ~= 0.0 then
                    return false
                end
            end
        end
    end

    return true
end

function Config.Tuning.getStancePrice(stance)
    local cfg = Config.Tuning.Stance
    local price = cfg.price
    if type(stance) == 'table' and stance.individual then price = price + cfg.individualPrice end
    return price
end

-- jobs that have no physical part to carry to the car
local NO_CARRY_GAMES = { paint = true, respray = true, engineswap = true, progress = true }
-- cart options that take something off the car: nothing to bring
local NO_CARRY_OPTIONS = { nitro_remove = true }

--- Minigame pool of a cart item: its option first, then its category, then 'default'
function Config.Tuning.minigamePool(category, option)
    local pools = Config.Tuning.Orders and Config.Tuning.Orders.minigames or {}
    return (option and pools[option]) or pools[category] or pools.default
end

--- Suspension and stance are one job at the wheels (the stance game sets the ride height, camber and
--- spacers): in one order the stance is moved right behind the suspension so both go in together.
--- Reorders `items` in place (shared by client and server)
--- The colour a paint item puts on: 'p:<palette id>' or 'c:<hex>' (custom), nil for anything else
local function paintColour(item)
    local option = item and item.option
    if type(option) ~= 'string' then return nil end
    if option:find('_custom$') then
        return type(item.color) == 'string' and ('c:' .. item.color:lower()) or nil
    end
    local id = option:match('_(%d+)$')
    return id and ('p:' .. id) or nil
end

--- A primary and a secondary colour that are the same colour: the car is sprayed once for both
function Config.Tuning.sameColour(a, b)
    if not a or not b or a.category ~= 'primary_color' or b.category ~= 'secondary_color' then return false end
    local colour = paintColour(a)
    return colour ~= nil and colour == paintColour(b)
end

--- Moves item `second` right behind item `first` in `items` (in place)
local function pairUp(items, first, second)
    if not first or not second or second == first + 1 then return end
    local entry = table.remove(items, second)
    if second < first then first -= 1 end
    table.insert(items, first + 1, entry)
end

function Config.Tuning.pairWheelJobs(items)
    local susp, stance
    for i = 1, #items do
        if items[i].category == 'suspension' then susp = i elseif items[i].category == 'stance' then stance = i end
    end
    pairUp(items, susp, stance)
    -- the same goes for a primary and a secondary colour that match: one paint job sprays both
    local primary, secondary
    for i = 1, #items do
        if items[i].category == 'primary_color' then primary = i elseif items[i].category == 'secondary_color' then secondary = i end
    end
    if primary and secondary and Config.Tuning.sameColour(items[primary], items[secondary]) then
        pairUp(items, primary, secondary)
    end
    return items
end

--- How many order items the job at `index` installs: 2 for a suspension with its stance right
--- behind it, or a primary colour with the same secondary colour right behind it (see
--- pairWheelJobs), else 1
function Config.Tuning.jobSpan(items, index)
    local a, b = items[index], items[index + 1]
    if a and b and a.category == 'suspension' and b.category == 'stance' then return 2 end
    if Config.Tuning.sameColour(a, b) then return 2 end
    return 1
end

--- Moves the job at `from` (with the item it installs together, jobSpan) up to `to`, the rest
--- keeping their order: the mechanic does the jobs in whatever order the parts on them allow.
--- The server and the mechanic's game both move their copy of the list the same way
function Config.Tuning.moveJob(items, from, to)
    if not from or not to or from <= to then return end
    local span = Config.Tuning.jobSpan(items, from)
    local block = {}
    for i = 1, span do block[i] = table.remove(items, from) end
    for i = span, 1, -1 do table.insert(items, to, block[i]) end
end

--- The ride height (m, down negative) a suspension option sets: each level a little lower
function Config.Tuning.suspensionHeight(option)
    local level = tonumber((option or ''):match('^suspension_(%d+)$'))
    if not level then return 0.0 end
    return math.max(-0.1, -0.02 * (level + 1))
end

--- True when installing this category starts by carrying the part from storage to the car
--- (shared by client and server)
function Config.Tuning.carriesPart(category, option)
    local orders = Config.Tuning.Orders
    if not orders or orders.requirePartPickup == false then return false end
    local override = orders.carryParts and (orders.carryParts[option or ''] or orders.carryParts[category])
    if override ~= nil then return override == true end
    if option and NO_CARRY_OPTIONS[option] then return false end
    -- an ECU map is software: nothing to carry
    if category == 'ecu' then return false end
    local pool = Config.Tuning.minigamePool(category, option)
    if not pool then return false end
    for i = 1, #pool do
        if not NO_CARRY_GAMES[pool[i]] then return true end
    end
    return false
end
