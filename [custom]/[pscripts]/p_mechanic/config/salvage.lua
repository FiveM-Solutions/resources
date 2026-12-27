-- Salvage: part quality (OEM / aftermarket / used), the scrapyard where cars nobody owns are
-- taken apart for used parts, a hidden chop shop (plate swap, VIN scratch, stolen car sale) and
-- the mobile mechanic kit for limited roadside repairs.
Config.Salvage = {
    enabled = true,

    -- Physical parts carry their quality in item metadata (`quality`, any inventory supported by
    -- p_bridge that keeps item metadata). Parts without
    -- it count as `default` (tablet orders and every other source stay OEM).
    --   priceFactor = share of the part's catalog price (Config.Parts) at the aftermarket counter
    --   wearFactor  = how much faster a service done with that part wears out: 1.0 = normal,
    --                 2.0 = the next service is due after half the usual distance
    quality = {
        default = 'oem',
        levels = {
            oem = { priceFactor = 1.0, wearFactor = 1.0, customerFactor = 1.0 },
            aftermarket = { priceFactor = 0.65, wearFactor = 1.25, customerFactor = 0.85 },
            used = { priceFactor = 0.35, wearFactor = 1.8, customerFactor = 0.7 },
            performance = { priceFactor = 1.6, wearFactor = 0.7, customerFactor = 1.35 }
        },
        --   customerFactor = what a service costs the customer with parts of that quality (share of
        --                    the service price: estimates and NPC customers)
        -- a mechanic carrying several qualities of the same part uses them up in this order
        consumeOrder = { 'oem', 'aftermarket', 'used', 'performance' },
        -- what the supplier sells (Deliveries app on the PC). Used parts only come from the scrapyard
        orderable = { 'aftermarket', 'oem', 'performance' },
        -- the Workshop services a grade is chosen for: the ones whose next service date it moves
        services = {
            oil_change = true, brake_service = true, repair_engine = true, tire_change = true,
            battery_replace = true, coolant_flush = true, gearbox_service = true
        }
    },

    -- Scrapyard: drive a car nobody owns into the yard, get out and take it apart step by step
    -- (target on the car). Every step is a timed job at that spot of the car; the server paces
    -- them. The last step hands out random used parts plus scrap metal and the car is gone.
    -- PLACEHOLDER POSITIONS (Sandy Shores scrapyard): adjust to your map.
    scrapyard = {
        enabled = true,
        coords = vec3(2397.42, 3089.44, 48.15),
        radius = 25.0,          -- the car has to stand this close to coords
        blip = { sprite = 380, color = 47, scale = 0.8 }, -- false = no blip
        -- owned cars: 'never' = only cars nobody owns, 'ownerPresent' = the owner has to be
        -- online within ownerRange of the car and accept a confirmation
        owned = 'ownerPresent',
        ownerRange = 15.0,
        ownerConfirmSeconds = 60, -- an accepted confirmation is valid this long
        -- what happens to the owned_vehicles row of a dismantled owned car: 'delete' removes it
        -- for good, 'keep' leaves it (the garage could bring the car back = free parts loop)
        ownedRemoval = 'delete',
        jobsOnly = false,       -- true = only mechanic jobs (Config.Jobs) may dismantle
        cooldownSeconds = 300,  -- per player, between two finished cars
        maxPerHour = 4,         -- per player, finished cars in the last 60 minutes
        stepRange = 2.5,        -- how close to the step's spot of the car the player must stand
        -- blacklisted models are never taken apart (emergency vehicles, trucks...)
        blacklist = { 'police', 'police2', 'police3', 'police4', 'policeb', 'ambulance', 'firetruk', 'riot' },

        -- every step is a hands-on job at the car: the fit minigame in strip mode (its fasteners
        -- come out with the tool and the part physically comes off). false = plain progress bars
        minigames = true,

        -- the steps in order. bone = where on the car it happens; game + category = the minigame
        -- (category picks the spot: 'hood', 'door', 'engine', 'exhaust', 'tires'...); minMs = the
        -- least time the server accepts for a step; duration + anim = the progress bar instead
        -- (minigames = false, or a step without `game`).
        -- loot = what that part gives, as it comes off (quality 'used'):
        --   { item, min, max, chance (% , default 100), condition = 'body' | 'engine' | 'tyres' }
        --   condition 'body' / 'engine': below the threshold in `condition` the part is scrap
        --   condition 'tyres': one per tyre that was not burst when the car came in
        --   rolls + table: weighted picks like before (the engine bay), fewer on a worn engine
        steps = {
            { id = 'hood', label = 'salvage_step_hood', bone = 'bonnet', game = 'fit', category = 'hood', minMs = 4000, duration = 7000, anim = 'work',
                loot = { { item = 'body_panel', min = 1, max = 2, condition = 'body' } } },
            { id = 'doors', label = 'salvage_step_doors', bone = 'door_dside_f', game = 'fit', category = 'door', minMs = 4000, duration = 8000, anim = 'work',
                loot = { { item = 'body_panel', min = 1, max = 2, condition = 'body' }, { item = 'headlight', chance = 45, min = 1, max = 2, condition = 'body' } } },
            { id = 'engine', label = 'salvage_step_engine', bone = 'engine', game = 'fit', category = 'engine', minMs = 5000, duration = 12000, anim = 'weld',
                loot = {
                    condition = 'engine',
                    rolls = { min = 2, max = 5 },
                    table = {
                        { item = 'engine_oil', chance = 20, min = 1, max = 2 },
                        { item = 'oil_filter', chance = 20, min = 1, max = 2 },
                        { item = 'air_filter', chance = 18, min = 1, max = 1 },
                        { item = 'spark_plug', chance = 25, min = 2, max = 4 },
                        { item = 'car_battery', chance = 15, min = 1, max = 1 },
                        { item = 'alternator', chance = 10, min = 1, max = 1 },
                        { item = 'engine_kit', chance = 4, min = 1, max = 1 }
                    }
                } },
            { id = 'exhaust', label = 'salvage_step_exhaust', bone = 'exhaust', game = 'fit', category = 'exhaust', minMs = 4000, duration = 8000, anim = 'kneel',
                loot = { { item = 'exhaust_system', min = 1, max = 1, condition = 'body' } } },
            { id = 'wheels', label = 'salvage_step_wheels', bone = 'wheel_lf', game = 'fit', category = 'tires', minMs = 6000, duration = 10000, anim = 'kneel',
                loot = {
                    { item = 'tire_standard', condition = 'tyres' },
                    { item = 'brake_discs', chance = 40, min = 1, max = 2 },
                    { item = 'brake_pads', chance = 40, min = 1, max = 2 },
                    { item = 'shock_absorber', chance = 20, min = 1, max = 1 }
                } }
        },

        -- what a part is worth depends on the car it came off (health of 1000 when it came in):
        -- under `body` the panels come off bent, under `engine` it gives fewer parts. A part
        -- botched in the minigame (a forced bolt) comes off damaged too. Damaged = scrap metal
        condition = {
            body = 450,
            engine = 350,
            brokenScrap = { min = 2, max = 4 } -- scrap metal for each damaged part
        },
        scrap = { item = 'scrap_metal', min = 8, max = 20 }, -- the crushed shell's scrap (false = none)

        -- the finish: the stripped shell is crushed on the spot and the scrap paid out
        crush = { enabled = true, label = 'salvage_step_crush', duration = 4500 },

        -- aftermarket counter at the yard: new parts cheaper than OEM (quality.levels.aftermarket
        -- priceFactor of the catalog price), paid from the player's own money
        counter = {
            enabled = true,
            coords = vec3(2403.5, 3127.9, 48.15),
            radius = 1.5,
            jobsOnly = true,    -- only mechanic jobs (Config.Jobs) can buy here
            account = 'bank',   -- 'cash' | 'bank'
            maxAmount = 10,     -- per purchase
            items = { 'engine_oil', 'oil_filter', 'air_filter', 'spark_plug', 'brake_pads', 'brake_discs', 'brake_fluid', 'tire_standard', 'car_battery', 'headlight', 'body_panel', 'engine_kit' }
        }
    },

    -- Chop shop: hidden location, no blip. Players inside its radius get chop shop options on
    -- vehicles (target). PLACEHOLDER POSITION: adjust to your map.
    chopshop = {
        enabled = true,
        coords = vec3(1204.6, -3115.9, 5.54),
        radius = 12.0,
        blip = false,           -- or { sprite, color, scale } to show it
        -- who may use it: `jobs` empty = anyone; `blockedJobs` never; `item` = must carry it
        -- (not used up); `check(source)` = server-side hook for gang scripts (return true = allowed)
        access = {
            jobs = {},
            blockedJobs = { 'police', 'sheriff' },
            item = false,
            check = nil
        },

        -- swap the plate on the car for a fake one (the item is used up). The owned_vehicles row
        -- is not touched: the car drives around under a plate no record knows. minigame = punch the
        -- fake registration into a blank plate over the car's own (the punch swings, strike when it
        -- lines up); false = a progress bar.
        --   game.difficulty 1-5; game.maxMistakes = crooked characters that ruin the plate (a
        --   finished plate with crooked characters gives itself away at a police check)
        --   fails.allowed = failed tries per car before the job is locked on it (false = never)
        --   fails.loseItem = a ruined plate uses up the fake plate item
        plateSwap = {
            enabled = true,
            minigame = true,
            game = { difficulty = 4, maxMistakes = 3 },
            fails = { allowed = 2, loseItem = true },
            minMs = 4000,
            item = 'fake_plate',
            duration = 8000,
            pattern = '11AAA111', -- lib.string.random: A = letter, 1 = digit, . = either
            restore = true        -- offer "put the original plate back" on swapped cars (free)
        },

        -- grind the VIN off: kept on the server (server export IsVinScratched; mirrored for display
        -- in the entity statebag `vinScratched`), true = clean, 'partial' = rushed, a few
        -- digits still readable: the police roadside check flags it. Hold to grind, let go before
        -- the disc overheats (an overheat = rushed). minigame = false: a plain progress bar
        --   game.difficulty 1-5; game.maxMistakes = characters burnt through that end it failed;
        --   any of the game's numbers can be set here too: wear, heat, cool, radius, time (seconds)
        --   fails.allowed = failed tries per car before the job is locked on it (false = never)
        --   fails.botch = a failed grind leaves the VIN partly readable; fails.charge = pay anyway
        vinScratch = {
            enabled = true,
            minigame = true,
            game = { difficulty = 4, maxMistakes = 3 },
            fails = { allowed = 1, botch = true, charge = true },
            duration = 12000,       -- the progress bar / the least time the server accepts
            minMs = 5000,
            price = 1500,
            account = 'black_money' -- 'cash' | 'bank' | 'black_money'
        },

        -- sell a car nobody owns for parts: cash out, the car is gone
        sell = {
            enabled = true,
            duration = 6000,
            account = 'black_money',
            payout = { min = 2500, max = 6000 },
            -- per model payout overrides: ['adder'] = { min = 15000, max = 25000 }
            models = {},
            scratchedBonus = 0.15, -- +15% when the VIN was ground off cleanly first
            minPayout = 500,       -- the offer never goes under this
            quoteSeconds = 90,     -- how long the fence's offer stands
            cooldownSeconds = 600,
            maxPerHour = 3,
            blacklist = { 'police', 'police2', 'police3', 'police4', 'policeb', 'ambulance', 'firetruk', 'riot' }
        },

        -- the fence: an NPC in the chop shop. Ask him what he is buying (his list, on foot, no car
        -- needed) or sell him a car parked in the shop. PLACEHOLDER POSITION: adjust to your map
        fence = {
            enabled = true,
            model = 'g_m_m_armboss_01',
            coords = vec4(1201.9, -3119.0, 5.54, 300.0),
            scenario = 'WORLD_HUMAN_SMOKING',
            -- haggling over his offer. Asking more = less chance he agrees (from `maxAsk` x his offer
            -- he never does); every refusal costs patience, asking above `insultAbove` x his first
            -- offer lowers his offer by `insultDrop`; out of patience = his last word, take it or
            -- leave it. The haggle stays with the car (asking again does not start it over)
            haggle = {
                enabled = true,
                maxAsk = 1.6,
                curve = 1.5,           -- how fast the chance falls as you ask more
                patience = 3,          -- refusals before his last word...
                listedPatience = 1,    -- ...this many more for a car from his list
                declinePenalty = 0.18, -- chance lost per refusal so far
                insultAbove = 1.35,
                insultDrop = 0.05,
                bonus = { listed = 0.10, cleanVin = 0.05, heatPerPoint = 0.002 },
                memoryMinutes = 20     -- how long he remembers the haggle over a car
            }
        },

        -- the camera on the car while the chop shop panel is open (the panel docks on the right):
        -- centred on the car, from the front corner on the player's side; angle = degrees round from
        -- the nose, swinging +-22 when orbit; shift > 0 moves the car left of the middle
        camera = { enabled = true, orbit = true, angle = 35.0, height = 1.6, fov = 50.0, shift = 0.0 },

        -- the fence's hot list: the cars the buyer wants right now pay a bonus, anything else gets
        -- a lowball offer. A new list every `rotateMinutes` (kept across restarts)
        hotList = {
            enabled = true,
            size = 4,
            rotateMinutes = 180,
            bonus = 1.6,          -- payout x on a car from the list
            offList = 0.7,        -- payout x on any other car
            pool = {
                'sultan', 'sultanrs', 'kuruma', 'elegy2', 'jester', 'banshee', 'comet2', 'buffalo2',
                'felon', 'schafter2', 'sentinel', 'f620', 'futo', 'penumbra', 'zr350', 'calico',
                'jester4', 'rt3000', 'vectre', 'dominator', 'gauntlet', 'tailgater', 'oracle2', 'zion'
            }
        },

        -- the fence inspects the car before the offer: damage costs, upgrades pay (each a line
        -- on the offer). Amounts in $ at full damage / per level
        inspection = {
            body = 2500,          -- body health 0 (scaled down to nothing at full health)
            engine = 2000,        -- engine health 0
            tyre = 300,           -- per burst tyre
            mods = { engine = 450, transmission = 250, brakes = 200, suspension = 150, armor = 300, turbo = 1500 },
            modsCap = 5000        -- upgrades never add more than this
        },

        -- GPS tracker: driven into the chop shop, a car nobody owns may turn out to have one. It
        -- pings the police right away (guaranteed alert) and shows them a live blip of the car
        -- until it is found with the scanner (a sweep round the car) and cut out from behind the
        -- panel it hides under (the fit minigame). The fence won't buy a car with a live tracker
        tracker = {
            enabled = true,
            chance = 45,          -- % of cars driven in that carry one
            policeJobs = { 'police', 'sheriff' },
            blipMs = 4000,        -- how often the police blip moves
            cutMs = 3000,         -- the least time the server accepts for cutting it out
            -- where it can hide: the panel it is behind (the minigame's category) and that spot's bone
            spots = {
                { id = 'front_bumper', bone = 'bumper_f', category = 'front_bumper' },
                { id = 'rear_bumper', bone = 'bumper_r', category = 'rear_bumper' },
                { id = 'trunk', bone = 'boot', category = 'trunk' }
            }
        },

        -- heat: every sale warms the chop shop up, it cools down by itself. Hot = more police
        -- alerts and a lower price from the fence (kept across restarts)
        heat = {
            enabled = true,
            perSale = 25,         -- heat a sale adds (0-100)
            decayPerMinute = 0.5,
            alertPerPoint = 0.4,  -- % extra alert chance per heat point
            pricePerPoint = 0.004, -- share off the price per heat point...
            maxPriceDrop = 0.4,   -- ...at most this
            levels = { warm = 35, hot = 70 }
        },

        -- police alerts after a sale (and optionally a plate swap / VIN scratch): every alert fires
        -- TriggerEvent('p_mechanic:chopshopAlert', coords, kind, source) on the server and calls
        -- `dispatch` below (wrapped in pcall)
        alert = {
            sellChance = 35,          -- %
            scratchedSellChance = 15, -- % when the VIN was scratched first
            plateSwapChance = 0,
            vinScratchChance = 0,
            dispatch = function(source, coords, kind)
                -- any dispatch export works here, e.g.
                -- exports['cd_dispatch']:... / exports['ps-dispatch']:...
                if Bridge.Dispatch and Bridge.Dispatch.SendAlert then
                    Bridge.Dispatch.SendAlert(source, {
                        title = locale('chop_alert_title'),
                        code = '10-66',
                        icon = 'fa-solid fa-car-burst',
                        priority = 'medium',
                        blip = { sprite = 380, color = 1, scale = 1.0 },
                        time = 5
                    })
                end
            end
        }
    },

    -- Mobile mechanic kit: usable item for mechanics on duty. Limited roadside fixes only
    -- (full services need the workshop). Every fix takes durability from the kit
    -- (item metadata.durability, 0-100; any inventory supported by p_bridge).
    -- On ox_inventory create the item with consume = 0.
    kit = {
        enabled = true,
        item = 'mechanic_kit',
        requireDuty = true,
        permission = 'roadside.repair', -- false = every mechanic grade
        range = 4.0,            -- how close the vehicle has to be
        removeWhenEmpty = true, -- an empty kit is taken away
        -- 'minigame' = world minigame at the car (modules/minigames), 'progress' = progress bar
        style = 'minigame',
        actions = {
            -- engine back up to `cap` health (never above, never lower than it was)
            engine = { cost = 25, cap = 650.0, game = 'cables', category = 'engine', duration = 15000, minMs = 6000 },
            -- the tyre/wheel nearest to the mechanic is fixed: the puncture found with soapy water,
            -- plugged and the tyre pumped back up
            wheel = { cost = 15, game = 'tyreplug', category = 'tires', duration = 9000, minMs = 6000 },
            -- a flat battery: the jump pack on, the engine started (a worn battery then gives no
            -- trouble for `graceMinutes`)
            battery = { cost = 10, game = 'jumpstart', category = 'engine', duration = 9000, minMs = 6000, graceMinutes = 30 },
            -- out of fuel: a jerrycan into the tank, `amount` (percent of the tank) added
            fuel = { cost = 5, game = 'fuel', category = 'fuel', duration = 9000, minMs = 6000, amount = 25 },
            -- limp mode: a dead engine gets just enough to roll to the workshop, top speed capped
            -- until the engine is repaired above `clearAbove`
            limp = { cost = 10, game = 'fuses', category = 'engine', duration = 7000, minMs = 3000, engine = 350.0, maxSpeedKmh = 60, clearAbove = 900.0 }
        }
    }
}
