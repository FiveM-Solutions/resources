-- Repair estimates ("kosztorys"): the mechanic prices the repair of the connected car in the
-- tablet (Estimates app), the customer signs it before any work starts, and the signed estimate
-- turns into an invoice with one click. A signed estimate of an owned car can also be sent to
-- the insurer as a claim.
Config.Estimates = {
    enabled = true,

    maxLines = 24,              -- lines on one estimate
    signatureTimeout = 180,     -- seconds the customer has to sign before the request lapses
    -- a customer who is not around when the estimate is sent (again) signs it in the phone app
    -- (17mov_Phone_app_roadside); they get this many seconds there
    phoneSign = true,
    phoneSignTimeout = 900,
    customerRange = 8.0,        -- metres: the customer is picked from the players around
    -- labour lines: hourly rate the mechanic may charge (the server enforces the range)
    labor = { min = 50, max = 500, default = 100, maxHours = 24 },
    -- the final invoice may go this many percent above the signed total; anything more needs
    -- the customer's signature on the revised estimate first
    resignAbovePercent = 10,
    -- fault codes suggest these services: the first service of Config.DtcRepairs[system]
    -- (set false to suggest every listed service, e.g. ceramic brakes next to the brake service)
    suggestFirstRepairOnly = true
}

-- Insurance claims for signed estimates of player-owned cars
Config.Insurance = {
    enabled = true,

    -- who decides the claims:
    --  'job' -> members of `job` (grade >= minGrade) approve or reject them in their own panel
    --           (/claims); the payout comes out of that job's society account
    --  'npc' -> an automatic insurer decides after `npcDelay` seconds and pays out of thin air
    insurer = {
        mode = 'npc',
        job = 'insurance',
        minGrade = 0,
        label = 'Mors Mutual Insurance',
        panelCommand = 'claims',
        npcDelay = 60,
        -- 'job' mode: a claim nobody decided on within this many minutes is left to the NPC
        -- insurer (0 = it waits for a member, however long it takes)
        npcFallbackMinutes = 0
    },

    -- who is insured:
    --  'all'    -> every owned car is insured, the owner pays the deductible
    --  'policy' -> the owner must buy a policy first (/insurance), stored per character
    coverage = 'policy',
    policy = {
        command = 'insurance',  -- shows the policy and offers to buy or extend it
        price = 2500,
        days = 7,               -- one purchase covers this many days (buying again extends it)
        toSociety = true        -- 'job' insurer: the premium goes into the insurer's society
    },

    -- what the customer pays himself on every claim: 'fixed' amount or 'percent' of the estimate,
    -- clamped to min..max
    deductible = { type = 'percent', value = 10, min = 250, max = 5000 },

    -- fraud protection
    -- An approved claim moves no money yet: the invoice of the estimate can only be issued once
    -- every service on it was really done on the car (Workshop app), the customer pays the
    -- deductible part, and the insurer pays the workshop only after that invoice is paid.
    -- Estimates without a single service line cannot be claimed.
    cooldownHours = 24,         -- one claim per vehicle in this window (rejected ones count too)
    maxEstimate = 60000,        -- estimates above this are rejected outright
    maxPayout = 40000,          -- the insurer never pays more than this per claim
    -- labour the insurer covers: this many hours per service line on the estimate (labour on
    -- top is the customer's); false = all labour
    laborHoursPerService = 3,
    -- the most one workshop (job) gets from the insurer in any 24 hours; payouts over it wait
    -- until the window frees up. Keep it >= maxPayout (0 = no cap)
    dailyPayoutCap = 100000,
    -- the car must have been damaged recently. When another resource/module registers
    -- Estimates.setDamageSource(fn), its answer decides; otherwise the car's own condition when
    -- the estimate was written counts (engine or body health below `healthBelow`, 0-1000)
    requireDamage = true,
    damageWindowHours = 24,
    healthBelow = 900
}
