-- Everything the kitchen knows how to make. Item names are inventory items (INSTALL/ITEMS).
--
-- How things are drawn: every `visual` may name a `model`. A model that is not streamed (or
-- model = false) is drawn as a flat coloured disc of `radius` x `height` metres, so the kitchen is
-- fully playable before custom props exist. Light colours stay a little grey: pure white glows in game.
-- A model can be one prop, or one per state: model = { raw = 'a', done = 'b', burnt = 'c' }.
-- The prop names are the ones of INSTALL/PROPS.md.

-- ===== tools in the cook's hand ==============================================
-- Station types name one with `tool`, layers / ingredients with `tool` show theirs for a moment.
-- bone: 28422 = right hand, 60309 = left hand. pos / rot are tuned in game per model.
-- A model that is not streamed is skipped: the cook simply holds nothing.
Config.HandTools = {
    -- the cook looks over their own shoulder and would see the tool floating: hide it for them only
    hideOwn = true,
    list = {
        spatula = { model = 'p_rs_spatula', bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
        tongs = { model = 'p_rs_tongs', bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
        knife = { model = 'p_rs_knife', bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
        sauce_bottle = { model = 'p_rs_sauce_bottle', bone = 28422, pos = vec3(0.0, 0.0, -0.08), rot = vec3(0.0, 0.0, 0.0) },
        peel = { model = 'p_rs_pizza_peel', bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
        oil_jug = { model = 'p_rs_oil_jug', bone = 28422, pos = vec3(0.0, 0.0, -0.3), rot = vec3(0.0, 0.0, 0.0) },
        ladle = { model = 'prop_ladel', bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
    },
}

-- ===== station types =========================================================
-- A station type is pure config: it names a `behaviour` and brings its own data. A restaurant
-- places stations of any type listed here (config/restaurants.lua); add your own types freely.
-- Texts of a new type: rs_station_<type> and rs_ui_hint_<type> in locales/*.json.
--
-- Offsets are in the station's own space: x = to the cook's right, y = away from the cook, z = up,
-- measured from the station's `coords` (origin of the station prop, heading = where the cook looks).
--
-- Behaviours:
--   'heat'  things lie on slots and cook on the server's clock. `items`: [raw item] = what it becomes.
--           flip = true          two sides, each done at the item's `side` and burnt at `burn` (grill)
--           turn = { ... }       one timer (`time`), and one turn that has to happen in a window (pizza oven)
--           stir = { ... }       has to be tossed every few seconds or it catches (wok)
--           dishes = { ... }     several ingredients go in one after another instead of one raw item (wok)
--           oil = { ... }        frying oil that wears out (fryer)
--           fire = false         this type never catches fire (see Config.Fire)
--   'pour'  a container under a nozzle, hold to pour, let go in the perfect zone
--   'cut'   timed knife strokes
--   'stack' layers one on top of another, matched against Config.Recipes
-- Behaviours of their own (modules/kitchen/stations/<type>): 'griddle' (heat + flip, an egg is cracked and batter poured
-- with the mouse), 'hotdog' (a roller grill and a dressing spot), 'press' (heat under a lid), 'taco' (a plancha, a prep
-- board where tortillas are filled and folded / rolled, a nachos tray), 'kebab' (a turning meat cone sliced with the
-- mouse, a wrap board), 'donut' (rings fried and flipped in oil, dipped and sprinkled), 'blender' (fruit blended in a jug,
-- poured into a cup), 'sundae' (sauce pumps, toppings, a mixer spindle). Every heat item may carry
-- `pack` = the prop it is packed in when it is taken off (a panini in its paper; only looks).
---@class StationType
---@field behaviour 'heat'|'pour'|'cut'|'stack'|string
---@field icon string            [target icon]
---@field slots vector3[]        [where things lie on the surface]
---@field cam table              [camera while working: pos, look (offsets) and fov]
---@field anim? table            [what the cook's body does meanwhile: scenario, or dict + clip (+ flag)]
---@field tool? string           [key of Config.HandTools.list held while working]
---@field props? table           [props of a station placed with `props = true`: { model, offset = vec3, heading = 0.0 }]
---@field slotProp? table        [a prop standing on every slot: { model, offset = vec3, lift = metres it is raised while the slot is empty }]
---@field itemOffset? vector3    [where the food lies, measured from its slot (inside the basket, in the wok). With a slotProp: only while that prop is streamed]
Config.Stations = {
    -- grill: both sides have to be done. `side` = seconds until a side is done, `burn` = seconds
    -- until that side is burnt. Best quality: flipped and taken off soon after `side`.
    grill = {
        behaviour = 'heat',
        flip = true,
        icon = 'fa-solid fa-fire-burner',
        slots = { vec3(-0.45, 0.0, 0.0), vec3(-0.15, 0.0, 0.0), vec3(0.15, 0.0, 0.0), vec3(0.45, 0.0, 0.0) },
        cam = { pos = vec3(0.0, -0.55, 0.62), look = vec3(0.0, 0.04, 0.0), fov = 55.0 },
        anim = { dict = 'amb@prop_human_bbq@male@idle_a', clip = 'idle_b', flag = 1 },
        tool = 'spatula',
        props = { { model = 'p_rs_grill', offset = vec3(0.0, 0.0, 0.0) } },
        items = {
            raw_patty = { to = 'grilled_patty', side = 20, burn = 38,
                visual = { radius = 0.055, height = 0.02, raw = { 196, 104, 104 }, done = { 104, 62, 38 }, burnt = { 30, 26, 24 },
                    model = { raw = 'p_rs_patty_raw', done = 'p_rs_patty_done', burnt = 'p_rs_patty_burnt' } } },
            raw_bacon = { to = 'grilled_bacon', side = 12, burn = 24,
                visual = { radius = 0.05, height = 0.007, raw = { 214, 138, 132 }, done = { 150, 58, 44 }, burnt = { 36, 26, 24 },
                    model = { raw = 'p_rs_bacon_raw', done = 'p_rs_bacon_done', burnt = 'p_rs_bacon_burnt' } } },
            raw_chicken_breast = { to = 'grilled_chicken_breast', side = 24, burn = 44,
                visual = { radius = 0.055, height = 0.022, raw = { 224, 186, 170 }, done = { 196, 140, 80 }, burnt = { 44, 32, 24 },
                    model = { raw = 'p_rs_chicken_breast_raw', done = 'p_rs_chicken_breast_done', burnt = 'p_rs_chicken_breast_burnt' } } },
            veggie_patty = { to = 'grilled_veggie_patty', side = 16, burn = 32,
                visual = { radius = 0.055, height = 0.02, raw = { 150, 150, 92 }, done = { 118, 96, 52 }, burnt = { 40, 34, 26 },
                    model = { raw = 'p_rs_veggie_patty_raw', done = 'p_rs_veggie_patty_done', burnt = 'p_rs_veggie_patty_burnt' } } },
        },
    },

    -- fryer: one timer. Done at `time`, burnt at `burn`.
    fryer = {
        behaviour = 'heat',
        icon = 'fa-solid fa-temperature-high',
        slots = { vec3(-0.18, 0.0, 0.0), vec3(0.18, 0.0, 0.0) },
        cam = { pos = vec3(0.0, -0.5, 0.58), look = vec3(0.0, 0.04, 0.0), fov = 50.0 },
        anim = { dict = 'amb@prop_human_bbq@male@idle_a', clip = 'idle_b', flag = 1 },
        tool = 'tongs',
        props = { { model = 'p_rs_fryer', offset = vec3(0.0, 0.0, 0.0) } },
        -- The station's origin is the oil surface (p_rs_fryer: two vats 31 x 28 cm at x = -0.18 / 0.18, the deck
        -- 6 cm above the oil). The basket's origin is its bottom (rim 11.6 cm up): frying, it hangs 10 cm deep in the
        -- oil, the rim just out of it; empty, it is lifted 17 cm, out over the deck, and drips back into the vat.
        slotProp = { model = 'p_rs_fryer_basket', offset = vec3(0.0, 0.0, -0.10), lift = 0.17 },
        -- the food lies on the basket's grid, under the oil while it fries
        itemOffset = vec3(0.0, 0.0, -0.095),
        -- Oil. Every portion dropped in wears it. Up to `good` (part of `portions`) it fries like new,
        -- from there the quality falls to `worst` at 100 % and stays there. Changing it takes one `item`
        -- and a minigame, with empty baskets. oil = false: the oil never wears.
        oil = {
            portions = 40,
            good = 0.5,
            worst = 0.6,
            item = 'fryer_oil',
            tool = 'oil_jug',
            -- the body while the fresh oil goes in (the others see it, the cook looks over the shoulder)
            anim = { dict = 'weapon@w_sp_jerrycan', clip = 'fire', flag = 49 },
            -- The oil change, a minigame (modules/kitchen/client.lua, "the oil change"). The camera pulls back over the
            -- fryer and a bucket beside it.
            --   1. the old oil is ladled out: a click on a vat scoops (`scoops` per vat), a click on the bucket (or
            --      within `reach` m of it) empties the ladle. p_rs_ladle: origin in the middle of the bowl's rim (what
            --      follows the mouse), `rim` / `depth` of its bowl, the handle towards the cook turned `yaw` degrees,
            --      `tip` = degrees it rolls to empty, `hover` = how high it
            --      floats over the oil, `dip` = how deep a scoop goes.
            --   2. fresh oil from the jug: held down, it tips and pours where the mouse is. A vat fills in `fill` ms;
            --      let go once its level is in `band` (0-1 of full). Past the brim, or poured next to a vat, it spills
            --      (more than `spillMess` of a vat = a mess for the hygiene module).
            -- bucket.offset: station space, its z is found on whatever is there (a counter, the next machine) when
            -- the game starts; a station of a restaurant may give its own `oilBucket = vec3(...)` (on the side where
            -- there is room) and `oilCam = { pos, look, fov }` (station space).
            -- The server refuses a change finished sooner than `minTime` ms, and drops one not finished in `maxTime` s.
            change = {
                scoops = 3,
                ladle = { model = 'p_rs_ladle', rim = 0.042, depth = 0.034, hover = 0.08, dip = 0.03, yaw = -30.0, tip = 95.0, reach = 0.12 },
                bucket = { model = 'prop_bucket_02a', offset = vec3(0.58, -0.04, -0.30), radius = 0.15, height = 0.34 },
                jug = { model = 'p_rs_oil_jug', spout = vec3(-0.05, -0.016, 0.305), hover = 0.10, pourAt = 0.17, tilt = 105.0 },
                fill = 2600,
                band = { 0.84, 0.97 },
                spillMess = 0.15,
                -- the camera frames the fryer and the bucket by itself: from `pitch` degrees above, at least `min` m away
                cam = { fov = 55.0, pitch = 55.0, min = 0.9, margin = 0.15, back = 1.2 },
                minTime = 6000,
                maxTime = 180,
                -- colours: the old oil in the ladle and the bucket, the bare steel of an empty vat (never pure white)
                old = { 52, 34, 16 }, steel = { 118, 120, 124 },
                sounds = { scoop = 'sponge_squish', empty = 'sponge_squish' },
            },
            -- the fresh oil pouring from the jug: push = how it leaves the spout (m/s, the jug tips to the cook's left)
            stream = { from = vec3(0.0, -0.14, 0.3), push = vec3(-0.22, 0.0, 0.0), width = 0.0055,
                color = { 190, 128, 28 }, sheen = { 236, 206, 132 } },
            -- colour laid over the oil as it gets old (alpha grows with the wear, up to `alpha`) and
            -- the size of one vat around each slot; false = never drawn
            tint = { color = { 38, 22, 10 }, alpha = 190, size = vec2(0.29, 0.26), z = 0.003 },
            -- what frying looks like (only looks): bubbles a second over the basket (`area` = half its size) while
            -- food is in, `burstFactor` times as many for `burst` ms after it went in, `idle` while it drips;
            -- size = the biggest bubble (m); steam = a looped particle effect of the base game over a frying vat
            -- (false = none)
            fry = { bubbles = 40, burst = 1500, burstFactor = 2.5, idle = 6, size = 0.006, area = vec2(0.11, 0.09), z = 0.005,
                steam = { asset = 'core', name = 'ent_amb_steam', scale = 0.35, alpha = 0.5 } },
        },
        items = {
            frozen_fries = { to = 'portion_fries', time = 35, burn = 60,
                visual = { radius = 0.08, height = 0.06, raw = { 214, 206, 170 }, done = { 214, 168, 62 }, burnt = { 66, 44, 26 },
                    model = { raw = 'p_rs_fries_raw', done = 'p_rs_fries_done', burnt = 'p_rs_fries_burnt' } } },
            raw_chicken_fillet = { to = 'fried_chicken_fillet', time = 50, burn = 80,
                visual = { radius = 0.055, height = 0.024, raw = { 222, 190, 172 }, done = { 190, 128, 52 }, burnt = { 60, 40, 24 },
                    model = { raw = 'p_rs_chicken_raw', done = 'p_rs_chicken_done', burnt = 'p_rs_chicken_burnt' } } },
            -- sides: they come out loose and are packed on the assembly board (a nugget box, a snack cup)
            frozen_nuggets = { to = 'nuggets', time = 40, burn = 65,
                visual = { radius = 0.07, height = 0.04, raw = { 222, 200, 160 }, done = { 204, 146, 60 }, burnt = { 60, 40, 24 },
                    model = { raw = 'p_rs_nuggets_raw', done = 'p_rs_nuggets_done', burnt = 'p_rs_nuggets_burnt' } } },
            frozen_onion_rings = { to = 'onion_rings', time = 30, burn = 52,
                visual = { radius = 0.07, height = 0.04, raw = { 222, 210, 176 }, done = { 210, 156, 64 }, burnt = { 62, 42, 26 },
                    model = { raw = 'p_rs_onion_rings_raw', done = 'p_rs_onion_rings_done', burnt = 'p_rs_onion_rings_burnt' } } },
            frozen_mozza_sticks = { to = 'mozza_sticks', time = 28, burn = 46,
                visual = { radius = 0.07, height = 0.035, raw = { 220, 196, 150 }, done = { 200, 136, 56 }, burnt = { 58, 40, 24 },
                    model = { raw = 'p_rs_mozza_sticks_raw', done = 'p_rs_mozza_sticks_done', burnt = 'p_rs_mozza_sticks_burnt' } } },
            raw_wings = { to = 'wings', time = 55, burn = 85,
                visual = { radius = 0.075, height = 0.045, raw = { 222, 176, 160 }, done = { 176, 96, 44 }, burnt = { 50, 34, 22 },
                    model = { raw = 'p_rs_wings_raw', done = 'p_rs_wings_done', burnt = 'p_rs_wings_burnt' } } },
        },
    },

    -- drinks: one nozzle above every slot. The station lists them: drinks = { 'cola', 'sprunk', 'orange' }
    -- (slot 1 pours the first, slot 2 the second...). `nozzles` here would be the default for stations without a list.
    -- The slots fit p_rs_soda_fountain: its origin is the cup spot on the drip tray under the middle head, the three
    -- heads are 20 cm apart, their nozzle tips 17 cm over the tray. Another machine (a stock prop, an MLO's own): give
    -- the station its own `slots` and `nozzle` in config/restaurants.lua (see the test diner's drinks_1).
    drinks = {
        behaviour = 'pour',
        icon = 'fa-solid fa-glass-water',
        slots = { vec3(-0.2, 0.0, 0.0), vec3(0.0, 0.0, 0.0), vec3(0.2, 0.0, 0.0) },
        cam = { pos = vec3(0.0, -0.6, 0.38), look = vec3(0.0, 0.05, 0.08), fov = 50.0 },
        anim = { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle', flag = 1 },
        props = { { model = 'p_rs_soda_fountain', offset = vec3(0.0, 0.0, 0.0) } },
        fillTime = 4.0,             -- seconds of pouring until the container is full to the brim
        perfect = { 0.82, 0.96 },   -- part of the container that counts as a perfect pour
        -- The drawn stream while pouring (only looks, see Config.KitchenMotion). nozzle = where it leaves the machine,
        -- from the cup spot; width = metres at the nozzle; speed = m/s it leaves with; wobble = metres it sways;
        -- count / spread = several thin streams side by side; splash = droplets where it lands (0-1, false = none);
        -- foam = a foam head while pouring (height in metres, colour false = the drink's, lightened);
        -- drip = ms the nozzle still drips after the flow stops; mound = a thick heap where it lands (shakes)
        stream = { nozzle = vec3(0.0, 0.0, 0.17), width = 0.0042, speed = 0.55, wobble = 0.0012, splash = 0.6,
            foam = { height = 0.012, color = false, decay = 4000 }, drip = 600 },
        -- [inventory item] = what can be put under a nozzle (the first one is the default)
        -- visual.liquid: the inside of the container the drink rises in (base / height from its bottom,
        -- bottom / top = inner radius there); liquid = false: nothing is drawn inside (a lid, a cone)
        -- `ice` = false: this container never takes ice; a number = its own `volume`
        containers = {
            paper_cup = { visual = { radius = 0.036, height = 0.12, color = { 222, 220, 214 }, model = 'p_rs_cup',
                liquid = { base = 0.006, height = 0.112, bottom = 0.025, top = 0.034 } } },
        },
        -- Ice: a cup that is empty or not yet in the green zone glides from its tap to the ice spot, the cubes drop in
        -- from the chute, it glides back. The drink is handed out with metadata ice = true ("eCola (ice)").
        -- Only stations with an ice spot offer it: p_rs_soda_fountain has no chute, so `spot` is left out here and a
        -- station sets its own in config/restaurants.lua: ice = { spot = vec3(...), chute = vec3(...) } (see the test
        -- diner's drinks_1). spot = where the cup stands under the chute (station space, like `slots`), chute = where
        -- the cubes leave the machine, measured from the spot.
        ice = {
            -- spot = vec3(0.0, 0.0, 0.0), chute = vec3(0.0, 0.0, 0.18),
            volume = 0.2,       -- part of the cup the ice takes: the drink reaches the brim (and the green zone) that much sooner
            time = 2200,        -- ms the cup is away at the chute (over, ice, back); nothing else can be done to it meanwhile
            item = false,       -- inventory item one portion of ice uses up (false = ice is free)
            label = true,       -- the drink's inventory label gets " (ice)" (metadata.label, inventories that show it)
            -- how the cubes look (only looks): how many, edge length in metres, colour and alpha (0-255). Light colours
            -- stay a little grey: pure white glows in game.
            cubes = 8, size = 0.016, color = { 182, 204, 214 }, alpha = 150,
        },
    },

    cutting = {
        behaviour = 'cut',
        icon = 'fa-solid fa-utensils',
        slots = { vec3(0.0, 0.0, 0.0) },
        cam = { pos = vec3(0.0, -0.42, 0.5), look = vec3(0.0, 0.03, 0.0), fov = 50.0 },
        anim = { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle', flag = 1 },
        tool = 'knife',
        props = { { model = 'p_rs_cutting_board', offset = vec3(0.0, 0.0, 0.0) } },
        -- The knife over the board while cutting (only the cook sees it; the others see the one in the hand).
        -- grip = metres from the knife's origin back to where the blade crosses the piece, edge = how far its
        -- edge is under its origin, hover = metres the edge floats over the piece, chop = ms of one stroke.
        knife = { model = 'p_rs_knife', grip = 0.14, edge = 0.0345, hover = 0.025, chop = 260 },
        -- A stroke within `perfect` metres of the dashed line is clean (1.0); farther it falls to 0 at half a slice.
        perfect = 0.004,
        -- `cuts` knife strokes across the piece (it lies along the board, `length` metres long, else 2 x radius);
        -- one piece gives `yield` slices. slice = what comes off with every cut and piles up next to it
        -- (model false = a disc of radius / height / color).
        items = {
            tomato = { to = 'tomato_slice', cuts = 5, yield = 4,
                visual = { radius = 0.0375, height = 0.06, raw = { 196, 52, 44 }, model = 'p_rs_tomato' },
                slice = { model = 'p_rs_tomato_slice', radius = 0.05, height = 0.008, color = { 196, 52, 44 } } },
            onion = { to = 'onion_slice', cuts = 5, yield = 4,
                visual = { radius = 0.04, height = 0.07, raw = { 204, 190, 204 }, model = 'p_rs_onion' },
                slice = { model = 'p_rs_onion_slice', radius = 0.05, height = 0.006, color = { 204, 190, 204 } } },
            lettuce_head = { to = 'lettuce_leaf', cuts = 3, yield = 6,
                visual = { radius = 0.075, height = 0.11, raw = { 110, 168, 72 }, model = 'p_rs_lettuce' },
                slice = { model = 'p_rs_lettuce_leaf', radius = 0.064, height = 0.008, color = { 110, 168, 72 } } },
            pepperoni_stick = { to = 'pepperoni', cuts = 6, yield = 4,
                visual = { radius = 0.022, length = 0.18, height = 0.044, raw = { 150, 44, 36 }, model = false },
                slice = { model = false, radius = 0.022, height = 0.004, color = { 160, 52, 42 } } },
        },
    },

    -- assembly board: burgers and pizzas. `layers` = the ingredient tray, in this order (keys of Config.Layers).
    -- Want pizzas on their own bench? Copy this type under a new name with only the pizza layers.
    board = {
        behaviour = 'stack',
        icon = 'fa-solid fa-burger',
        slots = { vec3(-0.15, 0.0, 0.0), vec3(0.15, 0.0, 0.0) },
        cam = { pos = vec3(0.0, -0.48, 0.5), look = vec3(0.0, 0.03, 0.04), fov = 50.0 },
        anim = { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle', flag = 1 },
        props = { { model = 'p_rs_wrap_station', offset = vec3(0.0, 0.0, 0.0) } },
        layers = { 'bun_bottom', 'patty', 'chicken', 'chicken_breast', 'veggie_patty', 'cheese', 'bacon', 'lettuce', 'tomato', 'onion', 'pickles',
            'sauce', 'bun_top', 'pizza_dough', 'pizza_sauce', 'pizza_cheese', 'pizza_pepperoni',
            'muffin_bottom', 'sausage_patty', 'fried_egg', 'muffin_top', 'pancake', 'syrup',
            'sandwich_bread', 'ham', 'mozzarella', 'bread_top',
            'nuggets', 'onion_rings', 'mozza_sticks', 'wings', 'hash_brown' },
        max = 12, -- most layers one stack can have
    },

    -- espresso machine: a cup under a group head, hold to brew, let go in the zone. A short pour:
    -- the zone sits in the middle of the cup. Then milk can go in (`extras`) for a latte.
    coffee = {
        behaviour = 'pour',
        icon = 'fa-solid fa-mug-hot',
        -- the prop's origin is the cup spot on the drip tray under the left group; the right group is 22 cm over,
        -- each with a double spout (22 mm apart) 11.2 cm above the tray
        slots = { vec3(0.0, 0.0, 0.0), vec3(0.22, 0.0, 0.0) },
        cam = { pos = vec3(0.11, -0.52, 0.3), look = vec3(0.11, 0.05, 0.05), fov = 50.0 },
        anim = { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle', flag = 1 },
        props = { { model = 'p_rs_coffee_machine', offset = vec3(0.0, 0.0, 0.0) } },
        fillTime = 9.0,
        perfect = { 0.5, 0.62 },
        nozzles = { 'espresso', 'espresso' },
        -- two thin coffee streams from the double spout, a golden crema on top
        stream = { nozzle = vec3(0.0, 0.0, 0.112), width = 0.0016, speed = 0.12, wobble = 0.0005, count = 2, spread = 0.022,
            splash = 0.15, foam = { height = 0.004, color = { 176, 118, 64 }, decay = 20000 }, drip = 900 },
        containers = {
            coffee_cup = { visual = { radius = 0.04, height = 0.11, color = { 92, 70, 54 }, model = 'p_rs_coffee_cup',
                liquid = { base = 0.006, height = 0.1, bottom = 0.028, top = 0.037 } } },
        },
        -- added to a brewed cup; what it turns the drink into is the drink's `with` (Config.Drinks)
        extras = {
            milk = { label = 'Milk', item = 'milk', color = { 226, 222, 210 } },
        },
    },

    -- shake / soft-serve machine: a shake cup or a cone under a lever, the nozzle picks the flavour
    shake = {
        behaviour = 'pour',
        icon = 'fa-solid fa-ice-cream',
        -- the prop's origin is the cup spot on the drip tray under the left nozzle; the right one is 20 cm over,
        -- both nozzle tips 17 cm above the tray
        slots = { vec3(0.0, 0.0, 0.0), vec3(0.2, 0.0, 0.0) },
        cam = { pos = vec3(0.1, -0.58, 0.36), look = vec3(0.1, 0.05, 0.08), fov = 50.0 },
        anim = { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle', flag = 1 },
        props = { { model = 'p_rs_shake_machine', offset = vec3(0.0, 0.0, 0.0) } },
        fillTime = 5.0,
        perfect = { 0.8, 0.94 },
        nozzles = { 'vanilla', 'strawberry' },
        -- a thick, slow rope of shake that heaps up where it lands (no splash)
        stream = { nozzle = vec3(0.0, 0.0, 0.17), width = 0.0085, speed = 0.08, wobble = 0.0004, splash = false, mound = true, drip = 0 },
        containers = {
            shake_cup = { visual = { radius = 0.042, height = 0.14, color = { 214, 206, 208 }, model = 'p_rs_shake_cup',
                liquid = { base = 0.006, height = 0.125, bottom = 0.03, top = 0.04 } } },
            -- a cone fills faster (own fillTime / perfect are optional)
            wafer_cone = { fillTime = 3.0, visual = { radius = 0.03, height = 0.15, color = { 204, 160, 96 }, model = 'p_rs_icecream_cone', liquid = false } },
            -- soft serve into a sundae cup (a soft_serve_cup, either flavour) for the topping bar
            sundae_cup = { fillTime = 2.5, perfect = { 0.75, 0.94 }, visual = { radius = 0.045, height = 0.075, color = { 214, 212, 204 }, model = 'p_rs_sundae_cup',
                liquid = { base = 0.006, height = 0.07, bottom = 0.032, top = 0.043 } } },
        },
    },

    -- pizza oven: a raw pizza from the board bakes on one timer and has to be turned once, inside
    -- the window `from`..`to` (parts of the pizza's `time`). Turned outside it: quality x `late`,
    -- never turned: x `missed`. It comes out into a `container` (a pizza box from the pocket).
    pizza_oven = {
        behaviour = 'heat',
        turn = { from = 0.35, to = 0.7, late = 0.85, missed = 0.7 },
        icon = 'fa-solid fa-pizza-slice',
        -- the prop's origin is the pizza spot on the stone deck, inside the mouth
        slots = { vec3(0.0, 0.0, 0.0) },
        cam = { pos = vec3(0.0, -0.78, 0.2), look = vec3(0.0, 0.0, 0.02), fov = 50.0 },
        anim = { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle', flag = 1 },
        tool = 'peel',
        props = { { model = 'p_rs_pizza_oven', offset = vec3(0.0, 0.0, 0.0) } },
        items = {
            raw_pizza_margherita = { to = 'pizza_margherita', time = 45, burn = 75, container = 'pizza_box',
                visual = { radius = 0.15, height = 0.02, raw = { 226, 208, 150 }, done = { 214, 160, 70 }, burnt = { 44, 32, 24 },
                    model = { raw = 'p_rs_pizza_raw', done = 'p_rs_pizza_done', burnt = 'p_rs_pizza_burnt' } } },
            raw_pizza_pepperoni = { to = 'pizza_pepperoni', time = 50, burn = 80, container = 'pizza_box',
                visual = { radius = 0.15, height = 0.02, raw = { 204, 120, 90 }, done = { 190, 110, 56 }, burnt = { 44, 32, 24 },
                    model = { raw = 'p_rs_pizza_raw', done = 'p_rs_pizza_done', burnt = 'p_rs_pizza_burnt' } } },
        },
    },

    -- wok: the ingredients of a dish go in one after another, in the order of the recipe. The clock
    -- starts again with every ingredient (cold food cools the wok): `time` / `burn` count from the
    -- last one. While anything is in it, it has to be tossed.
    wok = {
        behaviour = 'heat',
        -- every = seconds between two tosses, min = a toss sooner than this after the last one does
        -- nothing, catch = seconds it may sit late in total before it is burnt, penalty = quality
        -- lost for every late second
        stir = { every = 4.0, min = 0.8, catch = 8.0, penalty = 5.0 },
        icon = 'fa-solid fa-bowl-food',
        slots = { vec3(0.0, 0.0, 0.0) },
        cam = { pos = vec3(0.0, -0.5, 0.52), look = vec3(0.0, 0.02, 0.0), fov = 50.0 },
        anim = { dict = 'amb@prop_human_bbq@male@idle_a', clip = 'idle_b', flag = 1 },
        tool = 'spatula',
        props = { { model = 'p_rs_wok_burner', offset = vec3(0.0, 0.0, 0.0) } },
        -- the wok sits in the ring: its lowest point is a little under the station's origin
        slotProp = { model = 'p_rs_wok', offset = vec3(0.0, 0.0, -0.04) },
        itemOffset = vec3(0.0, 0.0, -0.035),
        time = 22, burn = 42,   -- for anything that is no dish (yet)
        max = 5,                -- most ingredients in the wok
        visual = { radius = 0.12, height = 0.05, raw = { 214, 196, 150 }, done = { 150, 96, 48 }, burnt = { 40, 30, 24 },
            model = { raw = 'p_rs_wok_food_raw', done = 'p_rs_wok_food_done', burnt = 'p_rs_wok_food_burnt' } },
        -- the ingredient tray, in this order. keep = needed but not used up (a bottle)
        order = { 'chicken_strips', 'onion_slice', 'wok_vegetables', 'noodles', 'soy_sauce', 'spaghetti', 'pasta_sauce' },
        ingredients = {
            chicken_strips = { color = { 222, 190, 172 } },
            onion_slice = { color = { 204, 190, 204 } },
            wok_vegetables = { color = { 120, 168, 72 } },
            noodles = { color = { 226, 208, 150 } },
            soy_sauce = { color = { 60, 34, 22 }, keep = true, tool = 'sauce_bottle' },
            spaghetti = { color = { 232, 214, 150 } },
            pasta_sauce = { color = { 176, 48, 36 } },
        },
        -- right ingredients in the wrong order still make the dish, at Config.WrongOrder
        dishes = {
            noodles_chicken = { to = 'noodle_box_chicken', container = 'noodle_box', time = 24, burn = 44,
                ingredients = { 'chicken_strips', 'wok_vegetables', 'noodles', 'soy_sauce' } },
            noodles_veg = { to = 'noodle_box_veg', container = 'noodle_box', time = 20, burn = 40,
                ingredients = { 'onion_slice', 'wok_vegetables', 'noodles', 'soy_sauce' } },
            pasta_pomodoro = { to = 'pasta_pomodoro', container = 'pasta_plate', time = 22, burn = 42,
                ingredients = { 'onion_slice', 'spaghetti', 'pasta_sauce' } },
            pasta_chicken = { to = 'pasta_chicken', container = 'pasta_plate', time = 24, burn = 44,
                ingredients = { 'chicken_strips', 'spaghetti', 'pasta_sauce' } },
        },
    },

    -- breakfast griddle (modules/kitchen/stations/griddle): heat + flip like the grill, on a thick plate with room for
    -- six. An egg is cracked by pressing on a free spot and dragging down; pancake batter is poured by holding the
    -- button on a free spot and circling the cursor (the rounder, the better). Flip a pancake once bubbles show.
    -- The prop's origin is on the plate.
    griddle = {
        behaviour = 'griddle',
        flip = true,
        icon = 'fa-solid fa-egg',
        -- p_rs_griddle: the plate is 0.86 x 0.47 m (x +-0.43, y +-0.235), its top is the origin; the feet stand 0.17 m below
        slots = { vec3(-0.28, 0.1, 0.0), vec3(0.0, 0.1, 0.0), vec3(0.28, 0.1, 0.0),
            vec3(-0.28, -0.1, 0.0), vec3(0.0, -0.1, 0.0), vec3(0.28, -0.1, 0.0) },
        cam = { pos = vec3(0.0, -0.68, 0.62), look = vec3(0.0, 0.02, 0.0), fov = 55.0 },
        anim = { dict = 'amb@prop_human_bbq@male@idle_a', clip = 'idle_b', flag = 1 },
        tool = 'spatula',
        props = { { model = 'p_rs_griddle', offset = vec3(0.0, 0.0, 0.0) } },
        items = {
            -- gesture = how it goes on the plate: 'crack' (an egg) or 'batter' (poured in a circle); none = a click
            egg = { to = 'fried_egg', side = 14, burn = 30, gesture = 'crack',
                visual = { radius = 0.055, height = 0.01, raw = { 206, 204, 194 }, done = { 226, 214, 170 }, burnt = { 70, 56, 40 },
                    model = { raw = 'p_rs_egg_fried_raw', done = 'p_rs_egg_fried_done', burnt = 'p_rs_egg_fried_burnt' } } },
            -- bubbles = part of a side's time after which bubbles show on batter that still lies on its first side
            pancake_batter = { to = 'pancakes', side = 18, burn = 34, gesture = 'batter', bubbles = 0.6,
                visual = { radius = 0.065, height = 0.012, raw = { 226, 206, 150 }, done = { 196, 140, 72 }, burnt = { 54, 36, 24 },
                    model = { raw = 'p_rs_pancake_raw', done = 'p_rs_pancake_done', burnt = 'p_rs_pancake_burnt' } } },
            frozen_hash_brown = { to = 'hash_brown', side = 20, burn = 38,
                visual = { radius = 0.04, length = 0.1, height = 0.015, raw = { 216, 200, 160 }, done = { 196, 140, 60 }, burnt = { 56, 38, 24 },
                    model = { raw = 'p_rs_hash_brown_raw', done = 'p_rs_hash_brown_done', burnt = 'p_rs_hash_brown_burnt' } } },
            raw_sausage_patty = { to = 'sausage_patty', side = 18, burn = 34,
                visual = { radius = 0.048, height = 0.012, raw = { 204, 132, 120 }, done = { 128, 78, 48 }, burnt = { 36, 28, 24 },
                    model = { raw = 'p_rs_sausage_patty_raw', done = 'p_rs_sausage_patty_done', burnt = 'p_rs_sausage_patty_burnt' } } },
        },
        -- the egg: pressed on a free spot it hangs over it (`height` metres up); drag the mouse down `drag` (part of the
        -- screen height) to crack it. The shell (two halves) opens and the egg pours out for `time` ms, with a sizzle.
        -- `visual` = the egg drawn while p_rs_egg is not streamed
        crack = { egg = 'p_rs_egg', shell = 'p_rs_egg_shell', drag = 0.06, time = 700, height = 0.12,
            visual = { radius = 0.022, height = 0.055, color = { 214, 190, 160 } } },
        -- the batter: held on a free spot it pours at the cursor; the pancake grows `grow` metres of radius a second up to
        -- `max`. The size counts inside `size` (radius, metres), the roundness by how evenly the cursor went round it
        -- (a full circle or more): quality x (`floor` + (1 - `floor`) x roundness), x `small` when the size is off
        batter = { grow = 0.025, min = 0.03, max = 0.085, size = { 0.055, 0.072 }, floor = 0.7, small = 0.85,
            color = { 226, 206, 150 },
            -- the squeeze bottle drawn over the cursor while pouring (nozzle = its tip, metres above its bottom-centre
            -- origin; tilt = degrees it is turned over, 180 = straight down). model = false: no bottle.
            bottle = { model = 'p_rs_batter_bottle', nozzle = 0.216, tilt = 160.0 } },
    },

    -- hot dog roller grill (modules/kitchen/stations/hotdog): sausages lie on the turning rollers and roast on one timer
    -- (no flipping). The last slot (`dress`) is the dressing spot in front of the machine: a bun from the warmer drawer,
    -- a roasted sausage in it (taken off a roller straight into the waiting bun, or from the pocket), then sauce lines are
    -- drawn with the mouse from a squeeze bottle (hold the button and move along the sausage). Served in a paper tray.
    -- The prop's origin is on the top of the rollers.
    hotdog = {
        behaviour = 'hotdog',
        icon = 'fa-solid fa-hotdog',
        -- p_rs_hotdog_roller: 8 rollers along x (r 12.5 mm, axes at y = -0.14 + 0.04 i, z = -0.0125); a sausage lies in a
        -- groove between two of them (y = -0.12 ... 0.12), two to a groove. Every other groove is used: 8 spots. A slot is
        -- the sausage's bottom (its centre sits 2.5 mm over the origin). The machine's feet stand 0.17 m below the
        -- origin, its open front is at y = -0.2: the dressing spot lies on the counter in front of it.
        slots = { vec3(-0.095, 0.12, -0.0105), vec3(0.095, 0.12, -0.0105), vec3(-0.095, 0.04, -0.0105), vec3(0.095, 0.04, -0.0105),
            vec3(-0.095, -0.04, -0.0105), vec3(0.095, -0.04, -0.0105), vec3(-0.095, -0.12, -0.0105), vec3(0.095, -0.12, -0.0105),
            vec3(0.0, -0.32, -0.17) },
        dress = 9,
        cam = { pos = vec3(0.0, -0.8, 0.38), look = vec3(0.0, -0.1, -0.07), fov = 50.0 },
        anim = { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle', flag = 1 },
        tool = 'tongs',
        props = { { model = 'p_rs_hotdog_roller', offset = vec3(0.0, 0.0, 0.0) } },
        roll = 70.0, -- degrees a second the sausages turn on the rollers (only looks)
        items = {
            raw_sausage = { to = 'roasted_sausage', time = 45, burn = 90,
                visual = { radius = 0.013, length = 0.17, height = 0.026, raw = { 214, 136, 124 }, done = { 172, 84, 50 }, burnt = { 50, 30, 24 },
                    model = { raw = 'p_rs_sausage_raw', done = 'p_rs_sausage_done', burnt = 'p_rs_sausage_burnt' } } },
        },
        -- the bun, and the warmer drawer it comes out of (station space)
        bun = { item = 'hotdog_bun', visual = { radius = 0.028, length = 0.19, height = 0.035, color = { 214, 164, 100 }, model = 'p_rs_hotdog_bun' },
            drawer = vec3(0.0, -0.2, -0.1) },
        -- a roasted sausage from the pocket (its quality goes along)
        sausage = { item = 'roasted_sausage' },
        -- the squeeze bottles: needed in the pocket, never used up
        sauces = {
            mustard = { item = 'mustard', color = { 212, 168, 36 }, model = 'p_rs_squeeze_mustard' },
            ketchup = { item = 'ketchup', color = { 172, 38, 30 }, model = 'p_rs_squeeze_ketchup' },
        },
        -- a line is `width` metres wide, at most `points` points and `lines` lines on one hot dog. The sausage counts as
        -- dressed when the lines cover `cover` of its length (points within `reach` metres of its middle line): quality
        -- x 1.0 then, x `none` without any sauce, in between on a straight line. `visual` = the bottle drawn while its
        -- prop is not streamed
        sauce = { width = 0.006, points = 40, lines = 4, cover = 0.8, reach = 0.014, none = 0.75,
            -- the bottle: its nozzle tip is `nozzle` metres above its origin (bottom centre), held `tilt` degrees over
            visual = { radius = 0.022, height = 0.15 }, nozzle = 0.235, tilt = 160.0 },
        serve = { item = 'hotdog', pack = 'p_rs_hotdog' },
        extraItems = { 'hotdog_bun', 'mustard', 'ketchup', 'hotdog' },
    },

    -- panini press (modules/kitchen/stations/press): a raw panini built on the assembly board goes on the bottom plate,
    -- the lid comes down and it toasts only while the lid is down. Lift the lid in the green zone, then take it: it is
    -- handed out wrapped in its paper. The prop's origin is on the bottom plate; the lid is a prop of its own
    -- (p_rs_panini_lid, origin on the hinge axis) turned about the hinge.
    press = {
        behaviour = 'press',
        icon = 'fa-solid fa-bread-slice',
        -- p_rs_panini_press: the bottom ribs' top is the origin, the plate 0.39 x 0.325 (y -0.16 ... 0.165); feet 0.098 below
        slots = { vec3(-0.095, 0.0, 0.0), vec3(0.095, 0.0, 0.0) },
        cam = { pos = vec3(0.0, -0.52, 0.5), look = vec3(0.0, 0.04, 0.02), fov = 50.0 },
        anim = { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle', flag = 1 },
        props = { { model = 'p_rs_panini_press', offset = vec3(0.0, 0.0, 0.0) } },
        -- hinge = the lid's axis (station space), open = degrees it stands open, time = ms it takes to open / close.
        -- Without the lid prop a flat lid of `size` (width, depth, thickness) and `color` is drawn.
        lid = { model = 'p_rs_panini_lid', hinge = vec3(0.0, 0.195, 0.048), open = 70.0, time = 420,
            size = vec3(0.42, 0.36, 0.035), color = { 64, 64, 68 } },
        items = {
            raw_panini_ham = { to = 'panini_ham', time = 30, burn = 55, pack = 'p_rs_panini_paper',
                visual = { radius = 0.065, length = 0.16, height = 0.022, raw = { 222, 200, 156 }, done = { 192, 132, 64 }, burnt = { 50, 36, 26 },
                    model = { raw = 'p_rs_panini_raw', done = 'p_rs_panini_done', burnt = 'p_rs_panini_burnt' } } },
            raw_panini_caprese = { to = 'panini_caprese', time = 28, burn = 52, pack = 'p_rs_panini_paper',
                visual = { radius = 0.065, length = 0.16, height = 0.022, raw = { 222, 200, 156 }, done = { 192, 132, 64 }, burnt = { 50, 36, 26 },
                    model = { raw = 'p_rs_panini_raw', done = 'p_rs_panini_done', burnt = 'p_rs_panini_burnt' } } },
        },
    },

    -- ===== expansion 2: the stations of group 2 (modules/kitchen/stations/<type>) ==========================
    -- Prop geometry (inserts, spit, nozzles, trays) is estimated from the PROPS sizes: tune `slots` and the spots
    -- below in game with /rsspot once the station props are streamed. Without the props everything is drawn.

    -- taco line (modules/kitchen/stations/taco): a small plancha on the left warms tortillas (heat + flip, slots 1-2).
    -- A warm tortilla goes onto the prep board (slot `board`): fillings from the bain-marie go on one after another,
    -- then a taco is folded with a click or a burrito rolled with the mouse (press on it and drag forward in a curve:
    -- the smoother, the better). Nachos on the tray (slot `tray`): chips, hold to pour the cheese sauce, jalapenos.
    -- The prop's origin is the top centre of the prep board (p_rs_taco_station, measured: plancha centre (-0.43, 0.06),
    -- plate 0.30 x 0.36; inserts' food surface z 0.048; the nacho tray at (-0.48, 0.325), the cheese pot at (-0.33, 0.33)).
    taco = {
        behaviour = 'taco',
        flip = true,
        icon = 'fa-solid fa-pepper-hot',
        slots = { vec3(-0.43, 0.155, 0.0), vec3(-0.43, -0.035, 0.0), vec3(0.0, 0.0, 0.0), vec3(-0.48, 0.325, 0.01) },
        board = 3, tray = 4,
        cam = { pos = vec3(-0.08, -0.72, 0.72), look = vec3(-0.08, 0.13, 0.0), fov = 55.0 },
        anim = { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle', flag = 1 },
        tool = 'tongs',
        props = { { model = 'p_rs_taco_station', offset = vec3(0.0, 0.0, 0.0) } },
        items = {
            tortilla = { to = 'warm_tortilla', side = 7, burn = 18,
                visual = { radius = 0.1, height = 0.004, raw = { 222, 208, 164 }, done = { 214, 176, 112 }, burnt = { 70, 52, 34 },
                    model = { raw = 'p_rs_tortilla_raw', done = 'p_rs_tortilla_done', burnt = 'p_rs_tortilla_burnt' } } },
        },
        -- a warm tortilla from the pocket (its quality goes along); one off the plancha is clicked straight onto the board
        tortilla = { item = 'warm_tortilla', visual = { radius = 0.1, height = 0.004, color = { 214, 176, 112 }, model = 'p_rs_tortilla_done' } },
        -- the bain-marie: what can go into a tortilla. item = what one spoon uses up (keep = needed, not used up),
        -- bin = the middle of its insert (station space: clicking the insert adds it too), color = its drawn heap
        fillings = {
            taco_meat = { item = 'taco_meat', color = { 122, 66, 40 }, bin = vec3(-0.165, 0.215, 0.048) },
            rice = { item = 'rice', color = { 222, 214, 190 }, bin = vec3(0.015, 0.215, 0.048) },
            beans = { item = 'beans', color = { 92, 50, 38 }, bin = vec3(0.195, 0.215, 0.048) },
            cheese = { item = 'grated_cheese', color = { 226, 190, 80 }, bin = vec3(0.375, 0.215, 0.048) },
            salsa = { item = 'salsa', color = { 186, 52, 36 }, bin = vec3(-0.165, 0.335, 0.048) },
            sour_cream = { item = 'sour_cream', color = { 224, 220, 204 }, bin = vec3(0.015, 0.335, 0.048) },
            lettuce = { item = 'lettuce_leaf', color = { 110, 168, 72 }, bin = vec3(0.195, 0.335, 0.048) },
        },
        -- the order of the fillings on the tray
        order = { 'taco_meat', 'rice', 'beans', 'cheese', 'salsa', 'sour_cream', 'lettuce' },
        max = 6, -- most fillings in one tortilla
        -- What a filled tortilla becomes: how = 'fold' (a click) or 'roll' (the gesture). The fillings in this order give
        -- full quality; the right ones in another order Config.WrongOrder. pack = the prop it leaves in (only looks).
        wraps = {
            taco = { item = 'taco', how = 'fold', fillings = { 'taco_meat', 'cheese', 'salsa', 'lettuce' }, pack = 'p_rs_taco' },
            burrito = { item = 'burrito', how = 'roll', fillings = { 'rice', 'beans', 'taco_meat', 'cheese', 'sour_cream' }, pack = 'p_rs_burrito' },
        },
        -- the burrito roll: press on the tortilla and drag forward `drag` (part of the screen height) in one smooth curve.
        -- The client measures how smooth it was (0-1: steady speed, no going back, a gentle curve); quality x `floor` for
        -- a rough roll up to x 1.0 for a perfect one. Let go before the end: nothing happens.
        roll = { drag = 0.16, floor = 0.7, time = 2500 },
        -- nachos: the chips go on the tray, the cheese sauce is poured over them (hold, let go in the green zone: `time` =
        -- seconds to a full tray), the topping is sprinkled on with a click (on the tray, the chip or its insert: `bin`).
        -- spout = where the cheese runs off the ladle (from the tray spot). No topping: quality x `plain`. The chips are a
        -- drawn heap (p_rs_tortilla_chips is the bag); with everything on, p_rs_nachos shows (`done`).
        chips = { item = 'tortilla_chips', visual = { radius = 0.07, height = 0.024, color = { 222, 176, 80 }, model = false }, done = 'p_rs_nachos' },
        cheese = { item = 'cheese_sauce', time = 3.0, perfect = { 0.68, 0.92 }, color = { 230, 172, 46 }, spout = vec3(0.05, 0.0, 0.15) },
        topping = { item = 'jalapenos', color = { 104, 150, 58 }, plain = 0.85, bin = vec3(0.375, 0.335, 0.048) },
        nachos = { item = 'nachos', pack = 'p_rs_nachos' },
        extraItems = { 'warm_tortilla', 'taco_meat', 'rice', 'beans', 'grated_cheese', 'salsa', 'sour_cream', 'lettuce_leaf', 'tortilla_chips',
            'cheese_sauce', 'jalapenos', 'taco', 'burrito', 'nachos' },
    },

    -- kebab grill (modules/kitchen/stations/kebab): the meat cone turns on the vertical spit in front of the burner wall
    -- and its outside browns on the server's clock, band by band (`cone.bands` from the bottom up). Slicing: hold the
    -- button on the cone and move the long knife down along it; every band the stroke passes comes off as shavings into
    -- the drip tray, and that band starts browning again from raw. A band still raw is not cut (the knife only shaves
    -- the browned outside); one sliced in its green part gives the best meat, a charred one poor meat. Then a wrap on the board: pita, meat (from the tray), lettuce, tomato, garlic sauce.
    -- The prop's origin is the floor of the drip tray (p_rs_kebab_grill, measured: tray x -0.2..0.2, y -0.145..0.245;
    -- the spit axis at x 0, y 0.13; the cone p_rs_kebab_meat stands at (0, 0.13, 0.035), 23 cm across, 45.3 cm high).
    kebab = {
        behaviour = 'kebab',
        icon = 'fa-solid fa-fire',
        -- 1 = the spit (the cone's bottom centre), 2 = the drip tray, 3 = the wrap board beside the machine (on the counter,
        -- 10 cm under the tray)
        slots = { vec3(0.0, 0.13, 0.035), vec3(0.0, -0.06, 0.0), vec3(0.44, -0.06, -0.1) },
        spit = 1, tray = 2, board = 3,
        cam = { pos = vec3(0.16, -0.82, 0.48), look = vec3(0.16, 0.05, 0.17), fov = 55.0 },
        anim = { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle', flag = 1 },
        props = { { model = 'p_rs_kebab_grill', offset = vec3(0.0, 0.0, 0.0) } },
        fire = false, -- the outside of a cone chars, it does not catch fire
        items = {
            -- one cone portion for the spit: time = seconds a band needs to brown, burn = until it is charred
            kebab_meat = { to = 'kebab_shavings', time = 35, burn = 95,
                visual = { radius = 0.1, height = 0.45, raw = { 206, 140, 122 }, done = { 150, 86, 46 }, burnt = { 48, 32, 24 },
                    model = { raw = 'p_rs_kebab_meat_raw', done = 'p_rs_kebab_meat_done', burnt = 'p_rs_kebab_meat_burnt' } } },
        },
        -- the cone: height (m), radius at the bottom / top (the drawn one), bands = rings that brown on their own clock,
        -- slices = how many slices a full cone gives (it shrinks as it is cut), spin = degrees a second it turns (only looks),
        -- portion = slices that make one serving of kebab_shavings, tray = most slices the drip tray holds
        cone = { height = 0.453, bottom = 0.08, top = 0.115, bands = 5, slices = 60, spin = 36.0, portion = 4, tray = 24 },
        -- the long knife (p_rs_kebab_knife: origin mid grip, the blade along +Y, edge down, tip 0.43 m out): held tip up,
        -- leaning `pitch` degrees, the edge against the cone. `blade` = metres from the origin to the middle of the edge.
        -- A stroke has to run down at least `stroke` of the cone's height. color = the drawn blade without the prop.
        knife = { model = 'p_rs_kebab_knife', blade = 0.27, pitch = 75.0, stroke = 0.3, color = { 178, 180, 184 } },
        -- the shavings in the drip tray (a heap that grows) and the serving taken out of it
        shavings = { item = 'kebab_shavings', visual = { radius = 0.06, height = 0.03, color = { 150, 88, 50 }, model = 'p_rs_kebab_shavings' } },
        -- the wrap: on a pita, these fillings in this order (the right ones in another order: Config.WrongOrder)
        pita = { item = 'pita', visual = { radius = 0.09, height = 0.008, color = { 222, 196, 146 }, model = 'p_rs_pita' } },
        fillings = {
            meat = { item = 'kebab_shavings', color = { 150, 88, 50 } }, -- straight out of the tray, else one from the pocket
            lettuce = { item = 'lettuce_leaf', color = { 110, 168, 72 } },
            tomato = { item = 'tomato_slice', color = { 196, 52, 44 } },
            garlic = { item = 'garlic_sauce', color = { 226, 222, 204 }, keep = true },
        },
        order = { 'meat', 'lettuce', 'tomato', 'garlic' },
        max = 6,
        wraps = {
            kebab_wrap = { item = 'kebab_wrap', fillings = { 'meat', 'lettuce', 'tomato', 'garlic' }, pack = 'p_rs_kebab_wrap' },
        },
        extraItems = { 'kebab_shavings', 'pita', 'lettuce_leaf', 'tomato_slice', 'garlic_sauce', 'kebab_wrap' },
    },

    -- donut fryer (modules/kitchen/stations/donut): dough rings fry in the oil on four spots (heat + flip, bubbling).
    -- A done ring clicked is lifted out onto the wire screen (slot `screen`); there it is dipped: hold the button on the
    -- glaze or chocolate tray, the donut goes in and sinks, let go in the green band. A click on the shaker sprinkles it.
    -- Served packed in its box. The prop's origin is on the oil surface (p_rs_donut_fryer, measured: oil 0.38 x 0.38 inside
    -- the lift-screen frame, the glaze tray at x -0.275, the chocolate tray at x 0.275, each 0.124 x 0.37).
    donut = {
        behaviour = 'donut',
        flip = true,
        icon = 'fa-solid fa-circle-dot',
        -- 1-4 in the oil, 5 = the donut lifted out on the front of the screen (held over the oil)
        slots = { vec3(-0.075, 0.1, 0.0), vec3(0.075, 0.1, 0.0), vec3(-0.075, -0.035, 0.0), vec3(0.075, -0.035, 0.0), vec3(0.0, -0.14, 0.05) },
        screen = 5,
        cam = { pos = vec3(0.0, -0.66, 0.6), look = vec3(0.0, 0.0, 0.0), fov = 55.0 },
        anim = { dict = 'amb@prop_human_bbq@male@idle_a', clip = 'idle_b', flag = 1 },
        tool = 'tongs',
        props = { { model = 'p_rs_donut_fryer', offset = vec3(0.0, 0.0, 0.0) } },
        items = {
            donut_dough = { to = 'donut_plain', side = 10, burn = 22,
                visual = { radius = 0.045, height = 0.028, raw = { 228, 210, 172 }, done = { 196, 134, 62 }, burnt = { 60, 40, 26 },
                    model = { raw = 'p_rs_donut_raw', done = 'p_rs_donut_done', burnt = 'p_rs_donut_burnt' } } },
        },
        -- the oil the rings float in (only looks): the vat's middle and size (station space), the oil's colour and alpha
        -- drawn over the prop's (false = none), bubbles a second round a frying ring and the biggest bubble (m)
        vat = { center = vec3(0.0, 0.0, 0.0), size = vec2(0.38, 0.38), color = { 196, 136, 40 }, alpha = 120, bubbles = 30, bubble = 0.005 },
        -- a plain donut from the pocket can go on the screen too (fried earlier)
        plain = { item = 'donut_plain', visual = { radius = 0.045, height = 0.028, color = { 196, 134, 62 }, model = 'p_rs_donut_done' } },
        -- the dip trays beside the vat: at = the middle of the tray (station space), time = seconds until the donut is in
        -- as deep as it goes, perfect = the part of that time that counts as a perfect dip (shorter: thin and patchy,
        -- longer: a thick drowned coat). item = one dip uses one portion.
        dips = {
            glaze = { item = 'glaze', color = { 226, 210, 182 }, at = vec3(-0.275, 0.0, 0.016), size = vec2(0.124, 0.37) },
            chocolate = { item = 'chocolate_dip', color = { 88, 52, 34 }, at = vec3(0.275, 0.0, 0.016), size = vec2(0.124, 0.37) },
        },
        dip = { time = 2.4, perfect = { 0.55, 0.82 }, depth = 0.022 },
        -- the sprinkle shaker (needed, never used up): every click spreads one shake; `need` shakes cover a donut,
        -- more than `max` is too much
        -- (the fryer has no shaker: it is drawn at `at`)
        sprinkles = { item = 'sprinkles', at = vec3(0.17, -0.24, 0.0), need = 3, max = 6,
            colors = { { 214, 64, 72 }, { 226, 190, 60 }, { 90, 150, 214 }, { 120, 186, 90 }, { 222, 214, 204 } } },
        -- what a finished donut is: by its coat, and with sprinkles
        served = { glaze = 'donut_glazed', chocolate = 'donut_chocolate', sprinkles = 'donut_sprinkles' },
        visuals = {
            donut_glazed = { radius = 0.046, height = 0.032, color = { 222, 196, 150 }, model = 'p_rs_donut_glazed' },
            donut_chocolate = { radius = 0.046, height = 0.032, color = { 96, 58, 38 }, model = 'p_rs_donut_chocolate' },
            donut_sprinkles = { radius = 0.046, height = 0.032, color = { 96, 58, 38 }, model = 'p_rs_donut_sprinkles' },
        },
        pack = 'p_rs_donut_box',
        extraItems = { 'donut_plain', 'glaze', 'chocolate_dip', 'sprinkles', 'donut_glazed', 'donut_chocolate', 'donut_sprinkles' },
    },

    -- smoothie blender (modules/kitchen/stations/blender): fruit picked on the tray follows the cursor and drops into
    -- the jug with a click (slot `jug`); the lid goes on (click the jug), hold the button on it to blend: the chunks turn
    -- smooth, let go in the green band. Then hold on the cup (slot `cup`, a smoothie cup) to pour, let go in the green
    -- zone, and take it. The prop's origin is on the counter at the blender base (p_rs_blender_station, measured: the jug's
    -- origin sits at (0, 0, 0.122); the fruit bins on the right, surface z 0.04).
    blender = {
        behaviour = 'blender',
        icon = 'fa-solid fa-blender',
        slots = { vec3(0.0, 0.0, 0.122), vec3(-0.21, -0.04, -0.048) },
        jug = 1, cup = 2,
        cam = { pos = vec3(0.02, -0.55, 0.62), look = vec3(0.02, 0.0, 0.16), fov = 55.0 },
        anim = { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle', flag = 1 },
        props = { { model = 'p_rs_blender_station', offset = vec3(0.0, 0.0, 0.0) } },
        -- vessel = the jug on the base (p_rs_blender_jug, origin bottom centre, opaque, handle +X, spout -X): the inside the
        -- mix fills (like a cup's liquid: floor, rim, inner radius there), mix = an inner mesh scaled with the level
        -- (p_rs_blender_mix, optional), lid = the drawn lid (the jug has none). To pour it is carried to `lift` (from the cup
        -- spot) and leans `tilt` degrees towards its spout; spout = the lip in the jug's own space.
        vessel = { model = 'p_rs_blender_jug', mix = 'p_rs_blender_mix', radius = 0.08, height = 0.25, color = { 176, 190, 198 },
            liquid = { base = 0.036, height = 0.235, bottom = 0.056, top = 0.074 }, lid = { color = { 46, 46, 50 }, height = 0.012 },
            lift = vec3(0.24, 0.0, 0.12), tilt = 62.0, spout = vec3(-0.074, 0.0, 0.235) },
        -- (the cup stands on the counter left of the station, 4.8 cm under its origin)
        -- what goes into the jug (one piece uses one item): color = drawn chunk / mix colour, bin = its bin on the station
        -- (a click on the bin takes a piece in the hand, like the tray)
        fruits = {
            strawberry = { item = 'strawberry', color = { 196, 42, 54 }, model = 'p_rs_strawberry', bin = vec3(0.185, -0.065, 0.04) },
            banana = { item = 'banana', color = { 226, 208, 124 }, model = 'p_rs_banana_slices', bin = vec3(0.275, -0.065, 0.04) },
            mango = { item = 'mango', color = { 232, 162, 42 }, model = 'p_rs_mango_cubes', bin = vec3(0.185, 0.065, 0.04) },
            berries = { item = 'berries', color = { 72, 50, 112 }, model = 'p_rs_berries', bin = vec3(0.275, 0.065, 0.04) },
            yogurt = { item = 'yogurt', color = { 224, 220, 206 }, model = false },
        },
        order = { 'strawberry', 'banana', 'mango', 'berries', 'yogurt' },
        max = 4,
        -- what a jug becomes: these things in any order (anything else blends into a mess)
        smoothies = {
            smoothie_strawberry = { fruits = { 'strawberry', 'banana', 'yogurt' }, color = { 214, 96, 112 }, model = 'p_rs_smoothie_strawberry' },
            smoothie_mango = { fruits = { 'mango', 'banana', 'yogurt' }, color = { 232, 176, 72 }, model = 'p_rs_smoothie_mango' },
            smoothie_berry = { fruits = { 'berries', 'strawberry', 'yogurt' }, color = { 126, 66, 120 }, model = 'p_rs_smoothie_berry' },
        },
        -- blending: `time` = seconds until it is smooth; perfect = { from, to } part of that time (a little past 1.0 is
        -- still fine); past `over` it is warm and watery (quality falls to `worst` there). Only with the lid on.
        blend = { time = 6.0, perfect = { 0.9, 1.3 }, over = 2.2, worst = 0.6 },
        -- the cup it is poured into (from the pocket): fillTime = seconds of pouring to the brim, perfect = green zone
        fillTime = 3.0,
        perfect = { 0.8, 0.95 },
        containers = {
            smoothie_cup = { visual = { radius = 0.047, height = 0.137, color = { 214, 214, 206 }, model = 'p_rs_smoothie_cup',
                liquid = { base = 0.007, height = 0.128, bottom = 0.029, top = 0.0435 } } },
        },
        stream = { width = 0.007, wobble = 0.0008, splash = 0.2, drip = 500 },
        extraItems = { 'strawberry', 'banana', 'mango', 'berries', 'yogurt', 'smoothie_cup', 'smoothie_strawberry', 'smoothie_mango', 'smoothie_berry' },
    },

    -- topping bar (modules/kitchen/stations/sundae): a soft-serve cup (made at the shake machine in a sundae cup) goes
    -- under one of the sauce pumps (slots 1-3, the pump decides the sauce): hold to pump, let go in the green zone.
    -- Toppings are shaken on with clicks (pick one on the tray, click the cup). A swirl: the cup goes on the mixer spindle
    -- (slot `spindle`), a topping in, hold to spin it in, let go in the green zone. The prop's origin is the drip grate under
    -- the caramel nozzle (p_rs_topping_bar, measured: nozzle tips 0.19 above the grate, 12 cm apart; the spindle's cup
    -- platform at (0.51, -0.015), top z 0.026; topping bins surface z 0.046).
    sundae = {
        behaviour = 'sundae',
        icon = 'fa-solid fa-ice-cream',
        slots = { vec3(-0.12, 0.0, 0.0), vec3(0.0, 0.0, 0.0), vec3(0.12, 0.0, 0.0), vec3(0.51, -0.015, 0.026) },
        spindle = 4,
        cam = { pos = vec3(0.19, -0.72, 0.5), look = vec3(0.19, 0.02, 0.06), fov = 55.0 },
        anim = { dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle', flag = 1 },
        props = { { model = 'p_rs_topping_bar', offset = vec3(0.0, 0.0, 0.0) } },
        -- the pumps above slots 1-3 (Config.Drinks: what a cup under each becomes) and the bottle each pump needs in the
        -- pocket (never used up)
        nozzles = { 'sauce_chocolate', 'sauce_caramel', 'sauce_strawberry' },
        pumps = { sauce_chocolate = 'chocolate_sauce', sauce_caramel = 'caramel_sauce', sauce_strawberry = 'strawberry_sauce' },
        fillTime = 3.0,             -- seconds of pumping until the cup is drowned
        perfect = { 0.55, 0.85 },
        -- a thick rope of sauce from the pump's nozzle (from the cup spot) onto the soft serve
        stream = { nozzle = vec3(0.0, 0.0, 0.19), width = 0.0055, speed = 0.09, wobble = 0.0005, splash = false, mound = true, drip = 700 },
        containers = {
            soft_serve_cup = { visual = { radius = 0.049, height = 0.117, color = { 214, 212, 204 }, model = 'p_rs_sundae_plain', liquid = false } },
        },
        -- the soft serve drawn in the cup (no prop of its own) and how a cup with sauce looks once it is in the green
        cream = { color = { 230, 222, 196 }, height = 0.055 },
        looks = {
            sundae_chocolate = { model = 'p_rs_sundae_chocolate' }, sundae_caramel = { model = 'p_rs_sundae_caramel' },
            sundae_strawberry = { model = 'p_rs_sundae_strawberry' }, swirl_cookie = { model = 'p_rs_swirl_cookie' },
            swirl_candy = { model = 'p_rs_swirl_candy' },
        },
        -- the topping bins: at = where its bin is (station space; a click on the bin shakes it onto the selected cup).
        -- The first shake of a topping on a cup uses one item, more shakes of it are free; `max` shakes in all on a cup.
        toppings = {
            sprinkles = { item = 'sprinkles', color = { 214, 64, 72 }, at = vec3(0.265, -0.075, 0.046) },
            cookie_crumbs = { item = 'cookie_crumbs', color = { 70, 52, 40 }, at = vec3(0.375, -0.075, 0.046) },
            nuts = { item = 'nuts', color = { 176, 128, 70 }, at = vec3(0.265, 0.085, 0.046) },
            candy_bits = { item = 'candy_bits', color = { 90, 150, 214 }, at = vec3(0.375, 0.085, 0.046) },
        },
        order = { 'sprinkles', 'cookie_crumbs', 'nuts', 'candy_bits' },
        maxShakes = 6, -- more shakes on one cup are refused; past `tooMany` the quality falls
        tooMany = 4,
        -- the mixer spindle: `time` = seconds until it is mixed through, perfect = the green part of that time (later
        -- than `time` it melts). What a swirl becomes: the topping it has most of (at least `need` shakes). spindle =
        -- the tip of the spindle shaft, from the spindle's cup spot (only drawn without the prop).
        swirl = { time = 4.0, perfect = { 0.7, 0.9 }, need = 2, spindle = vec3(0.0, 0.0, 0.019) },
        swirls = { cookie_crumbs = 'swirl_cookie', candy_bits = 'swirl_candy' },
        pack = false, -- served as they are (the cup is the packaging)
        extraItems = { 'soft_serve_cup', 'chocolate_sauce', 'caramel_sauce', 'strawberry_sauce', 'sprinkles', 'cookie_crumbs', 'nuts', 'candy_bits',
            'sundae_chocolate', 'sundae_caramel', 'sundae_strawberry', 'swirl_cookie', 'swirl_candy' },
    },
}

-- ===== drinks ================================================================
-- [nozzle id] = what a filled container becomes. Stations list their nozzles (drinks = { ... });
-- espresso and shake machines have a default list in their type.
--   item  = the product, whatever the container
--   items = { [container item] = product } when it depends on the container
--   with  = { [extra] = product } when an extra was added (milk makes an espresso a latte)
Config.Drinks = {
    cola = { label = 'eCola', item = 'cup_cola', color = { 74, 40, 28 } },
    sprunk = { label = 'Sprunk', item = 'cup_sprunk', color = { 120, 190, 70 } },
    orange = { label = 'Orang-O-Tang', item = 'cup_orange', color = { 226, 140, 40 } },
    cola_light = { label = 'eCola Light', item = 'cup_cola_light', color = { 128, 84, 60 } },
    espresso = { label = 'Espresso', item = 'espresso', with = { milk = 'latte' }, color = { 60, 36, 24 } },
    vanilla = { label = 'Vanilla', items = { shake_cup = 'shake_vanilla', wafer_cone = 'icecream_vanilla', sundae_cup = 'soft_serve_cup' }, color = { 226, 214, 170 } },
    strawberry = { label = 'Strawberry', items = { shake_cup = 'shake_strawberry', wafer_cone = 'icecream_strawberry', sundae_cup = 'soft_serve_cup' }, color = { 222, 132, 150 } },
    -- the sauce pumps of the topping bar (Config.Stations.sundae): a soft-serve cup under one becomes its sundae
    sauce_chocolate = { label = 'Chocolate', items = { soft_serve_cup = 'sundae_chocolate' }, color = { 74, 42, 28 } },
    sauce_caramel = { label = 'Caramel', items = { soft_serve_cup = 'sundae_caramel' }, color = { 186, 118, 48 } },
    sauce_strawberry = { label = 'Strawberry', items = { soft_serve_cup = 'sundae_strawberry' }, color = { 186, 44, 62 } },
}

-- ===== layers ================================================================
-- What can be put on an assembly board, one on top of another. The heights are the ones of the
-- props: the script stacks by them.
---@class Layer
---@field label string
---@field group? string    [told to the page so it can sort the tray: 'burger', 'pizza']
---@field item? string     [inventory item one layer uses up]
---@field free? boolean    [uses nothing up (the top half of a bun that is already on the board)]
---@field needs? string    [layer that has to be in the stack already]
---@field keep? boolean    [the item is needed but stays in the pocket (a sauce bottle)]
---@field tool? string     [hand tool shown for a moment when the layer goes down]
---@field soft? boolean    [squashes a little when it is dropped onto the stack (cheese, sauce, leaves)]
Config.Layers = {
    bun_bottom = { label = 'Bun (bottom)', group = 'burger', item = 'burger_bun', visual = { radius = 0.06, height = 0.022, color = { 204, 150, 84 }, model = 'p_rs_bun_bottom' } },
    patty = { label = 'Beef patty', group = 'burger', item = 'grilled_patty', visual = { radius = 0.055, height = 0.02, color = { 104, 62, 38 }, model = 'p_rs_patty_done' } },
    chicken = { label = 'Chicken fillet', group = 'burger', item = 'fried_chicken_fillet', visual = { radius = 0.055, height = 0.024, color = { 190, 128, 52 }, model = 'p_rs_chicken_done' } },
    cheese = { label = 'Cheese', group = 'burger', item = 'cheese_slice', soft = true, visual = { radius = 0.058, height = 0.005, color = { 226, 178, 50 }, model = 'p_rs_cheese' } },
    bacon = { label = 'Bacon', group = 'burger', item = 'grilled_bacon', visual = { radius = 0.055, height = 0.007, color = { 150, 58, 44 }, model = 'p_rs_bacon_done' } },
    lettuce = { label = 'Lettuce', group = 'burger', item = 'lettuce_leaf', soft = true, visual = { radius = 0.065, height = 0.008, color = { 110, 168, 72 }, model = 'p_rs_lettuce_leaf' } },
    tomato = { label = 'Tomato', group = 'burger', item = 'tomato_slice', soft = true, visual = { radius = 0.052, height = 0.008, color = { 196, 52, 44 }, model = 'p_rs_tomato_slice' } },
    onion = { label = 'Onion', group = 'burger', item = 'onion_slice', soft = true, visual = { radius = 0.05, height = 0.006, color = { 204, 190, 204 }, model = 'p_rs_onion_slice' } },
    pickles = { label = 'Pickles', group = 'burger', item = 'pickle_slice', visual = { radius = 0.045, height = 0.005, color = { 96, 128, 56 }, model = 'p_rs_pickles' } },
    sauce = { label = 'Sauce', group = 'burger', item = 'burger_sauce', keep = true, tool = 'sauce_bottle', soft = true, visual = { radius = 0.05, height = 0.003, color = { 206, 96, 50 }, model = 'p_rs_sauce' } },
    bun_top = { label = 'Bun (top)', group = 'burger', free = true, needs = 'bun_bottom', visual = { radius = 0.06, height = 0.03, color = { 196, 138, 72 }, model = 'p_rs_bun_top' } },
    -- pizza (no props of their own: discs, until the finished stack shows the recipe's `visual`)
    pizza_dough = { label = 'Pizza dough', group = 'pizza', item = 'pizza_dough', visual = { radius = 0.15, height = 0.012, color = { 222, 204, 160 }, model = false } },
    pizza_sauce = { label = 'Tomato sauce', group = 'pizza', item = 'pizza_sauce', keep = true, needs = 'pizza_dough', tool = 'sauce_bottle', soft = true, visual = { radius = 0.135, height = 0.002, color = { 176, 48, 36 }, model = false } },
    pizza_cheese = { label = 'Grated cheese', group = 'pizza', item = 'grated_cheese', needs = 'pizza_dough', soft = true, visual = { radius = 0.13, height = 0.004, color = { 226, 208, 150 }, model = false } },
    pizza_pepperoni = { label = 'Pepperoni', group = 'pizza', item = 'pepperoni', needs = 'pizza_dough', visual = { radius = 0.12, height = 0.004, color = { 150, 44, 36 }, model = false } },
    -- off the grill
    chicken_breast = { label = 'Grilled chicken', group = 'burger', item = 'grilled_chicken_breast', visual = { radius = 0.055, height = 0.022, color = { 196, 140, 80 }, model = 'p_rs_chicken_breast_done' } },
    veggie_patty = { label = 'Veggie patty', group = 'burger', item = 'grilled_veggie_patty', visual = { radius = 0.055, height = 0.02, color = { 118, 96, 52 }, model = 'p_rs_veggie_patty_done' } },
    -- breakfast (from the griddle)
    muffin_bottom = { label = 'English muffin', group = 'breakfast', item = 'english_muffin', visual = { radius = 0.05, height = 0.02, color = { 214, 180, 130 }, model = false } },
    sausage_patty = { label = 'Sausage patty', group = 'breakfast', item = 'sausage_patty', visual = { radius = 0.048, height = 0.012, color = { 128, 78, 48 }, model = 'p_rs_sausage_patty_done' } },
    fried_egg = { label = 'Fried egg', group = 'breakfast', item = 'fried_egg', soft = true, visual = { radius = 0.052, height = 0.01, color = { 226, 214, 170 }, model = 'p_rs_egg_fried_done' } },
    muffin_top = { label = 'Muffin (top)', group = 'breakfast', free = true, needs = 'muffin_bottom', visual = { radius = 0.05, height = 0.022, color = { 206, 170, 120 }, model = false } },
    pancake = { label = 'Pancake', group = 'breakfast', item = 'pancakes', visual = { radius = 0.065, height = 0.012, color = { 196, 140, 72 }, model = 'p_rs_pancake_done' } },
    syrup = { label = 'Syrup', group = 'breakfast', free = true, needs = 'pancake', soft = true, tool = 'sauce_bottle', visual = { radius = 0.05, height = 0.003, color = { 122, 64, 26 }, model = false } },
    -- sandwiches (toasted in the press afterwards)
    sandwich_bread = { label = 'Sandwich bread', group = 'sandwich', item = 'sandwich_bread', visual = { radius = 0.062, height = 0.014, color = { 222, 200, 156 }, model = false } },
    ham = { label = 'Ham', group = 'sandwich', item = 'ham_slice', soft = true, visual = { radius = 0.058, height = 0.004, color = { 214, 140, 140 }, model = false } },
    mozzarella = { label = 'Mozzarella', group = 'sandwich', item = 'mozzarella', soft = true, visual = { radius = 0.05, height = 0.006, color = { 222, 220, 206 }, model = false } },
    bread_top = { label = 'Bread (top)', group = 'sandwich', free = true, needs = 'sandwich_bread', visual = { radius = 0.062, height = 0.014, color = { 216, 192, 146 }, model = false } },
    -- sides from the fryer and the griddle, packed on the board into their box / cup / bag
    nuggets = { label = 'Nuggets', group = 'sides', item = 'nuggets', visual = { radius = 0.07, height = 0.04, color = { 204, 146, 60 }, model = 'p_rs_nuggets_done' } },
    onion_rings = { label = 'Onion rings', group = 'sides', item = 'onion_rings', visual = { radius = 0.07, height = 0.04, color = { 210, 156, 64 }, model = 'p_rs_onion_rings_done' } },
    mozza_sticks = { label = 'Mozzarella sticks', group = 'sides', item = 'mozza_sticks', visual = { radius = 0.07, height = 0.035, color = { 200, 136, 56 }, model = 'p_rs_mozza_sticks_done' } },
    wings = { label = 'Chicken wings', group = 'sides', item = 'wings', visual = { radius = 0.075, height = 0.045, color = { 176, 96, 44 }, model = 'p_rs_wings_done' } },
    hash_brown = { label = 'Hash brown', group = 'sides', item = 'hash_brown', visual = { radius = 0.04, length = 0.1, height = 0.015, color = { 196, 140, 60 }, model = 'p_rs_hash_brown_done' } },
}

-- ===== recipes ===============================================================
-- `layers` (bottom to top) = a dish built on the board. The stack has to match exactly for full
-- quality; the right ingredients in the wrong order still give the dish, at `Config.WrongOrder`.
-- Recipes without layers are made on another station; their `steps` are only printed on the recipe card.
---@class Recipe
---@field label string
---@field item string        [inventory item the finished dish is (what the menu sells)]
---@field layers? string[]
---@field makes? string      [what the board hands out when that is not `item` yet (a raw pizza that still has to be baked)]
---@field after? string[]    [steps printed under the layers: what happens after the board]
---@field visual? table      [shown instead of the layers once the stack matches exactly: { model = 'prop' }]
---@field wrap? string|false [what "wrap it up" packs it in (a prop; none = the burger paper, false = simply taken)]
---@field before? string[]   [steps printed above the layers: what happens before the board (fry the nuggets first)]
---@field steps? string[]
-- `station`: the station type(s) the recipe card belongs to (the overlay shows it there)
Config.Recipes = {
    classic_burger = { label = 'Classic Burger', station = 'board', item = 'classic_burger',
        layers = { 'bun_bottom', 'patty', 'lettuce', 'tomato', 'sauce', 'bun_top' } },
    cheese_burger = { label = 'Cheeseburger', station = 'board', item = 'cheese_burger',
        layers = { 'bun_bottom', 'patty', 'cheese', 'pickles', 'onion', 'sauce', 'bun_top' } },
    double_burger = { label = 'Double Bacon Burger', station = 'board', item = 'double_burger',
        layers = { 'bun_bottom', 'patty', 'cheese', 'patty', 'cheese', 'bacon', 'sauce', 'bun_top' } },
    chicken_burger = { label = 'Chicken Burger', station = 'board', item = 'chicken_burger',
        layers = { 'bun_bottom', 'chicken', 'lettuce', 'tomato', 'sauce', 'bun_top' } },
    portion_fries = { label = 'Fries', station = 'fryer', item = 'portion_fries',
        steps = { 'Fryer: drop in frozen fries', 'Lift the basket in the green zone' } },
    cup_cola = { label = 'eCola', station = 'drinks', item = 'cup_cola', steps = { 'Drinks: put a cup under eCola', 'Hold to pour up to the green zone' } },
    cup_sprunk = { label = 'Sprunk', station = 'drinks', item = 'cup_sprunk', steps = { 'Drinks: put a cup under Sprunk', 'Hold to pour up to the green zone' } },
    cup_orange = { label = 'Orang-O-Tang', station = 'drinks', item = 'cup_orange', steps = { 'Drinks: put a cup under Orang-O-Tang', 'Hold to pour up to the green zone' } },
    cup_cola_light = { label = 'eCola Light', station = 'drinks', item = 'cup_cola_light', steps = { 'Drinks: put a cup under eCola Light', 'Hold to pour up to the green zone' } },

    pizza_margherita = { label = 'Pizza Margherita', station = { 'board', 'pizza_oven' }, item = 'pizza_margherita', makes = 'raw_pizza_margherita',
        layers = { 'pizza_dough', 'pizza_sauce', 'pizza_cheese' },
        after = { 'Pizza oven: slide it in', 'Turn it once around half time', 'Take it out in the green zone (needs a pizza box)' } },
    pizza_pepperoni = { label = 'Pizza Pepperoni', station = { 'board', 'pizza_oven' }, item = 'pizza_pepperoni', makes = 'raw_pizza_pepperoni',
        layers = { 'pizza_dough', 'pizza_sauce', 'pizza_cheese', 'pizza_pepperoni' }, visual = { model = 'p_rs_pizza_raw' },
        after = { 'Pizza oven: slide it in', 'Turn it once around half time', 'Take it out in the green zone (needs a pizza box)' } },

    noodle_box_chicken = { label = 'Chicken Noodles', station = 'wok', item = 'noodle_box_chicken',
        steps = { 'Wok: chicken strips', 'Wok vegetables', 'Noodles', 'Soy sauce', 'Toss every few seconds', 'Box it in the green zone (needs a noodle box)' } },
    noodle_box_veg = { label = 'Vegetable Noodles', station = 'wok', item = 'noodle_box_veg',
        steps = { 'Wok: onion slices', 'Wok vegetables', 'Noodles', 'Soy sauce', 'Toss every few seconds', 'Box it in the green zone (needs a noodle box)' } },

    pasta_pomodoro = { label = 'Spaghetti Pomodoro', station = 'wok', item = 'pasta_pomodoro',
        steps = { 'Wok: onion slices', 'Spaghetti', 'Tomato sauce', 'Toss every few seconds', 'Plate it in the green zone (needs a pasta plate)' } },
    pasta_chicken = { label = 'Chicken Spaghetti', station = 'wok', item = 'pasta_chicken',
        steps = { 'Wok: chicken strips', 'Spaghetti', 'Tomato sauce', 'Toss every few seconds', 'Plate it in the green zone (needs a pasta plate)' } },

    espresso = { label = 'Espresso', station = 'coffee', item = 'espresso', steps = { 'Espresso machine: cup under a group head', 'Hold to brew, stop in the green zone (a short pour)' } },
    latte = { label = 'Latte', station = 'coffee', item = 'latte', steps = { 'Espresso machine: cup under a group head', 'Hold to brew, stop in the green zone', 'Add milk' } },
    shake_vanilla = { label = 'Vanilla Shake', station = 'shake', item = 'shake_vanilla', steps = { 'Shake machine: shake cup under Vanilla', 'Hold to pour up to the green zone' } },
    shake_strawberry = { label = 'Strawberry Shake', station = 'shake', item = 'shake_strawberry', steps = { 'Shake machine: shake cup under Strawberry', 'Hold to pour up to the green zone' } },
    icecream_vanilla = { label = 'Vanilla Cone', station = 'shake', item = 'icecream_vanilla', steps = { 'Shake machine: cone under Vanilla', 'Hold to swirl up to the green zone' } },
    icecream_strawberry = { label = 'Strawberry Cone', station = 'shake', item = 'icecream_strawberry', steps = { 'Shake machine: cone under Strawberry', 'Hold to swirl up to the green zone' } },

    -- grill extras
    chicken_burger_grilled = { label = 'Grilled Chicken Burger', station = 'board', item = 'chicken_burger_grilled',
        layers = { 'bun_bottom', 'chicken_breast', 'lettuce', 'tomato', 'sauce', 'bun_top' },
        before = { 'Grill: chicken breast, both sides' } },
    veggie_burger = { label = 'Veggie Burger', station = 'board', item = 'veggie_burger',
        layers = { 'bun_bottom', 'veggie_patty', 'lettuce', 'tomato', 'onion', 'sauce', 'bun_top' },
        before = { 'Grill: veggie patty, both sides' } },
    -- fryer sides, packed on the board
    nugget_box = { label = 'Nuggets (6)', station = 'board', item = 'nugget_box', layers = { 'nuggets' },
        visual = { model = 'p_rs_nugget_box' }, wrap = 'p_rs_nugget_box',
        before = { 'Fryer: frozen nuggets', 'Lift the basket in the green zone' } },
    onion_ring_cup = { label = 'Onion Rings', station = 'board', item = 'onion_ring_cup', layers = { 'onion_rings' },
        visual = { model = 'p_rs_snack_cup' }, wrap = 'p_rs_snack_cup_rings',
        before = { 'Fryer: frozen onion rings', 'Lift the basket in the green zone' } },
    mozza_cup = { label = 'Mozzarella Sticks', station = 'board', item = 'mozza_cup', layers = { 'mozza_sticks' },
        visual = { model = 'p_rs_snack_cup' }, wrap = 'p_rs_snack_cup_sticks',
        before = { 'Fryer: frozen mozzarella sticks', 'Lift the basket in the green zone' } },
    wings_cup = { label = 'Chicken Wings', station = 'board', item = 'wings_cup', layers = { 'wings' },
        visual = { model = 'p_rs_snack_cup' }, wrap = 'p_rs_snack_cup_wings',
        before = { 'Fryer: raw wings', 'Lift the basket in the green zone' } },
    -- breakfast: the griddle, then the board
    breakfast_muffin = { label = 'Breakfast Muffin', station = 'board', item = 'breakfast_muffin',
        layers = { 'muffin_bottom', 'sausage_patty', 'fried_egg', 'cheese', 'muffin_top' }, wrap = 'p_rs_breakfast_muffin',
        before = { 'Griddle: sausage patty, both sides', 'Griddle: crack an egg, fry both sides' } },
    pancake_plate = { label = 'Pancakes', station = 'board', item = 'pancake_plate',
        layers = { 'pancake', 'pancake', 'pancake', 'syrup' }, visual = { model = 'p_rs_pancake_stack' }, wrap = 'p_rs_pancake_stack',
        before = { 'Griddle: pour three round pancakes', 'Flip each once bubbles show' } },
    hash_brown_bag = { label = 'Hash Brown', station = 'board', item = 'hash_brown_bag', layers = { 'hash_brown' }, wrap = 'p_rs_hash_brown_bag',
        before = { 'Griddle: frozen hash brown, both sides' } },
    -- hot dog roller
    hotdog = { label = 'Hot Dog', station = 'hotdog', item = 'hotdog',
        steps = { 'Hot dog roller: a sausage on a roller', 'Bun from the warmer onto the dressing spot', 'Roasted sausage into the bun',
            'Draw mustard / ketchup along the sausage', 'Serve it in its tray' } },
    -- panini press: built raw on the board, then toasted
    panini_ham = { label = 'Ham Panini', station = { 'board', 'press' }, item = 'panini_ham', makes = 'raw_panini_ham',
        layers = { 'sandwich_bread', 'ham', 'mozzarella', 'bread_top' }, visual = { model = 'p_rs_panini_raw' },
        after = { 'Panini press: put it on, pull the lid down', 'Lift the lid in the green zone and take it' } },
    panini_caprese = { label = 'Caprese Panini', station = { 'board', 'press' }, item = 'panini_caprese', makes = 'raw_panini_caprese',
        layers = { 'sandwich_bread', 'mozzarella', 'tomato', 'bread_top' }, visual = { model = 'p_rs_panini_raw' },
        after = { 'Panini press: put it on, pull the lid down', 'Lift the lid in the green zone and take it' } },
    -- taco line
    taco = { label = 'Taco', station = 'taco', item = 'taco',
        steps = { 'Taco line: warm a tortilla on the plancha, flip it once', 'Click it onto the prep board', 'Taco meat', 'Cheese', 'Salsa', 'Lettuce',
            'Click the tortilla to fold it' } },
    burrito = { label = 'Burrito', station = 'taco', item = 'burrito',
        steps = { 'Taco line: warm a tortilla on the plancha, flip it once', 'Click it onto the prep board', 'Rice', 'Beans', 'Taco meat', 'Cheese',
            'Sour cream', 'Press on it and drag forward in one smooth curve to roll it' } },
    nachos = { label = 'Nachos', station = 'taco', item = 'nachos',
        steps = { 'Taco line: chips onto the tray', 'Hold to pour the cheese sauce, let go in the green zone', 'Jalapenos on top', 'Serve it' } },
    -- kebab grill
    kebab_wrap = { label = 'Kebab Wrap', station = 'kebab', item = 'kebab_wrap',
        steps = { 'Kebab grill: a cone on the spit, wait until it browns', 'Hold on the cone and move the knife down it: the shavings fall in the tray',
            'A pita on the board', 'Meat from the tray', 'Lettuce', 'Tomato', 'Garlic sauce', 'Wrap it up' } },
    -- donut fryer
    donut_glazed = { label = 'Glazed Donut', station = 'donut', item = 'donut_glazed',
        steps = { 'Donut fryer: a dough ring into the oil, flip it once', 'Click it out onto the screen', 'Hold on the glaze tray, let go in the green band',
            'Box it' } },
    donut_chocolate = { label = 'Chocolate Donut', station = 'donut', item = 'donut_chocolate',
        steps = { 'Donut fryer: a dough ring into the oil, flip it once', 'Click it out onto the screen', 'Hold on the chocolate tray, let go in the green band',
            'Box it' } },
    donut_sprinkles = { label = 'Sprinkle Donut', station = 'donut', item = 'donut_sprinkles',
        steps = { 'Donut fryer: a dough ring into the oil, flip it once', 'Click it out onto the screen', 'Dip it in chocolate or glaze',
            'Click the shaker three times', 'Box it' } },
    -- blender
    smoothie_strawberry = { label = 'Strawberry Smoothie', station = 'blender', item = 'smoothie_strawberry',
        steps = { 'Blender: strawberry, banana, yogurt into the jug', 'Lid on, hold to blend until smooth', 'Hold on the cup to pour up to the green zone' } },
    smoothie_mango = { label = 'Mango Smoothie', station = 'blender', item = 'smoothie_mango',
        steps = { 'Blender: mango, banana, yogurt into the jug', 'Lid on, hold to blend until smooth', 'Hold on the cup to pour up to the green zone' } },
    smoothie_berry = { label = 'Berry Smoothie', station = 'blender', item = 'smoothie_berry',
        steps = { 'Blender: berries, strawberry, yogurt into the jug', 'Lid on, hold to blend until smooth', 'Hold on the cup to pour up to the green zone' } },
    -- topping bar (the soft serve comes from the shake machine, in a sundae cup)
    sundae_chocolate = { label = 'Chocolate Sundae', station = 'sundae', item = 'sundae_chocolate',
        steps = { 'Shake machine: a sundae cup under either flavour', 'Topping bar: the cup under the chocolate pump', 'Hold to pump, let go in the green zone',
            'Toppings if you like, then serve' } },
    sundae_caramel = { label = 'Caramel Sundae', station = 'sundae', item = 'sundae_caramel',
        steps = { 'Shake machine: a sundae cup under either flavour', 'Topping bar: the cup under the caramel pump', 'Hold to pump, let go in the green zone',
            'Toppings if you like, then serve' } },
    sundae_strawberry = { label = 'Strawberry Sundae', station = 'sundae', item = 'sundae_strawberry',
        steps = { 'Shake machine: a sundae cup under either flavour', 'Topping bar: the cup under the strawberry pump', 'Hold to pump, let go in the green zone',
            'Toppings if you like, then serve' } },
    swirl_cookie = { label = 'Cookie Swirl', station = 'sundae', item = 'swirl_cookie',
        steps = { 'Shake machine: a sundae cup under either flavour', 'Topping bar: the cup on the mixer spindle', 'Cookie crumbs: two shakes',
            'Hold to spin, let go in the green zone', 'Serve it' } },
    swirl_candy = { label = 'Candy Swirl', station = 'sundae', item = 'swirl_candy',
        steps = { 'Shake machine: a sundae cup under either flavour', 'Topping bar: the cup on the mixer spindle', 'Candy bits: two shakes',
            'Hold to spin, let go in the green zone', 'Serve it' } },
}

-- quality multiplier for a dish with the right ingredients in the wrong order, and for a drink packed with ice when
-- the order asked for none (or the other way round: menu / cart lines with `ice`, config/restaurants.lua)
Config.WrongOrder = 0.7

-- Special requests on orders ("no pickles", an allergy, extra sauce). NPC customers and NPC deliveries add one
-- now and then (Config.Npc.requests / Config.Delivery.npc.requests); the ticket and the kitchen screen show it
-- after the dish ("Cheeseburger (no pickles)"). On the assembly board the dish is built the changed way: `remove`
-- = that layer is left out (every one of it), `add` = one more of that layer right after it. A request only goes
-- on a dish whose recipe has the layer. Handed over the wrong way, the dish counts at Config.WrongOrder and an NPC
-- customer wants that line back (refunded from the society) and rates low. allergy = true: said as an allergy.
-- label = what the ticket says (locales rs_req_<key> win over it).
Config.Requests = {
    no_pickles = { remove = 'pickles' },
    no_onion = { remove = 'onion' },
    no_tomato = { remove = 'tomato' },
    no_sauce = { remove = 'sauce' },
    extra_sauce = { add = 'sauce' },
    extra_cheese = { add = 'cheese' },
    dairy = { remove = 'cheese', allergy = true },
}

-- Food on a grill, fryer, griddle, oven or wok that has not reached its green zone yet: false = it stays where it is
-- ("not cooked yet"), true = it can be taken anyway as the cooked item at low quality (up to 60 % just before the green)
Config.TakeUndercooked = false

-- ===== freshness =============================================================
-- Ingredients ordered at the storage carry a best-before date in their metadata. Nothing ticks:
-- the date is only read when an ingredient is put on a station. The oldest piece is used first.
-- Inventories without metadata simply never show a date and nothing spoils.
-- To stamp ingredients sold elsewhere (a shop, a farm job): exports.p_restaurants:freshMeta(item)
Config.Freshness = {
    enabled = true,
    -- hours (real time) an ingredient stays fresh out of the fridge. Not listed = never spoils.
    life = {
        raw_patty = 36, raw_bacon = 48, raw_chicken_fillet = 36, chicken_strips = 36,
        cheese_slice = 72, grated_cheese = 72, milk = 48, pizza_dough = 36,
        lettuce_head = 48, tomato = 72, onion = 120, wok_vegetables = 48,
        burger_bun = 48, noodles = 96, spaghetti = 96, pepperoni_stick = 120,
        raw_wings = 36, raw_chicken_breast = 36, veggie_patty = 72, egg = 168, pancake_batter = 24, raw_sausage_patty = 48,
        english_muffin = 72, raw_sausage = 72, hotdog_bun = 48, sandwich_bread = 72, ham_slice = 72, mozzarella = 72,
        tortilla = 120, taco_meat = 36, rice = 72, beans = 96, salsa = 72, sour_cream = 72, kebab_meat = 36, pita = 72,
        donut_dough = 24, strawberry = 72, banana = 96, mango = 96, berries = 72, yogurt = 96,
    },
    -- deliveries within this many minutes share one date, so they stack
    bucket = 30,
    -- the last part of its life it is "nearly off": quality x nearQuality
    near = 0.15, nearQuality = 0.85,
    -- past the date: quality x spoiledQuality...
    spoiledQuality = 0.5,
    -- ...and this much of its life past the date it is rotten and refused (false = never refused)
    rotten = 0.25,
    -- The restaurant's storage is a fridge: time passes `keeps` times slower inside. Every
    -- `interval` minutes the dates of what lies in it are moved (one read of the stash, one write
    -- per dated stack). Needs an inventory with metadata on stash items; false = a plain stash.
    fridge = { keeps = 3.0, interval = 10 },
}

-- ===== smoke and fire ========================================================
-- Something left burning on a 'heat' station smokes. Left much longer, the station catches fire:
-- everything on it is gone and it can't be used until the fire is out.
-- Machines wear out: every finished item adds to a station's wear and after `uses` (a random number between the
-- two, times the type's factor below) it breaks down. A broken machine smokes and sparks and takes nothing until
-- someone repairs it (a short minigame at the machine). Before that, from `service.from` of its life, a quick
-- service resets the wear. Stations not listed in `types` never wear out (boards, cutting boards).
Config.Wear = {
    enabled = true,
    uses = { 140, 220 },
    -- how fast each type wears (1.0 = normal, 2.0 = breaks in half the uses)
    types = { grill = 1.0, fryer = 1.0, drinks = 0.6, coffee = 1.2, shake = 1.4, pizza_oven = 0.8, wok = 0.8, griddle = 1.0,
        hotdog = 0.8, press = 1.0, donut = 1.0, blender = 1.3, sundae = 1.3, kebab = 0.9 },
    -- the repair: an item it needs (false = none; not used up), skill checks to pass, then a progress bar
    repair = { item = false, checks = { 'easy', 'easy', 'medium', 'medium' }, time = 9000,
        anim = { dict = 'mini@repair', clip = 'fixing_a_ped', flag = 1 } },
    -- the service: from this part of the machine's life on, shorter, no checks
    service = { from = 0.6, time = 5000, anim = { dict = 'mini@repair', clip = 'fixing_a_ped', flag = 1 } },
    -- what a broken machine shows (particle effects at the station's origin)
    fx = {
        smoke = { asset = 'core', name = 'ent_amb_generator_smoke', scale = 0.5, offset = vec3(0.0, 0.05, 0.3) },
        sparks = { asset = 'core', name = 'ent_sht_electrical_box', scale = 0.6, offset = vec3(0.0, 0.1, 0.2), every = 2600 },
    },
}

-- Mise en place: an assembly board has prep bins. "Fill the bins" at the board tips in what the cook carries
-- of each ingredient (cut and ready, one go), up to `size` portions a bin. While a bin has portions, that layer
-- comes from the bin: nobody needs it in their pockets, and a prepped bin adds `bonus` quality. Portions keep
-- `life` minutes after the bin was filled; then the rest is thrown away (counted as waste in the daily report).
Config.PrepBins = {
    enabled = true,
    size = 20,
    life = 45,
    bonus = 5,
    -- seconds of the progress bar per portion tipped in (the whole fill: at most `maxTime`)
    perPortion = 0.25, maxTime = 6,
    -- which layers a station type keeps in bins
    bins = {
        board = { 'lettuce', 'tomato', 'onion', 'pickles', 'cheese', 'bacon' },
    },
}

Config.Fire = {
    enabled = true,
    smokeAfter = 2,     -- seconds something has been burning before the station smokes
    after = 75,         -- seconds of burning until it catches fire (false = smoke only)
    burnOut = 600,      -- a fire nobody puts out dies by itself after this many seconds (false = never)
    extinguish = {
        anyone = true,  -- false = only employees of the restaurant
        -- spraying the fire extinguisher weapon at the station for `sprayTime` seconds (false = off)
        weapon = 'WEAPON_FIREEXTINGUISHER',
        sprayTime = 4.0,
        range = 6.0,
        -- or: a target option with a progress bar for players who carry one of these items (false = off).
        -- The extinguisher is not used up.
        items = { 'WEAPON_FIREEXTINGUISHER', 'weapon_fireextinguisher', 'fire_extinguisher' },
        time = 7000,
        anim = { dict = 'weapon@w_sp_jerrycan', clip = 'fire', flag = 49 },
        -- held during the progress bar (skipped when the model is missing)
        prop = { model = 'prop_fire_exting_1a', bone = 28422, pos = vec3(0.0, 0.0, -0.25), rot = vec3(0.0, 0.0, 0.0) },
    },
    -- particle effects: asset, effect name, scale, offset from the station's origin, optional colour (0.0-1.0)
    fx = {
        smoke = { asset = 'core', name = 'exp_grd_grenade_smoke', scale = 0.18, offset = vec3(0.0, 0.0, 0.05), color = { 0.25, 0.25, 0.25 }, alpha = 0.6 },
        fire = {
            { asset = 'core', name = 'fire_wrecked_plane_cockpit', scale = 0.7, offset = vec3(0.0, 0.0, 0.0) },
            { asset = 'scr_agencyheistb', name = 'scr_env_agency3b_smoke', scale = 0.35, offset = vec3(0.0, 0.0, 0.4) },
        },
    },
}

--- Called on the server when a station catches fire. Empty by default: call your dispatch here.
---@param restaurantId string
---@param restaurant table   [the Config.Restaurants entry]
---@param stationId string
---@param coords vector3
function Config.Fire.dispatch(restaurantId, restaurant, stationId, coords)
    -- exports['ps-dispatch']:CustomAlert({ coords = coords, message = 'Kitchen fire: ' .. restaurant.label, ... })
end

-- How forgiving the cooking is: 'easy' | 'normal' | 'hard', or a table of your own { burn, band, cuts }:
--   burn = the time between done and burnt x this     band = every green zone (pours, dips, blends, clean cuts) x this
--   cuts = the knife strokes a piece needs x this
-- easy suits a busy RP service or casual servers, hard a cooking-sim crowd. Applied once when the resource starts.
Config.Difficulty = 'normal'

-- One cook per station: true = a station somebody works is taken until they leave it ("Anna is working here");
-- false = several cooks can work the same station at once (each slot remembers who put the food on it)
Config.StationLock = true

-- ===== motion: camera and animations =========================================
-- Pure presentation on every client: the server's timers and decisions never wait for any of it.
-- Positions are in station space (x = right of the cook, y = away, z = up), measured from the slot.
Config.KitchenMotion = {
    -- things are animated only this close to a station (metres); farther away they simply change
    distance = 12.0,
    -- the timer cards above cooking things: only this close (metres), and (sight) only with nothing solid in between
    gauges = { distance = 3.0, sight = true },
    camera = {
        enter = 700,        -- ms the camera glides from the game camera to the station (ease in-out)
        leave = 650,        -- ms back to the game camera
        pan = 0.3,          -- part of a slot's sideways offset the camera follows when you pick it (0 = never pans)
        panTime = 450,
        nearClip = 0.03,
        -- a little hand-held life (shake name of the game, amplitude; false = a still camera)
        shake = { name = 'HAND_SHAKE', amplitude = 0.04 },
    },
    -- something put down comes from above the tray in a short arc
    place = { time = 380, from = vec3(0.0, -0.3, 0.22), arc = 0.05 },
    -- taken off: up and towards the cook, fading out
    take = { time = 400, to = vec3(0.0, -0.3, 0.28) },
    -- thrown away: an arc off to the side of the station, dropping and fading
    trash = { time = 560, side = 0.45, arc = 0.12, drop = 0.3 },
    -- grill / bacon: the spatula (a Config.HandTools key) slides under it, lifts, the food turns over in an arc.
    -- blade = metres from the spatula's origin to the middle of its blade, pitch = degrees the handle is raised
    flip = { time = 700, tool = 'spatula', arc = 0.07, blade = 0.23, pitch = 8.0 },
    -- pizza oven: turned round on the deck; wok: tossed (the food jumps, the wok rocks)
    turn = { time = 600, lift = 0.012 },
    toss = { time = 420, lift = 0.06, tilt = 12.0, wok = 0.015 },
    -- cutting board: every cut jolts the piece
    chop = { time = 160, dip = 0.006 },
    -- assembly board: a new layer drops onto the stack and settles
    layer = { time = 240, drop = 0.12, settle = 0.004, settleTime = 140 },
    -- "wrap it up": the stack folds into this prop, which is then taken away (a disc of `color` without the prop)
    wrap = { model = 'p_rs_burger_wrapped', time = 1300, color = { 214, 204, 180 }, radius = 0.062, height = 0.08 },
    -- drinks: a container slides in from the front edge of the drip tray
    cup = { slide = vec3(0.0, -0.16, 0.0), time = 380 },
    -- drinks, ice: the cup glides over to the ice spot in `glide` ms (and back at the end of the station's ice.time),
    -- swinging `pull` metres towards the cook on the way so it passes the cups in between; the first cube leaves
    -- the chute `first` ms after it arrived, then one every `every` ms; `speed` = m/s they leave the chute with,
    -- `spin` = degrees a second they tumble, `bounce` = ms they bounce / bob before they settle
    ice = { glide = 450, pull = 0.085, first = 80, every = 85, speed = 0.25, spin = 420.0, bounce = 380 },
    -- fryer: the basket is lowered / lifted, then drips for `drip` ms
    basket = { time = 520, drip = 1600 },
    -- the overlay's action chips (kitchen/anchors): ms between two checks, metres above the item
    anchors = { interval = 50, lift = 0.04 },
}
