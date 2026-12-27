-- ===== developer mode ========================================================
--
--      TURN THIS OFF ON A LIVE SERVER
--
-- For building and testing a restaurant. A developer switches it on for themselves only with
-- /rsdev (toggle), /rsdev on or /rsdev off. While it is on, for that player:
--   - stations use no ingredients, containers, boxes or oil jugs (the tray shows everything, endless)
--   - no job, grade, cook level or station gate: any restaurant's kitchen, sink and storage
--   - supplies are free, a wiped station can be wiped again at once
--   - a burning station is put out at once (target option or one burst of the extinguisher)
--   - /rsdev order <restaurant id> [menu id] [qty]  an order on the kitchen screen without paying
--   - /rsdev give <item> [count]                    items (ingredients get a fresh best-before date)
--   - /rsdev lab                                    one of every station type around you, to try every recipe
--                                                   (the layout: Config.DevMode.lab below; gone after a restart)
-- Distances and the anti-spam limits stay. Nothing of it is saved: it ends with a restart.
Config.DevMode = {
    enabled = false, -- TURN THIS OFF ON A LIVE SERVER
    command = 'rsdev',
    -- framework groups allowed to use it (p_bridge's permission check, any framework p_bridge supports)
    groups = { admin = true, superadmin = true, owner = true, god = true },
    -- or this ace: add_ace group.admin p_restaurants.dev allow  (false = groups only)
    ace = 'p_restaurants.dev',
}

-- /rsdev lab: one of every station type, built around the developer where they stand (until the resource restarts).
-- The layout is the test kitchen's: `ref` is where the cooks of the first row stand, those cooks look at `heading`,
-- `ground` is the floor under it all. Every station is moved and turned so that the developer stands at `ref`, looking
-- the way the first row's cooks look; the other rows are behind them. Ingredients: dev mode needs none.
local tableModel, top = 'prop_table_03', 30.53
Config.DevMode.lab = {
    ref = vec3(198.4, -932.0, 30.09), heading = 140.0, ground = 30.09,
    stations = {
        -- the first row (the cooks look at heading 140)
        { id = 'grill_1', type = 'grill', coords = vec4(198.0, -932.5, top + 0.20, 140.0),
            props = { { model = 'p_rs_grill' }, { model = tableModel, offset = vec3(0.0, 0.0, -0.64) } } },
        { id = 'fryer_1', type = 'fryer', coords = vec4(196.928, -931.6, top + 0.30, 140.0),
            props = { { model = 'p_rs_fryer' }, { model = tableModel, offset = vec3(0.5, 0.0, -0.74) } } },
        { id = 'cutting_1', type = 'cutting', coords = vec4(196.2, -930.989, top + 0.015, 140.0), props = true },
        { id = 'drinks_1', type = 'drinks', coords = vec4(199.896, -933.896, top + 0.03, 140.0), drinks = { 'cola', 'sprunk', 'orange' },
            props = { { model = 'p_rs_soda_fountain' }, { model = tableModel, offset = vec3(0.45, 0.15, -0.47) } } },
        { id = 'board_1', type = 'board', coords = vec4(199.149, -933.465, top + 0.03, 140.0), props = true },
        -- the second row, 2.6 m behind the first row's cooks, looking the other way
        { id = 'coffee_1', type = 'coffee', coords = vec4(197.525, -928.71, top + 0.03, 320.0),
            props = { { model = 'p_rs_coffee_machine' }, { model = tableModel, offset = vec3(0.5, 0.1, -0.47) } } },
        { id = 'shake_1', type = 'shake', coords = vec4(198.291, -929.353, top + 0.03, 320.0), props = { { model = 'p_rs_shake_machine' } } },
        { id = 'oven_1', type = 'pizza_oven', coords = vec4(199.134, -930.06, top + 0.10, 320.0),
            props = { { model = 'p_rs_pizza_oven' }, { model = tableModel, offset = vec3(0.55, 0.1, -0.54) } } },
        { id = 'wok_1', type = 'wok', coords = vec4(199.976, -930.767, top + 0.22, 320.0), props = { { model = 'p_rs_wok_burner' } } },
        -- the third row
        { id = 'griddle_1', type = 'griddle', coords = vec4(199.428, -926.91, top + 0.17, 320.0),
            props = { { model = 'p_rs_griddle' }, { model = tableModel, offset = vec3(0.0, 0.1, -0.61) } } },
        { id = 'hotdog_1', type = 'hotdog', coords = vec4(200.232, -927.585, top + 0.17, 320.0),
            props = { { model = 'p_rs_hotdog_roller' }, { model = tableModel, offset = vec3(0.5, 0.1, -0.61) } } },
        { id = 'press_1', type = 'press', coords = vec4(200.921, -928.163, top + 0.098, 320.0), props = { { model = 'p_rs_panini_press' } } },
        -- the fourth row
        { id = 'taco_1', type = 'taco', coords = vec4(200.448, -924.372, top + 0.270, 320.0),
            props = { { model = 'p_rs_taco_station' }, { model = tableModel, offset = vec3(-0.05, 0.1, -0.71) } } },
        { id = 'kebab_1', type = 'kebab', coords = vec4(201.444, -925.208, top + 0.100, 320.0),
            props = { { model = 'p_rs_kebab_grill' }, { model = tableModel, offset = vec3(0.55, 0.1, -0.54) } } },
        { id = 'donut_1', type = 'donut', coords = vec4(202.133, -925.786, top + 0.225, 320.0), props = { { model = 'p_rs_donut_fryer' } } },
        { id = 'blender_1', type = 'blender', coords = vec4(202.938, -926.461, top + 0.048, 320.0),
            props = { { model = 'p_rs_blender_station' }, { model = tableModel, offset = vec3(0.55, 0.1, -0.488) } } },
        { id = 'sundae_1', type = 'sundae', coords = vec4(203.589, -927.007, top + 0.055, 320.0), props = { { model = 'p_rs_topping_bar' } } },
    },
}
