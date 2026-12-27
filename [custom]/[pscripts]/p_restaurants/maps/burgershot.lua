-- Burger Shot (maps/burgershot.lua), made with /restaurantcreator. The file name is the restaurant's id: list it in
-- Config.Maps (config/restaurants.lua) to load it. Field reference: the comments at the top of config/restaurants.lua.
return {
    label = 'Burger Shot',
    -- job that runs it; the money goes to its society account
    job = 'burgershot',
    -- colours of the kiosk, register, drive-thru and board pages (light colours a little grey: pure white glows in game)
    theme = {
        primary = '#c8352a',
        onPrimary = '#ece6dc',
        secondary = '#e2b630',
        onSecondary = '#3a1410',
        background = '#e2dfd9',
        surface = '#ece9e4',
        text = '#25221f',
        muted = '#736d66',
        radius = 16,
        logo = false,
    },
    -- what the kiosk accepts: card = bank, cash = pocket
    methods = { card = true, cash = true },
    promo = { item = 'double_burger', text = 'Burger + fries + drink', title = 'Bleeder Meal' },
    -- tabs on the kiosk
    categories = {
        { id = 'burgers', label = 'Burgers' },
        { id = 'sides', label = 'Sides' },
        { id = 'breakfast', label = 'Breakfast' },
        { id = 'drinks', label = 'Drinks' },
        { id = 'sweets', label = 'Shakes & ice' },
    },
    -- what can be ordered; item = the inventory item the customer gets
    menu = {
        { id = 'classic', label = 'Classic Burger', price = 38, category = 'burgers', description = 'Beef, lettuce, tomato', item = 'classic_burger' },
        { id = 'cheese', label = 'Cheeseburger', price = 40, category = 'burgers', description = 'Beef, cheese, pickles, onion', item = 'cheese_burger' },
        { id = 'double', label = 'The Bleeder', price = 58, category = 'burgers', description = 'Double beef, double cheese, bacon', item = 'double_burger' },
        { id = 'chicken', label = 'Chicken Burger', price = 40, category = 'burgers', description = 'Crispy chicken, salad', item = 'chicken_burger' },
        { id = 'chicken_grilled', label = 'Grilled Chicken Burger', price = 42, category = 'burgers', description = 'Grilled chicken breast, lettuce, tomato', item = 'chicken_burger_grilled' },
        { id = 'veggie', label = 'Veggie Burger', price = 38, category = 'burgers', description = 'Veggie patty, lettuce, tomato, onion', item = 'veggie_burger' },
        { id = 'fries', label = 'Fries', price = 15, category = 'sides', item = 'portion_fries' },
        { id = 'nuggets', label = 'Nuggets (6)', price = 18, category = 'sides', item = 'nugget_box' },
        { id = 'onion_rings', label = 'Onion Rings', price = 14, category = 'sides', item = 'onion_ring_cup' },
        { id = 'mozza_sticks', label = 'Mozzarella Sticks', price = 16, category = 'sides', item = 'mozza_cup' },
        { id = 'wings', label = 'Chicken Wings', price = 22, category = 'sides', item = 'wings_cup' },
        { id = 'breakfast_muffin', label = 'Breakfast Muffin', price = 26, category = 'breakfast', description = 'Sausage, egg, cheese', item = 'breakfast_muffin' },
        { id = 'pancakes', label = 'Pancakes', price = 24, category = 'breakfast', description = 'Three pancakes with syrup', item = 'pancake_plate' },
        { id = 'hash_brown', label = 'Hash Brown', price = 8, category = 'breakfast', item = 'hash_brown_bag' },
        { id = 'cola', label = 'eCola', price = 10, category = 'drinks', item = 'cup_cola' },
        { id = 'cola_light', label = 'eCola Light', price = 10, category = 'drinks', item = 'cup_cola_light' },
        { id = 'sprunk', label = 'Sprunk', price = 10, category = 'drinks', item = 'cup_sprunk' },
        { id = 'orange', label = 'Orang-O-Tang', price = 10, category = 'drinks', item = 'cup_orange' },
        { id = 'shake_vanilla', label = 'Vanilla Shake', price = 16, category = 'sweets', item = 'shake_vanilla' },
        { id = 'shake_strawberry', label = 'Strawberry Shake', price = 16, category = 'sweets', item = 'shake_strawberry' },
        { id = 'cone_vanilla', label = 'Vanilla Cone', price = 9, category = 'sweets', item = 'icecream_vanilla' },
        { id = 'cone_strawberry', label = 'Strawberry Cone', price = 9, category = 'sweets', item = 'icecream_strawberry' },
    },
    -- true = employees cook and pack every order; false = items are handed out as on a plain kiosk
    cooking = true,
    -- with cooking: orders placed while no employee is on duty are made by the kitchen itself
    autoServe = true,
    -- kiosk props: floor position + the heading the screen faces
    kiosks = { vec4(-1721.32, -725.025, 9.309, 142.0), vec4(-1722.302, -724.144, 9.309, 140.0) },
    -- kitchen screens: wall point at the screen centre + the heading it faces
    kitchen = { vec4(-1732.646, -730.641, 11.31, 320.0), vec4(-1728.378, -726.282, 10.782, 129.8) },
    -- order number screens for the customers: wall point at the screen centre + the heading it faces
    boards = { vec4(-1727.93, -725.822, 11.8825, 320.0) },
    -- where customers collect a ready order (false = handed over by an employee)
    pickup = vec3(-1725.76, -728.704, 10.48), -- self-service collection at counter 1
    -- where employees pack orders
    pass = vec3(-1727.33, -727.883, 10.6),
    -- ingredient storage (a fridge) and supply orders
    storage = { coords = vec3(-1728.224, -731.702, 10.4), slots = 60, weight = 200000 },
    -- supply deliveries: where the courier appears
    supplies = { courier = vec4(-1732.786, -728.396, 10.31, 230.0) },
    -- the tips jar on the counter (its bottom, facing the customer)
    tipJar = vec4(-1727.84, -726.41, 10.483, 140.0),
    -- the punch clock on the wall (shifts)
    clock = vec4(-1731.3, -731.74, 11.35, 140.0),
    -- cooking stations: origin of the station prop (the centre of its work surface) + the heading the cook looks at
    stations = {
        {
            id = 'grill_1',
            type = 'grill',
            coords = vec4(-1733.756, -729.148, 10.28, 140.0),
            slots = { vec3(-0.63, 0.02, 0.0), vec3(-0.22, 0.02, 0.0), vec3(0.18, 0.02, 0.0), vec3(0.59, 0.02, 0.0) },
        },
        {
            id = 'fryer_1',
            type = 'fryer',
            coords = vec4(-1732.101, -730.707, 10.21, 140.0),
            cam = { pos = vec3(0.0, -0.64, 0.6), look = vec3(0.0, -0.08, 0.0), fov = 55 },
            itemOffset = vec3(0.0, 0.0, -0.03),
            oilBucket = vec3(-0.66, -0.05, 0.0),
            slotProp = false,
            slots = { vec3(-0.24, -0.1, 0.0), vec3(0.24, -0.1, 0.0) },
            vat = vec2(0.28, 0.5),
        },
        {
            id = 'fryer_2',
            type = 'fryer',
            coords = vec4(-1732.806, -730.115, 10.21, 140.0),
            cam = { pos = vec3(0.0, -0.64, 0.6), look = vec3(0.0, -0.08, 0.0), fov = 55 },
            itemOffset = vec3(0.0, 0.0, -0.03),
            oilBucket = vec3(-1.58, -0.05, 0.0),
            slotProp = false,
            slots = { vec3(-0.24, -0.1, 0.0), vec3(0.24, -0.1, 0.0) },
            vat = vec2(0.28, 0.5),
        },
        {
            id = 'griddle_1',
            type = 'griddle',
            coords = vec4(-1730.989, -731.575, 10.22, 140.0),
            cam = { pos = vec3(0.05, -0.68, 0.62), look = vec3(0.05, 0.03, 0.0), fov = 55 },
            slots = {
                vec3(-0.4, 0.14, 0.0),
                vec3(0.05, 0.14, 0.0),
                vec3(0.5, 0.14, 0.0),
                vec3(-0.4, -0.08, 0.0),
                vec3(0.05, -0.08, 0.0),
                vec3(0.5, -0.08, 0.0),
            },
        },
        { id = 'cutting_1', type = 'cutting', coords = vec4(-1731.309, -727.964, 10.23, 320.0) },
        { id = 'board_1', type = 'board', coords = vec4(-1730.596, -728.563, 10.23, 320.0) },
        -- the drink machines are our props (p_rs_soda_tower, p_rs_slush_machine) side by side on the back counter
        -- (top at z 10.22): every prop's origin is the cup spot on its drip tray
        {
            id = 'drinks_1',
            type = 'drinks',
            coords = vec4(-1726.389, -730.638, 10.26, 140.0),
            props = { { model = 'p_rs_soda_tower' } },
            drinks = { 'cola', 'sprunk', 'orange', 'cola_light' },
            cam = { pos = vec3(0.0, -0.55, 0.46), look = vec3(0.0, 0.05, 0.12), fov = 55 },
            ice = { spot = vec3(0.0, 0.0, 0.0), chute = vec3(0.0, 0.0, 0.24) },
            nozzle = vec3(0.0, 0.0, 0.2),
            slots = { vec3(-0.245, 0.0, 0.0), vec3(-0.125, 0.0, 0.0), vec3(0.125, 0.0, 0.0), vec3(0.245, 0.0, 0.0) },
        },
        {
            id = 'drinks_2',
            type = 'drinks',
            coords = vec4(-1725.423, -731.448, 10.26, 140.0),
            props = { { model = 'p_rs_soda_tower' } },
            drinks = { 'cola', 'sprunk', 'orange', 'cola_light' },
            cam = { pos = vec3(0.0, -0.55, 0.46), look = vec3(0.0, 0.05, 0.12), fov = 55 },
            ice = { spot = vec3(0.0, 0.0, 0.0), chute = vec3(0.0, 0.0, 0.24) },
            nozzle = vec3(0.0, 0.0, 0.2),
            slots = { vec3(-0.245, 0.0, 0.0), vec3(-0.125, 0.0, 0.0), vec3(0.125, 0.0, 0.0), vec3(0.245, 0.0, 0.0) },
        },
        {
            id = 'shake_1',
            type = 'shake',
            coords = vec4(-1725.813, -731.095, 10.26, 140.0),
            props = { { model = 'p_rs_slush_machine' } },
            drinks = { 'strawberry', 'vanilla' },
            cam = { pos = vec3(0.105, -0.55, 0.42), look = vec3(0.105, 0.05, 0.12), fov = 55 },
            nozzle = vec3(0.0, 0.0, 0.2),
            slots = { vec3(0.0, 0.0, 0.0), vec3(0.21, 0.0, 0.0) },
        },
    },
    -- cash registers: the prop + its heading (the screen looks the other way, at the employee)
    registers = { vec4(-1726.3268, -728.1772, 10.7984, 140.0), vec4(-1727.8047, -726.9308, 10.7984, 140.0) },
    ownScreens = {
        boards = { size = vec2(1.04, 0.47) },
        kitchen = { [2] = { size = vec2(0.455, 0.344), tilt = 2.7 } },
        registers = { size = vec2(0.293, 0.197), tilt = 5 },
    },
    -- pickup counter slots: where a packed order is put down
    counter = { vec4(-1725.76, -728.704, 10.48, 320.0), vec4(-1725.998, -728.505, 10.48, 320.0) },
    -- chairs: the point on the seat + the way the sitter looks (a seat belongs to the nearest table)
    seats = { vec4(-1722.304, -728.452, 10.21, 159.7) },
    -- drive-thru: the speaker post, the window where the car stops, the shelf for packed orders and the lane of NPC cars
    drive = {
        post = vec4(-1728.097, -719.929, 9.308, 230.0),
        window = vec3(-1733.437, -724.194, 9.68),
        shelf = { vec4(-1730.953, -725.247, 10.23, 50.0) },
        npc = {
            post = 5,
            window = 6,
            path = {
                vec4(-1677.05, -716.62, 10.49, 66.2),
                vec4(-1692.09, -709.98, 10.51, 64.2),
                vec4(-1704.94, -703.78, 10.36, 90.0),
                vec4(-1716.3, -703.78, 9.62, 139.3),
                vec4(-1729.32, -718.9, 9.12, 142.1),
                vec4(-1733.42, -724.17, 9.18, 142.1),
                vec4(-1737.27, -729.13, 9.28, 97.1),
                vec4(-1742.87, -729.83, 9.51, 115.6),
                vec4(-1746.89, -731.75, 9.17, 75.3),
                vec4(-1754.23, -729.83, 9.22, 58.5),
                vec4(-1761.92, -725.11, 9.21, 54.6),
                vec4(-1780.62, -711.82, 9.41, 54.6),
            },
        },
    },
    -- digital menu boards: a slideshow of the menu with live prices
    menuBoards = {},
    happyHours = {
        { label = 'Lunch deal', clock = 'game', from = '11:00', to = '14:00', percent = 20, categories = { 'burgers' } },
    },
    combos = {
        {
            id = 'bleeder_meal',
            label = 'Bleeder Meal',
            price = 72,
            item = 'double_burger',
            lines = { { id = 'double', qty = 1 }, { id = 'fries', qty = 1 }, { id = 'cola', qty = 1 } },
        },
        {
            id = 'pick_meal',
            label = 'Pick Your Meal',
            price = 64,
            item = 'classic_burger',
            lines = {
                { id = 'classic', qty = 1, choose = { 'classic', 'cheese', 'chicken', 'veggie' } },
                { id = 'fries', qty = 1, choose = { 'fries', 'onion_rings', 'mozza_sticks', 'nuggets' } },
                { id = 'cola', qty = 1, choose = { 'cola', 'cola_light', 'sprunk', 'orange' } },
            },
        },
        {
            id = 'nugget_meal',
            label = 'Nugget Meal',
            price = 40,
            item = 'nugget_box',
            lines = { { id = 'nuggets', qty = 1 }, { id = 'fries', qty = 1 }, { id = 'sprunk', qty = 1 } },
        },
        {
            id = 'breakfast_meal',
            label = 'Breakfast Meal',
            price = 38,
            category = 'breakfast',
            item = 'breakfast_muffin',
            lines = { { id = 'breakfast_muffin', qty = 1 }, { id = 'hash_brown', qty = 1 }, { id = 'orange', qty = 1 } },
        },
        {
            id = 'shake_meal',
            label = 'Shake Combo',
            price = 60,
            item = 'cheese_burger',
            lines = { { id = 'cheese', qty = 1 }, { id = 'onion_rings', qty = 1 }, { id = 'shake_vanilla', qty = 1 } },
        },
    },
    suggest = { 'fries', 'cola', 'shake_vanilla' },
    -- items in one order
    maxItems = 15,
    -- a ready order nobody collects leaves the board after this
    readyMinutes = 20,
}
