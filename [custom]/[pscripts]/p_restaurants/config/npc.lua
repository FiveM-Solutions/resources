-- NPC customers. While employees of a restaurant are online, peds walk in, order (the order shows up in the
-- kitchen like any other and is paid into the society account at the menu price), wait for it, take it when
-- an employee hands it over or puts it on the counter, eat, sometimes leave a rating, and walk out.
-- Off by default: a restaurant gets NPC customers when it has an entry under `restaurants` below with
-- `enabled = true`. The peds are not networked: every player near the restaurant sees them act out what
-- the server decided, so they cost the server nothing but a small table.
Config.Npc = {
    -- seconds between two customers walking in (a random value between the two)
    interval = { 120, 240 },
    -- customers inside at once (a restaurant can not have more than it has waiting spots)
    max = 2,
    -- NPC customers fill in for players, they don't compete with them: while player customers are around, no new
    -- NPC walks in and no NPC car drives up (the ones already there are still served).
    yield = {
        minutes = 10,  -- for this long after a player customer ordered (0 = off)
        open = true,   -- while an order of a player customer is still open
        front = 8.0,   -- while a player who doesn't work there stands this close to where customers order (false = off)
    },
    -- employees that have to be working (on duty, within `staffRange` metres of the restaurant), and no new
    -- customer while this many orders are open. With nobody working there, nothing runs for that restaurant.
    minStaff = 2,
    staffRange = 100.0,
    maxOpenOrders = 6,

    -- different dishes one customer orders (each once or twice)
    lines = { 1, 2 },
    -- chance that a dish comes with a special request ("no pickles", an allergy: Config.Requests in config/kitchen.lua)
    requests = { chance = 0.3 },

    -- A food critic now and then walks in like any customer (the staff are not told). When they leave, their review
    -- (stars from the food's quality, the wait and the restaurant's hygiene grade) is posted and the staff hear of
    -- it; for `hours` (real time) a good review brings customers faster and a bad one keeps them away
    -- (`effect`: walk-in interval x factor per stars, 1-5). At most one visit per restaurant every `cooldown` hours.
    critic = {
        chance = 0.04,
        cooldown = 12,
        hours = 24,
        ped = 'a_m_y_business_03',
        effect = { 1.6, 1.3, 1.0, 0.8, 0.65 },
        -- the order (dishes) the critic always wants a little bigger
        lines = { 2, 3 },
    },
    -- Cars at the drive-thru: a car drives up to the order post, orders, rolls on to the window and waits there
    -- until the packed order is on the window's shelf (no shelf: until it is ready), takes it and drives off.
    -- Waiting longer than `patience` it honks, leaves without it and gets its money back. A restaurant takes part
    -- when its drive-thru has a lane (`drive.npc` in config/restaurants.lua). Cars only come while an employee is on
    -- duty within `staffRange` metres, and only players near the lane see them (local, not networked cars).
    drive = {
        enabled = true,
        interval = { 150, 300 },
        max = 1,
        lines = { 1, 3 },
        orderTime = { 8, 14 },
        patience = 360,
        staffRange = 80.0,
        -- metres per second along the lane
        speed = 4.5,
        models = { 'blista', 'asea', 'premier', 'primo', 'ingot', 'panto', 'issi2', 'rhapsody', 'surge', 'glendale' },
        drivers = { 'a_m_y_hipster_01', 'a_f_y_hipster_02', 'a_m_m_bevhills_01', 'a_f_y_business_01', 'a_m_y_skater_01', 'a_f_y_tourist_01' },
    },
    -- chance that a customer takes the food away instead of eating in
    takeaway = 0.3,
    -- seconds spent ordering, eating, and waiting for the food before they walk out without it
    orderTime = { 6, 12 },
    eatTime = { 45, 90 },
    patience = 420,
    -- a customer who walks out unserved gets their money back from the society account
    refund = true,
    -- chance that a customer rates the restaurant (stars by the food's quality and the wait)
    rates = 0.5,

    -- how close an employee carrying the order has to stand to hand it over (metres)
    handover = 3.0,
    -- true = the peds find their way on the navmesh; false = they walk in straight lines between the
    -- points (for interiors without navmesh). Either way a ped that did not arrive in time is put on its spot.
    nav = true,
    -- walking speed the server plans with (metres per second)
    speed = 1.2,

    peds = {
        'a_m_y_hipster_01', 'a_f_y_hipster_02', 'a_m_m_bevhills_01', 'a_f_m_bevhills_01', 'a_m_y_business_01',
        'a_f_y_business_01', 'a_m_y_skater_01', 'a_f_y_tourist_01', 'a_m_m_tourist_01', 'a_f_y_fitness_01',
    },
    -- what a ped does while standing: at the kiosk / register, waiting, and sitting at a table
    scenarios = {
        order = 'WORLD_HUMAN_STAND_MOBILE',
        wait = 'WORLD_HUMAN_STAND_IMPATIENT',
        sit = 'PROP_HUMAN_SEAT_CHAIR_MP_PLAYER',
    },
    -- eating without a seat: the animation and the prop in the hand
    eat = {
        dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger',
        prop = { model = 'prop_cs_burger_01', bone = 18905, pos = vec3(0.13, 0.05, 0.02), rot = vec3(-50.0, 16.0, 60.0) },
    },

    ---@class NpcPlace
    ---@field enabled boolean
    ---@field entry vector4      [where customers appear (out of sight, outside the door) and leave again]
    ---@field order vector4[]    [where one stands to order: in front of a kiosk or the register, looking at it]
    ---@field wait vector4[]     [standing spots to wait for the food: one customer each, so their number caps `max`]
    ---@field seats? vector4[]   [chairs for eating in: the point on the seat + the way the sitter looks (tune the height by eye). None = they eat standing where they waited]
    ---@field max? number        [own limit instead of Config.Npc.max]
    -- All positions are a standing player's coordinates (/setup prop or your coords tool).
    ---@type table<string, NpcPlace>
    restaurants = {
        -- Burger Shot (Prosperity St): in through the side door between the kiosks, order at a kiosk, wait at the
        -- front counter by the pickup slots
        ['burgershot'] = {
            enabled = true,
            entry = vec4(-1721.9, -735.2, 10.16, 320.0),
            order = { vec4(-1724.104, -728.971, 10.31, 230.0), vec4(-1725.447, -730.572, 10.31, 230.0) },
            wait = { vec4(-1725.0, -727.9, 10.31, 140.0), vec4(-1724.4, -727.4, 10.31, 140.0), vec4(-1723.8, -726.9, 10.32, 140.0) },
            seats = {},
        },
    },
}
