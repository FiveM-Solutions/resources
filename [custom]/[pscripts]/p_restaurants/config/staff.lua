-- Staff: shifts (a punch clock and pay per hour), roles (what each job grade may do), the tips jar,
-- the staff tablet and the first-day training. Everything here works the same on every framework p_bridge
-- supports: grades are the job's grade numbers, money goes through the bridge.

-- Shifts: employees clock in and out at the restaurant's punch clock (`clock = vec4(...)` on its entry in
-- config/restaurants.lua) or on the staff tablet. Clocked in = working: NPC customers, cars and deliveries
-- come for them, the tips split knows their hours, and they are paid per hour from the society account.
Config.Shifts = {
    enabled = false,
    -- true: only clocked-in employees may cook, pack, take payments or deliveries (off duty = no work)
    required = true,
    -- clock in / out from the tablet too (not only at the punch clock)
    tablet = true,
    -- pay per hour by job grade (the restaurant's society account pays; nothing when it is empty).
    -- false = no pay from this script (your framework's paycheck pays them)
    pay = { [0] = 40, [1] = 55, [2] = 70, [3] = 90, [4] = 110 },
    -- minutes between pay-outs while clocked in (the time is counted to the second, paid in these steps)
    payEvery = 15,
    -- clocked out by itself: this many metres away from the restaurant for `awayMinutes`, or after
    -- `maxHours` in one shift (forgot to clock out)
    awayRange = 250.0,
    awayMinutes = 10,
    maxHours = 12,
    -- Called on clock in / out: sets the framework's own duty through p_bridge (where the framework has one).
    -- nil = the framework's duty is left alone
    onDuty = function(source, jobName, on)
        local set = Bridge.Framework and Bridge.Framework.SetJobDuty
        if type(set) == 'function' then pcall(set, source, on) end
    end,
}

-- Roles: each job grade gets a role, each role what it may do. A restaurant can map its own grades:
-- `roles = { [0] = 'trainee', [1] = 'cook', ... }` on its entry. Grades with no role get the highest role
-- below them. Permissions:
--   kitchen   cook on the stations             prep      fill the prep bins of an assembly board
--   pack      pack orders at the pass           register  take payments at the till and the drive-thru
--   delivery  take deliveries                   clean     wipe, wash dishes
--   repair    repair broken machines            tips      split the tips jar
--   reports   read the daily reports            (the manager panel has its own grade: config/manager.lua)
Config.Roles = {
    enabled = false,
    grades = { [0] = 'trainee', [1] = 'cook', [2] = 'cashier', [3] = 'shift_lead', [4] = 'manager' },
    roles = {
        trainee = { kitchen = true, pack = true, clean = true },
        cook = { kitchen = true, prep = true, pack = true, clean = true, repair = true },
        cashier = { register = true, pack = true, delivery = true, clean = true },
        shift_lead = { kitchen = true, prep = true, pack = true, register = true, delivery = true, clean = true, repair = true, reports = true },
        manager = { all = true },
    },
}

-- Tips jar: a glass jar on the counter (`tipJar = vec4(...)` on the restaurant's entry). Anyone can put in
-- cash, between `min` and `max`; the money stays in the jar (not the society) until a manager splits it among
-- the staff in the manager panel: equally, by the hours worked today (needs shifts), or a custom amount each.
Config.Tips = {
    enabled = true,
    min = 1,
    max = 500,
    -- the money the tip is taken from: 'money' (cash) or 'bank'
    account = 'money',
    -- the account the staff are paid into
    payAccount = 'bank',
    -- one tip per player every this many seconds
    cooldown = 8,
    -- how full the jar looks: the model for at least this much money in it
    models = { { 0, 'p_rs_tipjar' }, { 1, 'p_rs_tipjar_1' }, { 150, 'p_rs_tipjar_2' }, { 600, 'p_rs_tipjar_3' } },
    -- employees may tip their own jar
    staffMayTip = false,
}

-- Daily reports: one page per business day in the manager panel and on the tablet. Revenue, orders, the
-- best sellers and the staff come from the sales book; the rest is counted as it happens.
Config.Reports = {
    enabled = true,
    -- days of reports listed (older days stay in the database as long as config/manager.lua keepDays)
    days = 14,
}

-- Staff tablet: an inventory item every employee can use. Orders, deliveries, storage, the reports, the
-- shift clock, the tips jar and a chat between the staff of the restaurant.
Config.Tablet = {
    enabled = true,
    item = 'restaurant_tablet',
    prop = 'prop_cs_tablet',
    anim = { dict = 'amb@code_human_in_bus_passenger_idles@female@tablet@base', clip = 'base' },
    -- staff chat: messages kept per restaurant, longest message
    chat = { keep = 50, maxLength = 160 },
}

-- First-day training: a new employee is walked through one order, step by step, with a marker on the
-- station they need next: cut, grill, fry, pour, assemble, pack, hand it over. A training order (free, marked
-- TRAINING on the screens) is put in for them. Done once per character; `/restauranttraining` starts it again.
Config.Tutorial = {
    enabled = true,
    -- starts by itself for employees of this grade or lower who never finished it (false = only the command)
    autoGrade = 0,
    command = 'restauranttraining',
    -- the training order: menu ids of the restaurant (missing ones are left out)
    order = { 'classic', 'fries', 'cola' },
    -- paid into the bank when it is done (from the server, not the society)
    reward = 250,
}
