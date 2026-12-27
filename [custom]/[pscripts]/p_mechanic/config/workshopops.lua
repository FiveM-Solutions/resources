-- Running the workshop day to day. Every part can be switched off on its own.

-- A reminder to the owner when their car is close to a service (uses the Maintenance data): an
-- on-screen notification plus an email on their phone (which phone: config/phone.lua).
-- Checked when the owner gets in as the driver.
Config.ServiceReminders = {
    enabled = true,
    delaySeconds = 45,       -- how long after getting in the check runs
    cooldownHours = 72,      -- one reminder per car in this time
    dueSoonKm = 1000,        -- oil, brakes: remind this close to the interval
    wearShare = 0.85,        -- engine, gearbox, tyres, battery, coolant: from this share of their life
    notify = true            -- also on screen (false = only the phone email; without a phone it still shows)
}

-- Service contracts between a workshop and a company: the company's boss signs, then mechanics
-- bill that company's account directly at the agreed discount, up to the agreed limit per week.
Config.Contracts = {
    enabled = true,
    companies = {            -- job name -> name shown; only these can be offered a contract
        police = 'LSPD',
        ambulance = 'EMS',
        taxi = 'Taxi company'
    },
    companyMinGrade = 3,     -- company grade that may sign and end contracts
    requestTimeout = 90,     -- seconds the signing request stays open
    maxDiscount = 40,        -- % most a workshop can offer
    minWeeklyLimit = 5000,
    maxWeeklyLimit = 500000,
    maxBill = 50000,         -- most one bill can be
    command = 'contracts'    -- company bosses see and end their contracts with this; false = none
}

-- Keeps the parts stash stocked: below the minimum, the system orders up to the target from the
-- business account, within a daily budget. Set up in the PC's Deliveries app.
Config.AutoReorder = {
    enabled = true,
    intervalSeconds = 60,    -- how often stock is checked
    delivery = 'delivery',   -- 'delivery' (courier) or 'pickup'
    defaultBudget = 5000,    -- daily budget ($) of a workshop that has not set one
    maxBudget = 1000000
}

-- One list of all open work on the workshop PC. A claimed job can only be started by whoever
-- claimed it, while they are around.
Config.JobBoard = {
    enabled = true,
    offlineMinutes = 10,     -- a claim is dropped after its mechanic has been gone this long
    bossCanTakeOver = true,  -- boss grades can take a job from anyone
    limit = 40               -- most rows per kind of work
}

-- Progress on a job survives a mechanic leaving: tuning installs and work orders carry on where
-- they stopped, for whoever picks them up next.
Config.Handover = {
    enabled = true,
    notifyWorkshop = true    -- tell the other mechanics when someone leaves a job unfinished
}
