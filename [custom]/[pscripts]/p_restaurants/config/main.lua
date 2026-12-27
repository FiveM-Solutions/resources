Config = {}

-- Language: set once for every pScripts resource in p_bridge/config.lua (Config.Language).
-- A code with no locales/<code>.json falls back to English.
do
    local lang = Bridge and Bridge.Config and Bridge.Config.Language
    lang = type(lang) == 'string' and lang:lower() or 'en'
    if not LoadResourceFile(GetCurrentResourceName(), ('locales/%s.json'):format(lang)) then lang = 'en' end
    Config.Language = lang
end
lib.locale(Config.Language)
AddEventHandler('ox_lib:setLocale', function() lib.locale(Config.Language) end)

-- Prints what the script is doing and enables the p_restaurants/debug test event
Config.Debug = false

Config.Currency = '$'

-- Payments. p_billing is optional:
--   'auto' = through p_billing when it is running (VAT, transaction log in the billing panel),
--            otherwise the money is taken here and put on the job's society account (p_bridge)
--   false  = never use p_billing
Config.Billing = 'auto'

-- how far away a screen still shows its live page, and how many pages run at once
Config.Screens = {
    distance = 15.0,
    max = 8,
    -- the pages are dimmed at night so they don't bloom (0-255)
    brightness = { day = 215, night = 150 },
    -- from `from` metres on a page is softened like the game softens what is out of focus: `start` screen pixels
    -- of blur there, `per` more each metre, at most `max` (false = always sharp)
    soften = { from = 5.0, start = 0.3, per = 0.25, max = 2.0 },
}

-- how close a player has to stand: customer at a kiosk / the pickup point, employee at the
-- kitchen screen, a cooking station, the pass (where orders are packed) and the storage
Config.Ranges = { kiosk = 1.6, pickup = 2.0, kitchen = 3.5, station = 1.8, pass = 2.0, storage = 2.0 }

-- Quality (0-100) of everything that is cooked. It is kept in the item's metadata, follows the
-- ingredient into the dish and the dish into the order.
Config.Quality = {
    -- first tier whose `min` is reached; `key` picks the text rs_tier_<key>
    tiers = {
        { min = 90, key = 'perfect' },
        { min = 70, key = 'good' },
        { min = 45, key = 'ok' },
        { min = 0, key = 'poor' },
    },
    -- quality of what the kitchen hands out by itself (autoServe, menu lines without cooking)
    auto = 60,
}

-- Part of an order's total paid to the employee who packed it, by the order's average quality.
-- The money comes from the restaurant's society account (false = no bonus).
Config.Bonus = { perfect = 0.10, good = 0.05 }

-- What comes off a station when it goes wrong (false = nothing is handed out)
Config.Failed = {
    burnt = 'burnt_food', -- left on the grill / in the fryer for too long
    mess = 'food_mess',   -- a stack on the board that matches no recipe
}

-- Supplies: ingredients ordered in the boss menu (Supplies tab), paid from the society account. Who may order
-- and set up auto order: Config.Manager.permissions (config/manager.lua). Each order waits `time` seconds at the
-- supplier, then:
--   delivery: a courier carries it into the restaurant's storage stash (its `supplies.courier` point on the
--             restaurant: where he comes from; without one it simply lands in the storage)
--   pickup:   it waits at the supplier's pickup point below until an employee collects it into their pockets
--             (cheaper; what does not fit stays there for the next trip)
-- What a restaurant can order: every item below that its stations, recipes or menu use, or its own list
-- (`supplies = { items = { 'burger_bun', ... } }` on its entry in config/restaurants.lua).
Config.Supply = {
    maxPerOrder = 50,   -- of one item in one order
    maxLines = 40,      -- different items in one order
    -- an order placed within this many seconds of another one (same restaurant, same way) travels with it
    mergeWindow = 120,
    -- "Add low stock" fills every item that is at or below Config.Manager.lowStock up to this many
    restockTo = 20,
    -- items that last long (a bottle of sauce, a jug of oil, a meat cone): their own restock level. They count as
    -- running low at half of it
    restock = {
        fryer_oil = 2, kebab_meat = 2,
        burger_sauce = 2, mustard = 2, ketchup = 2, pizza_sauce = 2, soy_sauce = 2, garlic_sauce = 2,
        chocolate_sauce = 2, caramel_sauce = 2, strawberry_sauce = 2, sprinkles = 2,
    },
    history = 40,       -- orders listed in the boss menu
    keepDays = 30,      -- finished orders and money history are kept this long (days)

    delivery = {
        enabled = true,
        fee = 150,       -- added to every delivered order
        time = 300,      -- seconds until the courier sets off
        discount = 0.0,  -- part of the goods' price taken off (0.1 = 10 %)
        courier = true,  -- a courier walks a crate in from the restaurant's `supplies.courier` point
        walk = 25000,    -- ms he takes before the stock lands in the storage
    },
    pickup = {
        enabled = true,
        fee = 0,
        time = 180,
        discount = 0.1,
        label = 'Davis Wholesale',
        coords = vec4(-48.52, -1757.51, 29.42, 50.0), -- where the order is collected: change it to your own depot
        radius = 2.5,
        crates = 'prop_boxpile_07d', -- stands there while something waits (false = nothing)
        blip = { sprite = 478, color = 2, scale = 0.8 }, -- shown to the staff while something waits (false = none)
    },
    -- Auto order (boss menu, Supplies, Auto order): per item a minimum and a target; below the minimum (counting
    -- what is already ordered) the system orders up to the target, within a daily budget
    auto = {
        enabled = true,
        interval = 60,    -- seconds between the checks
        budget = 2000,    -- daily budget of a restaurant that has not set one
        maxBudget = 100000,
    },
    prices = {
        burger_bun = 3, raw_patty = 6, raw_bacon = 5, raw_chicken_fillet = 7, cheese_slice = 2,
        lettuce_head = 4, tomato = 2, onion = 2, pickle_slice = 1, burger_sauce = 25,
        frozen_fries = 3, paper_cup = 1,
        -- espresso and shake machine
        coffee_cup = 1, milk = 3, shake_cup = 1, wafer_cone = 1,
        -- pizza
        pizza_dough = 5, pizza_sauce = 25, grated_cheese = 3, pepperoni_stick = 12, pizza_box = 2,
        -- wok
        noodles = 3, wok_vegetables = 4, chicken_strips = 6, soy_sauce = 25, noodle_box = 1,
        spaghetti = 3, pasta_sauce = 4, pasta_plate = 1,
        -- fryer and grill extras
        frozen_nuggets = 4, frozen_onion_rings = 3, frozen_mozza_sticks = 4, raw_wings = 6, raw_chicken_breast = 7, veggie_patty = 5,
        -- griddle (breakfast)
        egg = 1, pancake_batter = 3, frozen_hash_brown = 2, raw_sausage_patty = 4, english_muffin = 2,
        -- hot dog roller
        raw_sausage = 3, hotdog_bun = 2, mustard = 20, ketchup = 20,
        -- panini press
        sandwich_bread = 2, ham_slice = 3, mozzarella = 3,
        -- taco line
        tortilla = 1, taco_meat = 4, rice = 1, beans = 1, salsa = 2, sour_cream = 2, jalapenos = 1, cheese_sauce = 3, tortilla_chips = 2,
        -- kebab grill (one cone gives about 15 servings)
        kebab_meat = 60, pita = 2, garlic_sauce = 20,
        -- donut fryer
        donut_dough = 2, glaze = 1, chocolate_dip = 2, sprinkles = 15,
        -- blender
        strawberry = 2, banana = 1, mango = 3, berries = 3, yogurt = 2, smoothie_cup = 1,
        -- topping bar (the soft serve comes from the shake machine in a sundae cup)
        sundae_cup = 1, chocolate_sauce = 25, caramel_sauce = 25, strawberry_sauce = 25, cookie_crumbs = 2, candy_bits = 2, nuts = 2,
        -- one jug changes the oil of one fryer
        fryer_oil = 60,
    },
}

-- ===== front of house: cash register, drive-thru, carried orders, deals =====

-- how close: employee at a register, the customer who is asked to pay (measured from the register),
-- a car at the drive-thru post and at the pickup window, a carried order at a counter slot,
-- the customer an order is handed to
Config.FrontRanges = { register = 2.0, customer = 3.0, drivePost = 5.0, driveWindow = 5.0, slot = 2.0, handover = 3.0 }

-- Cash register: seconds the customer has to accept the bill before it is withdrawn
Config.Register = { payTimeout = 40 }

-- Sitting on a seat (r.seats): the pose, played where the seat point is (the creator's preview ped uses the very
-- same, so a player sits exactly where the preview sat). z = how far the ped is set over the point.
Config.Seat = { dict = 'timetable@ron@ig_5_p3', clip = 'ig_5_p3_base', z = 0.08 }

-- Pager: a player who orders at a kiosk or the register gets a pager item (modules/pager). It buzzes when the
-- order is ready (sound, notification, again every `repeatEvery` seconds up to `repeats` times while it waits)
-- and goes back by itself when the order is handed out or cancelled. Used, it says how far the order is.
Config.Pager = {
    enabled = true,
    item = 'restaurant_pager',
    -- the ways of ordering that hand one out (drive-thru and delivery customers don't wait inside)
    channels = { kiosk = true, register = true },
    repeatEvery = 45,
    repeats = 3,
}

-- Screen corners of the register and drive-thru props, in prop space (TL, TR, BL, BR seen from the front).
-- Measured on the finished p_rs_register and p_rs_drive_speaker models, then moved 5 mm off the glass
-- towards the viewer: a page drawn exactly on the model's screen flickers (both surfaces fight for the pixel).
Config.ScreenQuads = {
    -- p_rs_register: 30 x 20 cm, tilted back 20 degrees, facing -Y, centre guessed at y = -0.06, z = 0.30
    register = { vec3(-0.15, 0.1095, 0.4011), vec3(0.15, 0.1095, 0.4011), vec3(-0.15, 0.0411, 0.2132), vec3(0.15, 0.0411, 0.2132) },
    -- p_rs_drive_speaker: 32 x 18 cm, upright on the front (-Y) of the box, centre guessed at z = 1.67
    drive = { vec3(-0.16, -0.118, 1.77), vec3(0.16, -0.118, 1.77), vec3(-0.16, -0.118, 1.59), vec3(0.16, -0.118, 1.59) },
}

-- A packed order is carried by hand. tray = eat-in, bag = take-away and drive-thru.
--   model / alt: the prop, and a stock prop used while `model` is not streamed
--   anim: played on the upper body while carrying (false = none)
--   bone, pos, rot: what the prop is attached to (a ped bone id; 0 = the ped itself, pos = right, forward, up)
--                   and where it sits (PLACEHOLDERS: tune them in game)
--   restrict = true: no sprinting, jumping, fighting or getting into a car while carrying it
--   height: how far above a counter slot the order number is drawn
Config.Carry = {
    tray = {
        model = 'p_rs_tray', alt = 'prop_food_bs_tray_01',
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle' },
        -- PH_R_Hand (28422) in the box-carry pose: flat between both hands, long side across the body.
        -- Tune live in developer mode: /rscarry tray x y z rx ry rz
        bone = 28422, pos = vec3(0.0, -0.1, -0.17), rot = vec3(20.0, 0.0, 90.0),
        restrict = true, height = 0.25,
    },
    bag = {
        model = 'p_rs_bag', alt = 'prop_paper_bag_01',
        anim = false,
        bone = 57005, pos = vec3(0.32, -0.02, -0.04), rot = vec3(0.0, -90.0, 0.0),
        restrict = false, height = 0.45,
    },
    -- from how far the order number above a counter slot is drawn
    textDistance = 8.0,
}

Config.Deals = {
    -- seconds between two checks of the happy hours
    interval = 20,
    -- In-game clock for happy hours with clock = 'game' (server side). Return hour, minute from your
    -- time sync script. Without a trusted export, use the server's local time for pricing.
    -- example for a sync script with an export: function() return exports['your_weathersync']:getTime() end
    gameClock = nil,
}

--- Amount with the currency sign and thousands separators: 12500 -> $12,500
function FormatMoney(amount)
    local text = tostring(math.floor(tonumber(amount) or 0))
    local formatted, count = text, 0
    repeat
        formatted, count = formatted:gsub('^(-?%d+)(%d%d%d)', '%1,%2')
    until count == 0
    return Config.Currency .. formatted
end

--- Text key of the tier a quality falls in: 93 -> 'perfect'
function QualityTier(quality)
    quality = tonumber(quality) or 0
    for _, tier in ipairs(Config.Quality.tiers) do
        if quality >= tier.min then return tier.key end
    end
    return 'poor'
end
