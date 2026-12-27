-- Mechanic progression: XP and levels per character, certificates, employee stats with an
-- optional commission, the management statistics on the workshop PC and the dyno leaderboard.
-- XP only ever comes from the server (Progression.award) after a job really finished there.
Config.Progression = {
    enabled = true,

    -- total XP needed for each level (index = level). Level 1 is where everyone starts
    levels = { 0, 150, 400, 750, 1200, 1800, 2600, 3600, 4800, 6300, 8000, 10000 },

    -- XP per kind of finished work. cooldown = seconds before the same kind pays out again for
    -- that mechanic, dailyCap = most XP of that kind per real-life day (0 = no cap)
    kinds = {
        service = { xp = 20, cooldown = 45, dailyCap = 600 },
        workorder = { xp = 35, cooldown = 60, dailyCap = 700 },
        tuning_install = { xp = 10, cooldown = 10, dailyCap = 600 },
        ecu_write = { xp = 30, cooldown = 120, dailyCap = 300 },
        engine_swap = { xp = 60, cooldown = 300, dailyCap = 360 },
        npc_job = { xp = 40, cooldown = 90, dailyCap = 800 },
        assistance = { xp = 30, cooldown = 120, dailyCap = 600 },
        inspection = { xp = 15, cooldown = 60, dailyCap = 300 }
    },
    -- most XP a mechanic can earn per day in total, whatever the kind (0 = no cap)
    dailyCap = 2500,
    -- a call may pass ctx.amount (e.g. number of parts fitted); it multiplies the XP up to this
    maxAmount = 5,
    -- the same car only pays the same kind once per this many seconds (needs ctx.plate; 0 = off)
    samePlateCooldown = 900,
    -- only players holding a mechanic job (Config.Jobs) earn XP
    requireJob = true,
    -- ...and only while on duty
    requireDuty = false,

    -- certificates: unlocked automatically at `level`, or granted by a boss in the tablet
    -- (Progress > Team). Set level = false for "boss grant only"
    certificates = {
        { id = 'ecu', level = 4 },
        { id = 'engine_swap', level = 6 },
        { id = 'nitro', level = 5 },
        { id = 'bodywork', level = 2 }
    },

    -- what a certificate is required for. All off by default: the certificates are then only a
    -- badge. Turn one on and the work refuses mechanics without that certificate
    gates = {
        ecu_write = false,   -- writing a map on the workshop PC needs 'ecu'
        tuning = false       -- installing a tuning order item needs the certificate of its category
    },
    -- tuning category -> certificate (used when gates.tuning is on)
    categoryCerts = {
        ecu = 'ecu',
        engine_swap = 'engine_swap',
        nitro = 'nitro',
        front_bumper = 'bodywork', rear_bumper = 'bodywork', side_skirts = 'bodywork',
        hood = 'bodywork', fenders = 'bodywork', fenders_right = 'bodywork', roof = 'bodywork',
        spoiler = 'bodywork', frame = 'bodywork', grille = 'bodywork'
    },

    -- perk: minigames get easier with experience. From `level` on, this much is taken off a
    -- game's difficulty (1-3; it never drops below 1, so the easiest games stay the same)
    difficultyBonus = {
        { level = 6, bonus = 1 }
    },

    -- part of every paid job that goes to the mechanic who did it, paid out of the business
    -- account into the mechanic's own (logged as a salary transaction)
    commission = {
        enabled = false,
        percent = 5,          -- % of the job's revenue
        perLevel = 0.5,       -- extra % for every level above 1
        maxPercent = 15,
        maxPerJob = 5000,     -- never more than this per job ($)
        account = 'bank',     -- 'bank' or 'cash'
        notify = true
    },

    -- management statistics (PC > Management > Statistics)
    stats = {
        days = 14,            -- default range of the charts
        maxDays = 60,
        -- transaction types left out of the revenue/expense chart: the owner moving money in or
        -- out of the account is not business
        excludeTypes = { deposit = true, withdraw = true },
        topServices = 6,
        logDays = 90          -- the work log behind the stats is pruned after this many days
    },

    -- dyno leaderboard (tablet > Progress). Only player-owned cars are listed
    leaderboard = {
        count = 10,
        cacheSeconds = 60
    }
}
