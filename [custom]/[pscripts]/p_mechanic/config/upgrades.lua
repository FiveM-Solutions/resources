-- Workshop upgrades: bought on the workshop PC (Upgrades app) with the business's money, per job,
-- one level at a time, for good. The grade needs the 'upgrades.manage' permission (boss grades
-- always have it).
--
-- Every level bought counts towards the workshop's rank; a level can ask for a rank and an upgrade
-- can ask for another one first. A level works the moment it is bought.
--
-- `value` is what that level does:
--  supplier  - share taken off every parts order
--  bulk      - most of one part per order
--  express   - parts delivery time x this
--  storage   - slots and weight (g) of the shared stash
--  training  - XP of every finished job x this
--  bench     - share taken off what writing an ECU map costs the business
--  reception - what NPC customers pay x this (only when the job is done right)
--  tips      - NPC customers' tips x this
Config.Upgrades = {
    enabled = true,

    -- rank = levels bought in total
    ranks = {
        { id = 'garage', levels = 0 },
        { id = 'workshop', levels = 4 },
        { id = 'performance', levels = 9 },
        { id = 'elite', levels = 15 }
    },
    branches = { 'logistics', 'staff', 'customers' },
    historySize = 12,

    -- rank = workshop rank this level needs (1 = garage), requires = this upgrade at this level first
    list = {
        { id = 'supplier', branch = 'logistics', levels = {
            { price = 25000, rank = 1, value = 0.05 },
            { price = 60000, rank = 2, value = 0.10 },
            { price = 120000, rank = 3, value = 0.15 }
        } },
        { id = 'express', branch = 'logistics', requires = { id = 'supplier', level = 1 }, levels = {
            { price = 20000, rank = 1, value = 0.75 },
            { price = 50000, rank = 2, value = 0.5 },
            { price = 100000, rank = 3, value = 0.25 }
        } },
        { id = 'bulk', branch = 'logistics', requires = { id = 'supplier', level = 1 }, levels = {
            { price = 10000, rank = 1, value = 40 },
            { price = 30000, rank = 2, value = 60 },
            { price = 60000, rank = 3, value = 100 }
        } },
        { id = 'storage', branch = 'logistics', requires = { id = 'bulk', level = 1 }, levels = {
            { price = 15000, rank = 1, value = { slots = 120, weight = 1500000 } },
            { price = 40000, rank = 2, value = { slots = 160, weight = 2500000 } },
            { price = 90000, rank = 3, value = { slots = 220, weight = 4000000 } }
        } },
        { id = 'training', branch = 'staff', levels = {
            { price = 30000, rank = 1, value = 1.1 },
            { price = 70000, rank = 2, value = 1.2 },
            { price = 140000, rank = 3, value = 1.3 }
        } },
        { id = 'bench', branch = 'staff', requires = { id = 'training', level = 1 }, levels = {
            { price = 40000, rank = 2, value = 0.1 },
            { price = 90000, rank = 3, value = 0.2 },
            { price = 180000, rank = 4, value = 0.3 }
        } },
        { id = 'reception', branch = 'customers', levels = {
            { price = 35000, rank = 1, value = 1.05 },
            { price = 80000, rank = 2, value = 1.1 },
            { price = 160000, rank = 3, value = 1.2 }
        } },
        { id = 'tips', branch = 'customers', requires = { id = 'reception', level = 1 }, levels = {
            { price = 25000, rank = 2, value = 1.25 },
            { price = 60000, rank = 3, value = 1.5 },
            { price = 120000, rank = 4, value = 2.0 }
        } }
    }
}
