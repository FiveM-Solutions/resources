-- Car culture: a 1/4 mile drag strip (Christmas tree, frame-accurate timing, time slips and a
-- best-times board) and car shows where judges score the parked cars and the winner takes the
-- entry fees. Every result is checked on the server; nothing the client reports is trusted.
Config.CarCulture = {
    enabled = true,

    -- ===== drag strip ======================================================
    drag = {
        enabled = true,

        -- `start` is the centre of the start line on the ground, `heading` the direction the cars
        -- race in (GTA heading: 0 = north, 90 = west). The finish line is `length` metres further
        -- along that heading. Lanes sit side by side across the start line, lane 1 on the left.
        -- `staging` is where cars line up: blip, marker and the best-times board.
        -- The default strip is the Sandy Shores airfield runway: check it in game with
        -- /mdev drag.tp and /mdev coords and adjust if the lines do not sit on the tarmac.
        strips = {
            {
                id = 'sandy',
                label = 'Sandy Shores Dragway',
                start = vec3(1100.0, 3074.2, 40.6),
                heading = 285.8,
                lanes = 2,
                laneWidth = 4.5,
                staging = vec3(1071.1, 3066.0, 40.6),
                blip = { sprite = 315, colour = 47, scale = 0.8 }
            }
        },

        length = 402.336,        -- 1/4 mile (m). Keep it: the 60 ft, 330 ft, 1/8 and 1000 ft splits assume it
        shutdown = 250.0,        -- braking area past the finish line (only drawn)
        drawDistance = 160.0,    -- lines and markers are drawn this close to the strip

        -- 'sportsman': three ambers 0.5 s apart, green 0.5 s after the last one
        -- 'pro': all three ambers together, green 0.4 s later
        tree = 'sportsman',
        stageDepth = 0.75,       -- staged = the front of the car is at most this far behind the line (m)
        stageSpeed = 0.5,        -- and the car is (almost) stopped (m/s)
        alignTolerance = 12.0,   -- degrees the car may point away from the strip heading when staging
        pairWaitMs = 10000,      -- a lone staged car waits this long for an opponent in the other lane
        treeDelayMs = 2000,      -- from "both staged" to the first amber
        noLaunchMs = 10000,      -- a car still behind the line this long after the green is pulled
        maxRunMs = 35000,        -- a run that has not finished this long after the green is aborted
        laneTolerance = 0.5,     -- the car's centre may go this far past its lane line before a DQ (m)
        stageKey = 38,           -- E: stage in the lane / open the board at the staging marker

        speedUnit = 'mph',       -- trap speeds on the HUD, slips and board: 'mph' or 'kmh'

        -- server-side plausibility checks of every reported run
        validation = {
            minEt = 6.0,             -- fastest 1/4 mile ET accepted (s)
            maxEt = 40.0,
            minSixty = 1.0,          -- fastest 60 ft accepted (s)
            maxTrapKmh = 380.0,      -- fastest trap speed accepted
            sampleMs = 100,          -- how often the server samples each racing car
            etTolerance = 0.35,      -- reported ET vs the ET the server saw (s, plus two samples)
            trapTolerance = 0.25,    -- reported trap speed vs the top speed the server saw (share)
            laneExtra = 1.0,         -- the server's own lane check is this much more lenient (m)
            -- vehicle types allowed on the strip (server GetVehicleType)
            vehicleTypes = { automobile = true, bike = true }
        },

        -- time slips: every valid run hands each driver an item with the slip in its metadata
        -- (add the item to your inventory's items, see INSTALL/ITEMS). Using it opens the slip; it can be
        -- shown to the nearest player
        slip = {
            enabled = true,
            item = 'drag_slip',
            showRange = 3.0,
            hudSeconds = 12      -- the slip stays on screen this long after a run
        },

        -- best ET per strip; only owned vehicles are stored (plate + model)
        leaderboard = {
            size = 20
        }
    },

    -- ===== car shows =======================================================
    show = {
        enabled = true,
        command = 'carshow',     -- host: start / manage a show here

        -- who may host: anyone with the ace, a listed job (name = lowest grade), or a mechanic
        -- with the tablet permission below (Management > Permissions). Leave a field out to skip it
        host = {
            ace = 'p_mechanic.carshow',
            jobs = { mechanic = 0 },
            permission = 'carculture.host'
        },

        maxShows = 3,            -- shows running at the same time on the server
        radius = { min = 15.0, max = 80.0, default = 35.0 },
        maxFee = 50000,          -- highest entry fee a host can ask
        maxJudges = 5,
        maxEntries = 30,
        judgeRange = 25.0,       -- judges picked when creating must stand this close to the host
        maxMinutes = 90,         -- an unfinished show is cancelled (and refunded) after this
        hostCut = 0.0,           -- share of the prize pool the host keeps (0.1 = 10%)
        allowHostEntry = false,  -- may the host enter a car of their own
        markerColor = { 232, 134, 46, 60 },
        blip = { sprite = 523, colour = 47, scale = 0.8 },

        -- judging categories the host can pick from. `hint` is what the judging panel suggests
        -- a score from: 'paint', 'stance', 'performance', 'cleanliness', 'body' (or leave it out).
        -- Labels come from the locale (carshow_cat_<id>) unless `label` is set here
        categories = {
            { id = 'paint', hint = 'paint' },
            { id = 'stance', hint = 'stance' },
            { id = 'performance', hint = 'performance' },
            { id = 'cleanliness', hint = 'cleanliness' },
            { id = 'bodywork', hint = 'body' },
            { id = 'originality' }
        },

        -- the winner gets this item on top of the prize pool (false = none); metadata carries
        -- the show, the date and the score
        trophy = {
            enabled = true,
            item = 'carshow_trophy'
        },

        resultsSeconds = 15,     -- the results card stays on screen this long
        announceRange = 30.0     -- results reach everyone inside the area plus this margin (m)
    }
}
