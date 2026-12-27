-- Apprentices: a mechanic under `untilLevel` (Config.Progression) can do everyday work alone, but
-- the heavy jobs below need a senior's sign-off first. Trying one asks the seniors nearby; the first
-- to accept covers the apprentice for a while and gets paid once the apprentice finishes a job.
-- Boss grades are never apprentices. Needs Config.Progression.enabled.
Config.Apprentice = {
    enabled = true,

    untilLevel = 4,            -- an apprentice until reaching this level
    seniorLevel = 6,           -- may sign off from this level (boss grades always may)
    seniorRange = 150.0,       -- a senior must be this close to be asked (m)
    requireDuty = false,       -- only seniors on duty are asked
    requestTimeout = 60,       -- seconds a request stays open
    requestCooldown = 20,      -- seconds between requests of one apprentice
    signOffMinutes = 20,       -- how long a sign-off lets the apprentice work
    -- nobody qualified is around: true = the apprentice may go ahead alone (a small crew is not
    -- stuck), false = the work has to wait for a senior
    allowWithoutSenior = true,

    -- the first job an apprentice finishes under a sign-off pays the senior: `pay` out of the
    -- business account, and `xp`. A senior is paid at most once per payCooldown seconds
    pay = 250,
    xp = 25,
    payCooldown = 300,
    account = 'bank',          -- 'bank' or 'cash'

    -- what an apprentice needs a sign-off for: tuning categories ('ecu' also covers writing a map
    -- on the workshop PC)
    restricted = {
        ecu = true,
        engine_swap = true,
        nitro = true,
        turbo = true,
        engine_block = true,
        transmission = true
    }
}
