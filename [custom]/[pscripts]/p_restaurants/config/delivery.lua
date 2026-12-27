-- Delivery. A player orders with /restaurantdelivery (or from a phone app: see INSTALL/README.md) to
-- where they stand, pays up front, the kitchen cooks and packs the order like any other, and an employee
-- takes it at the pass as a delivery: a bag on the back, a route to the address, payment on handover.
-- A restaurant delivers when it has a `pass`; `delivery = false` on its entry in config/restaurants.lua
-- turns it off for that one, `delivery = { fee = 40 }` gives it its own fee.
Config.Delivery = {
    enabled = true,

    -- opens the ordering screen (false = no command, only the export)
    command = 'restaurantdelivery',

    -- what the customer pays on top of the food: `fee` plus `feePerKm` for every started kilometre
    -- between the restaurant and the address (straight line)
    fee = 30,
    feePerKm = 15,
    -- how far from the restaurant an address may be (metres)
    minDistance = 40.0,
    maxDistance = 5000.0,

    -- employees that have to be online for the restaurant to take delivery orders
    minStaff = 1,

    -- tip buttons on the ordering screen (percent of the food) and the highest tip taken
    tips = { 0, 10, 15, 20 },
    maxTip = 500,

    -- What the driver is paid on handover, from the restaurant's society account:
    -- parts of the delivery fee, of the tip and of the food's price (1.0 = all of it)
    driver = { fee = 1.0, tip = 1.0, order = 0.0 },
    -- cook XP for a delivery (modules/progress; 0 = none)
    xp = 20,

    -- how close driver and customer stand for the handover (metres)
    handover = 3.0,
    -- The customer is not there: standing within `range` of the address for `wait` seconds lets the
    -- driver leave the order at the marked point. It stays there for `keep` seconds for the customer
    -- to pick up. A customer within `near` metres of the address has to be handed the order instead.
    drop = { range = 6.0, wait = 60, keep = 600, near = 15.0 },

    -- a delivery the kitchen has not packed this many minutes after it was ordered is called off, and so
    -- is one that has not arrived this many minutes after a driver took it
    kitchenMinutes = 45,
    maxMinutes = 30,
    -- a delivery that is called off (never cooked, never picked up, too late) is paid back to the
    -- customer from the society account when they are online
    refund = true,

    -- The bag on the driver's back. alt = stock prop used while `model` is not streamed.
    -- bone / pos / rot: where it is attached (PLACEHOLDERS for p_rs_delivery_bag: tune them in game)
    bag = {
        model = 'p_rs_delivery_bag', bone = 24818, pos = vec3(-0.22, -0.30, 0.0), rot = vec3(0.0, 90.0, 180.0),
        alt = { model = 'p_michael_backpack_s', bone = 24818, pos = vec3(0.07, -0.11, -0.05), rot = vec3(0.0, 90.0, 175.0) },
    },
    -- the order left at the door, and the driver's blip
    parcel = 'prop_paper_bag_01',
    blip = { sprite = 1, colour = 5, scale = 0.9 },
    -- played by the driver (and the NPC customer) on handover
    giveAnim = { dict = 'mp_common', clip = 'givetake1_a', npcClip = 'givetake1_b', time = 1600 },

    -- NPC deliveries: while employees are online and no player waits for a delivery, the restaurant
    -- sometimes gets an order to one of `addresses`. The driver hands it to a ped at the door.
    npc = {
        enabled = false,
        -- minutes between two tries, and the chance that a try becomes an order
        interval = { 8, 15 },
        chance = 0.7,
        -- open NPC deliveries per restaurant
        maxOpen = 1,
        -- orders only come in while an employee works at the restaurant (on duty, within this many metres) or
        -- is out on one of its deliveries
        staffRange = 150.0,
        -- different dishes in one order (each once or twice)
        lines = { 1, 3 },
        -- tip in percent of the food, given for a good and quick delivery
        tip = { 0, 15 },
        -- minutes after ordering before the customer gives up: the order is called off, the society
        -- pays it back and the restaurant may get a bad rating
        patience = 25,
        -- chance that the customer rates the restaurant
        rates = 0.6,
        peds = { 'a_m_y_hipster_01', 'a_f_y_hipster_02', 'a_m_m_bevhills_01', 'a_f_m_bevhills_01', 'a_m_y_business_01', 'a_f_y_business_01' },
        -- chance that a dish comes with a special request ("no pickles", an allergy: Config.Requests in config/kitchen.lua).
        -- Delivered wrong, the customer gets that part of the money back and rates one star.
        requests = { chance = 0.25 },

        -- Missions: every NPC order may become one of these instead of an ordinary order (chances add up, the rest
        -- stays ordinary).
        -- Rush: the customer wants it fast. The deadline is `base` seconds plus the drive (distance / `speed` m/s);
        -- the food cools on the way (quality - `cool` points a minute, x `bagFactor` with a `bagItem` in the
        -- courier's inventory), and on time it pays a tip of `tip` % of the food, scaled by the quality it arrives in.
        rush = { chance = 0.15, base = 90, speed = 14.0, tip = 40, cool = 3.0, bagItem = 'thermal_bag', bagFactor = 0.35 },
        -- Catering: an office orders `items` dishes (`lines` different ones). It takes `minutes` before they give up,
        -- the delivery fee is x `fee`, and the courier carries one bag per `bagSize` dishes (a van helps: `vehicle`
        -- is only a hint shown to the courier).
        catering = {
            chance = 0.1, items = { 10, 20 }, lines = { 3, 5 }, minutes = 45, fee = 2.5, bagSize = 6, vehicle = 'speedo',
            names = { 'Lifeinvader', 'Maze Bank', 'Weazel News', 'FIB Building', 'Bean Machine HQ', 'Vanilla Unicorn' },
        },
        -- Route: `stops` orders for different addresses that one courier takes at once and drives in order (nearest
        -- first). All of them delivered without a failure pays `bonus` on top.
        route = { chance = 0.15, stops = { 3, 4 }, bonus = 150 },

        -- waiting at the door
        scenario = 'WORLD_HUMAN_STAND_IMPATIENT',
        -- Doors (position of the ped + the way it looks). EXAMPLES around Los Santos: stand on each with
        -- /setup prop or your coords tool and correct them before turning NPC deliveries on.
        addresses = {
            vec4(-14.3, -1441.9, 31.1, 180.0),     -- Forum Drive, Strawberry
            vec4(1274.9, -1721.7, 54.7, 25.0),     -- Amarillo Vista, El Burro Heights
            vec4(-1150.7, -1520.7, 10.6, 35.0),    -- Magellan Avenue, Vespucci Beach
            vec4(-816.6, 178.1, 72.2, 110.0),      -- Portola Drive, Rockford Hills
            vec4(-773.9, 312.2, 85.7, 180.0),      -- Eclipse Towers
            vec4(-47.3, -585.9, 37.9, 70.0),       -- Integrity Way
            vec4(-1447.3, -537.8, 34.7, 215.0),    -- Del Perro Heights
            vec4(-914.4, -455.1, 39.6, 115.0),     -- Weazel Plaza
        },
    },
}
