-- Dirty dishes, the sink, the cleanliness of every restaurant and the health inspection.
-- The score (0-100), the plate stock and the last inspection are kept in the database (p_restaurants_hygiene).
Config.Hygiene = {
    enabled = true,

    -- Where the sinks and the dish returns of a restaurant are: [restaurant id] = { ... }.
    --   sinks       = { vec4 }  origin of the sink prop (centre of the top rim between the bowls) + the heading the washer looks at
    --   sinkProps   = true      spawn the sink prop (leave out when the MLO has a sink)
    --   dishReturns = { vec3 }  where customers hand dirty plates back (and staff put down collected ones)
    --   dining      = { coords = vec3, radius = 25.0 }  the dining room: a plate is left where the guest
    --                 ate while they are inside it (default: around the first dish return / kiosk)
    places = {
        -- Burger Shot in Del Perro: the MLO's own sink (the plate goes into its big bowl), dirty plates back on the
        -- right end of the front counter
        ['burgershot'] = {
            sinks = { vec4(-1730.341, -732.249, 10.22, 140.0) },
            dishReturns = { vec3(-1728.526, -725.731, 10.5) },
            dining = { coords = vec3(-1725.217, -724.043, 9.8), radius = 9.0 },
        },
    },

    -- ===== plates ============================================================
    plates = {
        -- false = plates are infinite: nothing is counted, eat-in orders never wait for a clean plate
        -- (dirty plates still appear and still have to be washed for the cleanliness)
        stock = true,
        start = 24,             -- clean plates a restaurant starts with (and its total)
        -- plates that walked out in somebody's pockets are replaced: one clean plate every this many
        -- minutes while the restaurant has fewer than `start` (false = never)
        resupply = 15,
        item = 'dirty_plate',   -- what a picked-up dirty plate is in the pockets
        -- The dishes of an eat-in order are handed out on plates (their metadata carries the restaurant)
        -- and leave a dirty plate when eaten. true = also every dish of the restaurant's menu that is
        -- eaten inside its dining room without that mark: for inventories that keep no metadata.
        eatInByPlace = false,
        -- most plates lying around a restaurant at once; more go straight to the dish return
        maxLying = 12,
        -- where a plate is left, measured from the guest (x = right, y = forward, z = up from the ped's
        -- centre); the client then lets it fall onto whatever is under it (a table, the floor)
        offset = vec3(0.0, 0.45, 0.1),
        models = { dirty = 'p_rs_plate_dirty', clean = 'p_rs_plate_clean', alt = 'prop_cs_plate_01' },
        -- picking a plate up
        pickup = { time = 1200, anim = { dict = 'pickup_object', clip = 'pickup_low', flag = 48 } },
    },

    -- ===== the sink ==========================================================
    sink = {
        model = 'p_rs_sink',
        strokes = 8,        -- scrub strokes for one plate
        minTime = 2.5,      -- seconds one plate takes at the very least (faster reports are ignored)
        strokeGap = 140,    -- ms between two strokes that both count
        cam = { pos = vec3(0.0, -0.55, 0.6), look = vec3(0.0, 0.0, -0.1), fov = 50.0 },
        anim = { dict = 'amb@prop_human_bbq@male@idle_a', clip = 'idle_b', flag = 1 },
        -- where the plate lies while it is washed, from the sink's origin (the left bowl)
        plate = vec3(-0.24, 0.0, -0.17),
    },

    -- ===== cleanliness =======================================================
    -- Points the score (0-100) loses and gains.
    score = {
        start = 90,
        cooked = -0.05,         -- every product off a station: a kitchen gets dirty by being used
        fire = -15,             -- a station caught fire
        burnt = -2,             -- burnt food taken off or thrown away
        spill = -1.5,           -- a drink poured over the brim
        mess = -1,              -- a stack on the board that is no recipe
        -- every minute, for every plate lying around longer than `lyingGrace` minutes
        lying = -0.3, lyingGrace = 3,
        -- every minute while more than `rackFree` dirty plates wait at the dish return, per plate over it
        rack = -0.05, rackFree = 6,
        washed = 1.0,           -- a plate washed
        wiped = 2.0,            -- a station wiped down...
        wipedDirt = 0.5,        -- ...plus this for every bit of dirt on it (see `dirt`)
    },

    -- Stations collect dirt: one for every `perCooked` products, `burnt` / `spill` / `mess` for accidents,
    -- up to `max`. A dirty station can be wiped (target option); a clean one again after `cooldown` seconds.
    dirt = { perCooked = 6, burnt = 2, spill = 2, mess = 1, max = 8, cooldown = 300 },

    -- Wiping a station down is a minigame: the camera looks down at the station's top, the dirt lies on
    -- it (more spots the dirtier the station is) and the player scrubs it off with a sponge (hold the left
    -- mouse button and move the mouse). Burnt-on crust and dried soda need several passes.
    wipe = {
        -- the sponge: the first of these models that is streamed (none: a plain yellow block is drawn)
        model = { 'p_rs_sponge', 'prop_sponge_01' },
        brush = 0.045,          -- metres: radius of what one pass of the sponge cleans
        done = 0.96,            -- part of the dirt that has to be gone; the last bits fade by themselves
        -- dirt spots drawn: base + perDirt x the station's dirt (Config.Hygiene.dirt), at most max.
        -- Burnt-on crust shows up from `burntFrom` dirt (a fire leaves the station at dirt.max).
        spots = { base = 3, perDirt = 1.5, max = 16, burntFrom = 5 },
        -- the server's checks against scripted clients: a wipe takes at least minTime + perDirt x dirt
        -- seconds, the sponge travels at least minDistance + perDirtDistance x dirt metres and never
        -- faster than maxSpeed metres a second. A wipe older than maxTime seconds is forgotten.
        minTime = 2.0, perDirt = 0.4,
        minDistance = 0.4, perDirtDistance = 0.1,
        maxSpeed = 3.0,
        maxTime = 300,
        -- brightness of the drawn dirt and foam (0-255): they are unlit sprites, 255 glows in a dark kitchen
        shade = 205,
        twoSided = false,       -- true = the dirt is drawn from both sides (only if it does not show up at all)
        -- camera: ms to glide in / out, field of view, degrees it looks down, room around the surface
        cam = { enter = 700, leave = 650, fov = 50.0, pitch = 58.0, fill = 1.2 },
        -- what the body does meanwhile (others see it; the player sees the sponge)
        anim = { dict = 'timetable@floyd@clean_kitchen@base', clip = 'base', flag = 49 },
        -- Config.Audio sounds (false = silent): a squish when the sponge first touches, a rub at every turn
        sounds = { start = 'sponge_squish', scrub = 'sponge_scrub' },
        -- The surface that is wiped, per station type (station space: x = right of the cook, y = away,
        -- z = up, from the station's origin): size = width x depth (metres), offset = its centre.
        -- cam = 'station' looks with the kitchen camera of the type instead (an oven's mouth), pitch = own
        -- camera angle. kinds = how often each kind of dirt shows up (grease, sauce, crumbs, soda; burnt
        -- comes by itself on a very dirty station). The height is checked against the prop under it.
        -- A type that is not listed: 0.4 x 0.3 m around its slots.
        kinds = { grease = 3, sauce = 3, crumbs = 2, soda = 1 },
        areas = {
            grill = { size = vec2(1.16, 0.44), offset = vec3(0.0, 0.0, 0.0), kinds = { grease = 5, sauce = 2, crumbs = 1 } },
            fryer = { size = vec2(0.68, 0.09), offset = vec3(0.0, -0.2, 0.06), kinds = { grease = 5, crumbs = 2 } },
            drinks = { size = vec2(0.56, 0.16), offset = vec3(0.0, -0.02, 0.0), pitch = 45.0, kinds = { soda = 5, sauce = 1 } },
            cutting = { size = vec2(0.38, 0.24), offset = vec3(0.0, 0.0, 0.0), kinds = { sauce = 2, crumbs = 3, grease = 1 } },
            board = { size = vec2(0.56, 0.3), offset = vec3(0.0, 0.0, 0.0), kinds = { sauce = 4, crumbs = 3, grease = 2 } },
            coffee = { size = vec2(0.38, 0.12), offset = vec3(0.11, -0.02, 0.0), pitch = 40.0, kinds = { soda = 4, crumbs = 1 } },
            shake = { size = vec2(0.34, 0.12), offset = vec3(0.1, -0.02, 0.0), pitch = 40.0, kinds = { soda = 3, sauce = 2 } },
            pizza_oven = { size = vec2(0.4, 0.3), offset = vec3(0.0, 0.0, 0.0), cam = 'station', kinds = { crumbs = 4, sauce = 2 } },
            wok = { size = vec2(0.46, 0.07), offset = vec3(0.0, -0.212, -0.07), kinds = { grease = 4, sauce = 2 } },
        },
    },

    -- A dirty kitchen cooks a little worse: from `from` points down, the quality of everything
    -- handed out falls evenly to x `worst` at 0 points. false = cleanliness never touches the quality.
    quality = { from = 60, worst = 0.85 },

    -- ===== health inspection =================================================
    inspection = {
        enabled = true,
        -- hours (real time) between two inspections of a restaurant, picked at random in this range
        interval = { 20, 28 },
        needStaff = true,       -- only while an employee is online (it waits for one otherwise)
        -- first grade whose `min` the score reaches; the text is rs_grade_<grade>
        grades = {
            { min = 85, grade = 'A' },
            { min = 65, grade = 'B' },
            { min = 45, grade = 'C' },
            { min = 0, grade = 'D' },
        },
        fine = 2500,            -- taken from the society account for the worst grade (false = no fine)
        -- the worst grade this many times in a row closes the kiosks for `closeMinutes` (false = never)
        closeAfter = 2,
        closeMinutes = 30,
        -- /<command> <restaurant id> runs an inspection now (admins: ace group.admin; false = no command).
        -- Other scripts: exports.p_restaurants:inspect(restaurantId)
        command = 'rsinspect',
    },
}
