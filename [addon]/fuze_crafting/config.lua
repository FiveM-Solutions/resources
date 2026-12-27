Config = {}

-- Framework Settings
Config.Framework = 'qb-core' -- Options: 'qb-core', 'esx', 'qbx_core'

-- Inventory Settings
Config.Inventory = 'ox_inventory' -- Options: 'qb-inventory', 'ox_inventory'

-- Job Locking Settings
Config.EnableJobLock = true -- Set to false to disable job requirements

-- Discord Webhook Settings
Config.EnableDiscordLogs = true
Config.DiscordWebhook = 'YOUR_DISCORD_WEBHOOK_URL_HERE'
Config.DiscordBotName = 'Crafting System'
Config.DiscordAvatar = 'https://i.imgur.com/4M34hi2.png'

-- Notification Settings
Config.NotificationStyle = 'advanced' -- Options: 'advanced', 'simple'
Config.NotificationDuration = 5000 -- Duration in milliseconds

-- Crafting Tables Configuration
Config.CraftingTables = {
    -- Weapon Crafting Table
    {
        name = 'Tool Crafting',
        coords = vector3(56.9420, 3692.6309, 38.9213), -- Example location
        prop = 'gr_prop_gr_bench_03b', -- Prop model
        heading = 57.9998,
        targetDistance = 2.5,
        jobLock = {}, -- Leave empty {} to allow all jobs
        recipes = {
            {
                item = 'WEAPON_CROWBAR',
                label = 'Crowbar',
                ingredients = {
                    {item = 'iron', amount = 20},
                    {item = 'rubber', amount = 20}
                },
                craftTime = 10000, -- Time in milliseconds
                amount = 1 -- Amount of items crafted
            },
            {
                item = 'lockpick',
                label = 'Lockpick',
                ingredients = {
                    {item = 'iron', amount = 10},
                    {item = 'copper', amount = 10}
                },
                craftTime = 10000,
                amount = 1
            }
        }
    }
    
    -- Electronics Crafting Table
    -- {
    --     name = 'Electronics Bench',
    --     coords = vector3(1092.0710, -3166.7563, 4.8059),
    --     prop = 'bkr_prop_coke_table01a',
    --     heading = 90.0,
    --     targetDistance = 2.5,
    --     jobLock = {}, -- No job requirement
    --     recipes = {
    --         {
    --             item = 'phone',
    --             label = 'Phone',
    --             ingredients = {
    --                 {item = 'plastic', amount = 10},
    --                 {item = 'copper', amount = 15}
    --             },
    --             craftTime = 8000,
    --             amount = 1
    --         },
    --         {
    --             item = 'radio',
    --             label = 'Radio',
    --             ingredients = {
    --                 {item = 'plastic', amount = 15},
    --                 {item = 'electronics', amount = 10},
    --                 {item = 'copper', amount = 20}
    --             },
    --             craftTime = 12000,
    --             amount = 1
    --         }
    --     }
    -- },
    
    -- Food Crafting Table
    -- {
    --     name = 'Cooking Station',
    --     coords = vector3(1075.52, -3194.35, -39.0),
    --     prop = 'prop_cooker_03',
    --     heading = 180.0,
    --     targetDistance = 2.5,
    --     jobLock = {'burgershot', 'pizzathis'}, -- Restaurant jobs only
    --     recipes = {
    --         {
    --             item = 'burger',
    --             label = 'Burger',
    --             ingredients = {
    --                 {item = 'bread', amount = 2},
    --                 {item = 'meat', amount = 1},
    --                 {item = 'lettuce', amount = 1}
    --             },
    --             craftTime = 5000,
    --             amount = 1
    --         },
    --         {
    --             item = 'pizza',
    --             label = 'Pizza',
    --             ingredients = {
    --                 {item = 'dough', amount = 1},
    --                 {item = 'cheese', amount = 2},
    --                 {item = 'tomato', amount = 1}
    --             },
    --             craftTime = 7000,
    --             amount = 1
    --         }
    --     }
    -- }
}

-- Text Labels
Config.Lang = {
    ['open_crafting'] = 'Open Crafting Menu',
    ['crafting_started'] = 'Crafting started...',
    ['crafting_success'] = 'Successfully crafted %s!',
    ['crafting_failed'] = 'Crafting failed!',
    ['missing_ingredients'] = 'You are missing ingredients!',
    ['no_job'] = 'You do not have the required job!',
    ['crafting_cancelled'] = 'Crafting cancelled!'
}
