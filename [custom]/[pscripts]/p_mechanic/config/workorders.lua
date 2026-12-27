Config.WorkOrder = {
    partsItem = 'mechanic_parts',
    partsUsage = {
        { id = 'engine_kit', amount = 1 }
    },
    collectDuration = 4000,
    installDuration = 12000
}

-- Real task flows behind the Workshop app services. Each step is either a minigame
-- ({ game, category } - category picks where on the car the work happens) or a timed
-- action ({ duration, anim preset }).
-- No minigame for a service: give it timed steps only, e.g.
--   oil_change = { { duration = 15000, anim = 'work', label = 'svc_step_refill' } }
-- (anim presets: 'work', 'hammer', 'wash')
-- Labels are root locale keys.
Config.ServiceTasks = {
    repair_engine = {
        { game = 'cables', category = 'engine', label = 'svc_step_wiring' },
        { game = 'torque', category = 'engine', label = 'svc_step_torque' }
    },
    -- a service with `variants` gets one of them at random each time it starts (weight = how
    -- often): pull the dents out of a panel, or replace a part that is beyond saving
    repair_body = {
        variants = {
            -- paintless dent repair: the line board shows the dent, glue tab + slide hammer pull it
            -- flat, high spots tapped down
            { weight = 5, steps = { { game = 'pdr', category = 'door', label = 'svc_step_dent_door' } } },
            -- crumpled bumper: old one unbolted, new one fitted
            { weight = 2, steps = {
                { game = 'bolts', category = 'front_bumper', label = 'svc_step_bumper_off' },
                { game = 'fit', category = 'front_bumper', label = 'svc_step_bumper_on' }
            } },
            { weight = 1, steps = { { game = 'fit', category = 'fenders', label = 'svc_step_fender' } } },
            { weight = 1, steps = { { game = 'fit', category = 'hood', label = 'svc_step_hood' } } },
            -- a rusted-through sill: a steel patch welded in
            { weight = 1, steps = { { game = 'welding', category = 'frame', label = 'svc_step_weld' } } }
        }
    },
    oil_change = {
        -- the real thing: raise the car on a lift, drain pan + drain plug + old
        -- oil out underneath, then lower it, pour fresh oil in through a funnel
        -- and check the dipstick (hood side)
        { game = 'oildrain', label = 'svc_step_drain', underside = true, engineOff = false },
        { game = 'oilfill', category = 'engine', label = 'svc_step_refill', lowered = true, engineOff = false }
    },
    brake_service = {
        -- full pad swap at the car: wheel off, caliper bolts out, caliper off, old pads out,
        -- piston pushed back, new pads in, caliper on and torqued, a spray of cleaner, wheel on
        { game = 'brakepads', category = 'brakes', label = 'svc_step_pads' }
    },
    tire_change = {
        -- full tire swap: nuts off, wheel to the tire machine, old tire
        -- stripped, new one mounted and inflated, wheel back on and torqued in a star pattern
        { game = 'tirechange', category = 'tires', label = 'svc_step_tires' }
    },
    -- ceramic upgrade: same pad swap, but with the ceramic kit; the car keeps it for good
    ceramic_brakes = {
        -- the same job with the ceramic pads ('brakes_ceramic' tells the game which pads)
        { game = 'brakepads', category = 'brakes_ceramic', label = 'svc_step_ceramic' }
    },
    wash = {
        -- no minigame: a progress bar while the mechanic wipes the car down with a sponge
        { duration = 10000, anim = 'wash', label = 'svc_step_wash' }
    },
    -- old battery out (terminals off, clamp loose), new one in and wired up
    battery_replace = {
        { game = 'battery', category = 'engine', label = 'svc_step_battery', engineOff = true }
    },
    -- like the oil change: on the lift, open the radiator's drain tap and let the old coolant
    -- out into the bucket; then lowered, pour the fresh coolant into the expansion tank
    coolant_flush = {
        { game = 'oildrain', category = 'coolant', label = 'svc_step_coolant_drain', underside = true, engineOff = true },
        { game = 'oilfill', category = 'coolant', label = 'svc_step_coolant_refill', lowered = true, engineOff = true }
    },
    -- on the lift: the gearbox out on the transmission jack, a new clutch fitted with the alignment
    -- tool and its pressure plate torqued in a star, the gearbox back up and bolted
    gearbox_service = {
        { game = 'gearbox', category = 'transmission', label = 'svc_step_clutch', underside = true }
    }
}

-- Vehicles worked on without a lift: the steps marked `underside` above (oil and coolant drain,
-- clutch service) are done kneeling next to the vehicle instead. A vehicle needs no lift when its
-- class OR its model is listed.
Config.NoLift = {
    -- GTA vehicle classes: 8 = motorcycles (they stand high enough, like in real life)
    classes = {
        [8] = true
    },
    -- model names (the spawn names), e.g. 'phantom', 'firetruk', 'mule'
    models = {
        -- 'phantom',
    }
}

--- The step list of a service. One with `variants` gets a variant picked by weight; pass the
--- returned index back in to get the same list again (server and client must agree)
function Config.ServiceSteps(serviceId, variant)
    local entry = Config.ServiceTasks[serviceId]
    if type(entry) ~= 'table' then return nil end
    local variants = entry.variants
    if type(variants) ~= 'table' then return entry, nil end
    variant = tonumber(variant)
    if not (variant and variants[variant]) then
        local total = 0
        for i = 1, #variants do total += variants[i].weight or 1 end
        local roll = math.random() * total
        variant = #variants
        for i = 1, #variants do
            roll -= variants[i].weight or 1
            if roll <= 0 then
                variant = i
                break
            end
        end
    end
    return variants[variant].steps, variant
end

-- Inventory items a service uses up, by vehicle class. The mechanic collects them at the
-- workshop parts storage before the first step (missing ones are pulled from the stash) and
-- they are consumed when the first step is done.
--   byClass keys are the group names from Config.TuningParts.classGroups ('super', 'suv',
--   'motorcycle', ...) or the numeric GetVehicleClass id; 'default' covers everything else.
--   A class row set to false, or a service with no entry, needs nothing.
-- Config.TuningParts.enabled / devMode apply here too: with devMode on nothing is required,
-- checked or consumed.
Config.ServiceParts = {
    repair_engine = {
        default = { { item = 'engine_kit', amount = 1 }, { item = 'spark_plug', amount = 4 } },
        byClass = {
            super = { { item = 'engine_kit_race', amount = 1 }, { item = 'spark_plug', amount = 8 } },
            openwheel = { { item = 'engine_kit_race', amount = 1 }, { item = 'spark_plug', amount = 8 } },
            sports = { { item = 'engine_kit', amount = 1 }, { item = 'spark_plug', amount = 6 } },
            motorcycle = { { item = 'engine_kit', amount = 1 }, { item = 'spark_plug', amount = 2 } },
            industrial = { { item = 'engine_kit', amount = 2 }, { item = 'spark_plug', amount = 8 } },
            commercial = { { item = 'engine_kit', amount = 2 }, { item = 'spark_plug', amount = 8 } },
            cycle = false
        }
    },
    repair_body = {
        default = { { item = 'body_panel', amount = 2 } },
        byClass = {
            super = { { item = 'body_panel', amount = 3 } },
            suv = { { item = 'body_panel', amount = 3 } },
            van = { { item = 'body_panel', amount = 3 } },
            industrial = { { item = 'body_panel', amount = 4 } },
            commercial = { { item = 'body_panel', amount = 4 } },
            motorcycle = { { item = 'body_panel', amount = 1 } },
            cycle = { { item = 'body_panel', amount = 1 } }
        }
    },
    oil_change = {
        default = { { item = 'engine_oil', amount = 1 }, { item = 'oil_filter', amount = 1 } },
        byClass = {
            industrial = { { item = 'engine_oil', amount = 2 }, { item = 'oil_filter', amount = 1 } },
            commercial = { { item = 'engine_oil', amount = 2 }, { item = 'oil_filter', amount = 1 } },
            cycle = false
        }
    },
    -- faster cars need better pads: sport pads on sporty classes, sport pads plus fresh
    -- discs on the exotic ones
    brake_service = {
        default = { { item = 'brake_pads', amount = 1 } },
        byClass = {
            muscle = { { item = 'brake_pads_sport', amount = 1 } },
            sports_classic = { { item = 'brake_pads_sport', amount = 1 } },
            sports = { { item = 'brake_pads_sport', amount = 1 } },
            super = { { item = 'brake_pads_sport', amount = 1 }, { item = 'brake_discs', amount = 1 } },
            openwheel = { { item = 'brake_pads_sport', amount = 1 }, { item = 'brake_discs', amount = 1 } }
        }
    },
    -- same for rubber: standard, sport or performance tires depending on the class
    tire_change = {
        default = { { item = 'tire_standard', amount = 4 } },
        byClass = {
            muscle = { { item = 'tire_sport', amount = 4 } },
            sports_classic = { { item = 'tire_sport', amount = 4 } },
            sports = { { item = 'tire_sport', amount = 4 } },
            super = { { item = 'tire_performance', amount = 4 } },
            openwheel = { { item = 'tire_performance', amount = 4 } },
            motorcycle = { { item = 'tire_standard', amount = 2 } },
            cycle = { { item = 'tire_standard', amount = 2 } },
            industrial = { { item = 'tire_standard', amount = 6 } },
            commercial = { { item = 'tire_standard', amount = 6 } }
        }
    },
    -- the upgrade itself is configured in Config.Maintenance.ceramicBrakes
    ceramic_brakes = {
        default = { { item = 'ceramic_brake_kit', amount = 1 } }
    },
    battery_replace = {
        default = { { item = 'car_battery', amount = 1 } },
        byClass = { cycle = false }
    },
    coolant_flush = {
        default = { { item = 'coolant', amount = 2 } },
        byClass = {
            industrial = { { item = 'coolant', amount = 4 } },
            commercial = { { item = 'coolant', amount = 4 } },
            cycle = false
        }
    },
    gearbox_service = {
        default = { { item = 'transmission_kit', amount = 1 } },
        byClass = {
            super = { { item = 'transmission_kit_race', amount = 1 } },
            openwheel = { { item = 'transmission_kit_race', amount = 1 } },
            cycle = false
        }
    }
}

--- Parts one service needs on this vehicle class; always a fresh list (empty in dev mode)
function Config.ServiceParts.resolve(serviceId, vehicleClass)
    local tuning = Config.TuningParts
    if not tuning or not tuning.enabled or tuning.devMode then return {} end
    local rule = Config.ServiceParts[serviceId]
    if type(rule) ~= 'table' then return {} end

    local classId = tonumber(vehicleClass)
    local group = classId and tuning.classGroups[classId]
    local list
    if type(rule.byClass) == 'table' then
        if group ~= nil then list = rule.byClass[group] end
        if list == nil and classId then list = rule.byClass[classId] end
    end
    if list == nil then list = rule.default end
    if type(list) ~= 'table' then return {} end

    local out = {}
    for i = 1, #list do
        local part = list[i]
        if type(part) == 'table' and type(part.item) == 'string' then
            out[#out + 1] = { item = part.item, amount = math.max(1, math.floor(tonumber(part.amount) or 1)) }
        end
    end
    return out
end
