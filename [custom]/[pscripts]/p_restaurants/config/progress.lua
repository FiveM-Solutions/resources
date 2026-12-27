-- Cook levels. Every employee earns XP for the job of the restaurant they work in; the level is kept
-- per character and job in the database (p_restaurants_progress) and decides a few small perks.
-- Everything here is decided on the server: a client only shows its own level.
Config.Progress = {
    enabled = true,

    -- XP for what an employee does
    xp = {
        -- one product off a station, weighted by its quality:
        -- `cooked` x (`qualityFloor` at quality 0 ... 1.0 at quality 100)
        cooked = 10,
        qualityFloor = 0.3,
        -- some things are quicker than others: [item] = multiplier of `cooked` (not listed = 1.0)
        items = {
            tomato_slice = 0.15, onion_slice = 0.15, lettuce_leaf = 0.1, pepperoni = 0.15,
            cup_cola = 0.5, cup_sprunk = 0.5, cup_orange = 0.5, cup_cola_light = 0.5, espresso = 0.6, latte = 0.8,
            double_burger = 1.5, pizza_margherita = 1.4, pizza_pepperoni = 1.5,
            noodle_box_chicken = 1.5, noodle_box_veg = 1.4,
            -- off the fryer / griddle / roller first, then packed or built: both count, the packing little
            nuggets = 0.8, onion_rings = 0.7, mozza_sticks = 0.7, wings = 0.9, grilled_chicken_breast = 0.8, grilled_veggie_patty = 0.7,
            fried_egg = 0.6, pancakes = 0.6, hash_brown = 0.6, sausage_patty = 0.6, roasted_sausage = 0.6,
            raw_panini_ham = 0.8, raw_panini_caprese = 0.8,
            nugget_box = 0.3, onion_ring_cup = 0.3, mozza_cup = 0.3, wings_cup = 0.3, hash_brown_bag = 0.3,
            chicken_burger_grilled = 1.1, veggie_burger = 1.1, breakfast_muffin = 1.3, pancake_plate = 1.2, hotdog = 1.2,
            panini_ham = 1.0, panini_caprese = 1.0,
            -- expansion 2: the step before (a warm tortilla, a serving off the spit, a plain donut, the soft serve) counts little
            warm_tortilla = 0.3, kebab_shavings = 0.5, donut_plain = 0.5, soft_serve_cup = 0.4,
            taco = 1.1, burrito = 1.4, nachos = 0.9, kebab_wrap = 1.3,
            donut_glazed = 0.9, donut_chocolate = 0.9, donut_sprinkles = 1.0,
            smoothie_strawberry = 1.0, smoothie_mango = 1.0, smoothie_berry = 1.0,
            sundae_chocolate = 0.8, sundae_caramel = 0.8, sundae_strawberry = 0.8, swirl_cookie = 1.0, swirl_candy = 1.0,
        },
        packed = 15,        -- an order packed at the pass (or marked ready on the kitchen screen)
        washed = 6,         -- a plate washed at the sink
        wiped = 4,          -- a station wiped down
        fire = -60,         -- a station you left burning caught fire
        extinguished = 20,  -- you put a fire out
    },

    -- Levels, lowest first. `xp` = total XP the level starts at; the title is the text
    -- rs_level_<title> (locales). Add or remove levels freely: the first one has to start at 0.
    levels = {
        { xp = 0, title = 'trainee' },
        { xp = 150, title = 'dishwasher' },
        { xp = 450, title = 'kitchen_hand' },
        { xp = 1000, title = 'line_cook' },
        { xp = 2000, title = 'cook' },
        { xp = 3600, title = 'senior_cook' },
        { xp = 6000, title = 'sous_chef' },
        { xp = 10000, title = 'head_chef' },
    },

    -- Perks: [name] = { [level] = value }. A cook has the value of the highest level reached that
    -- lists one, else `default`. Read on the server with Progress.perk(source, restaurantId, name).
    perks = {
        -- heat stations (grill, fryer, oven, wok): the green "perfect" part of the bar is this much
        -- wider (1.0 = as in config/kitchen.lua; it never reaches the burnt end)
        perfectWindow = { default = 1.0, [3] = 1.1, [5] = 1.2, [7] = 1.3, [8] = 1.4 },
        -- quality points added to everything the cook hands out (never above 100, burnt stays burnt)
        qualityBonus = { default = 0, [2] = 1, [4] = 2, [6] = 3, [8] = 5 },
    },

    -- Gates: the level a cook needs. Checked on the server with Progress.allowed(source, restaurantId, kind, key).
    --   station = [station type (Config.Stations)]   recipe = [the item that is handed out]
    -- Empty tables = everyone may do everything.
    gates = {
        station = { wok = 3, pizza_oven = 2 },
        recipe = { double_burger = 2 },
    },

    -- job grades from this one up are never held back by a gate (false = levels count for everyone)
    gateFreeGrade = false,

    -- Staff ranking: a tab of the manager panel, and on its own with this command (false = no command)
    command = 'staffrank',
    rankingSize = 15,   -- rows shown

    -- seconds between two writes of changed XP to the database (also written when a player leaves)
    saveInterval = 60,
}
