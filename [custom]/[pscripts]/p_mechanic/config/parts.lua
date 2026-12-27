-- Parts needed to install tuning. Every cart item resolves to a list of inventory items the
-- mechanic must physically hold before that item can be installed. Nothing is conjured up at
-- the storage point any more: "Collect parts from storage" checks the mechanic's inventory and
-- pulls whatever is missing out of the workshop parts stash (the one deliveries land in). When
-- the stash is short as well, the task cannot continue until the parts are ordered.
--
-- Lookup order for a cart item (first match wins):
--   1. categories[category].byClassLevel[classGroup or classId][level]
--   2. categories[category].byClass[classGroup or classId]
--   3. categories[category].byLevel[level]
--   4. categories[category].items
--   5. fallback
--   categories[category] = false           -> the item needs no parts at all
--   categories[category] = function(entry, classGroup, level, classId) -> list
--
-- 'level' is the variant index of the mod (engine_2 -> 2 = third variant), the wheel type for
-- rims, or 0 for colours, resprays, custom colours and stance. Level tables fall back to the
-- highest defined level below the requested one, so { [0] = ..., [2] = ... } covers levels 0-1
-- with the first entry and 2+ with the second. 'default' is used when nothing matches.
-- Every list entry is { item = '<inventory item name>', amount = n }.
--
-- Items referenced below that ship with no inventory definition must be created in
-- your inventory's items (any inventory supported by p_bridge, see INSTALL/ITEMS; names are free
-- to change here, only the names matter).
Config.TuningParts = {
    enabled = true,

    -- DEV MODE: no item is required for any install. Every mod resolves to an empty parts
    -- list, so the "collect parts" step disappears, nothing is checked in the inventory or
    -- pulled from the stash and nothing is consumed. For testing only; a warning is printed
    -- on start while it is on.
    devMode = false,

    -- jobs take their parts from the mechanic's own inventory. true = the parts list (K) also shows
    -- how many the workshop parts stash holds, as a hint where to get them (nothing is taken from it)
    takeFromStash = false,
    -- key that opens the required parts panel under the task list (players can rebind it); a
    -- long list comes in pages of listPageSize: the key shows the next page, after the last it closes
    listKey = 'K',
    listPageSize = 6,
    -- refresh the panel counts this often while it is open (ms)
    listRefresh = 3000,

    -- used for any category without its own rule
    fallback = { { item = 'mechanic_parts', amount = 1 } },

    -- vehicle class id -> group name; rules can key on either
    classGroups = {
        [0] = 'compact', [1] = 'sedan', [2] = 'suv', [3] = 'coupe', [4] = 'muscle',
        [5] = 'sports_classic', [6] = 'sports', [7] = 'super', [8] = 'motorcycle', [9] = 'offroad',
        [10] = 'industrial', [11] = 'utility', [12] = 'van', [13] = 'cycle', [14] = 'boat',
        [15] = 'helicopter', [16] = 'plane', [17] = 'service', [18] = 'emergency', [19] = 'military',
        [20] = 'commercial', [21] = 'train', [22] = 'openwheel'
    },

    categories = {
        -- ===== drivetrain ==================================================================
        engine = {
            byLevel = {
                [0] = { { item = 'engine_kit', amount = 1 }, { item = 'spark_plug', amount = 4 } },
                [1] = { { item = 'engine_kit', amount = 1 }, { item = 'spark_plug', amount = 4 }, { item = 'air_filter', amount = 1 } },
                [2] = { { item = 'engine_kit_stage2', amount = 1 }, { item = 'spark_plug', amount = 4 } },
                [3] = { { item = 'engine_kit_stage3', amount = 1 }, { item = 'spark_plug', amount = 4 } }
            },
            -- exotic blocks take the race kit from stage 3 on
            byClassLevel = {
                super = { [3] = { { item = 'engine_kit_race', amount = 1 }, { item = 'spark_plug', amount = 8 } } },
                openwheel = { [0] = { { item = 'engine_kit_race', amount = 1 } } }
            }
        },
        transmission = {
            byLevel = {
                [0] = { { item = 'transmission_kit', amount = 1 } },
                [2] = { { item = 'transmission_kit_race', amount = 1 } }
            }
        },
        turbo = {
            items = { { item = 'turbo_kit', amount = 1 } },
            byClass = { super = { { item = 'turbo_kit_race', amount = 1 } } }
        },
        engine_block = { items = { { item = 'engine_kit', amount = 1 } } },
        -- an ECU map is software: nothing to fetch. A swap needs the donor block itself.
        ecu = false,
        engine_swap = { items = { { item = 'engine_block', amount = 1 } } },
        -- nitrous: the kit, a full bottle for a refill, nothing to bring for the removal
        nitro = function(entry)
            if entry.option == 'nitro_refill' then return { { item = 'nitrous_bottle', amount = 1 } } end
            if entry.option == 'nitro_remove' then return {} end
            return { { item = 'nitrous_kit', amount = 1 } }
        end,
        -- drift chip: the module to plug in, nothing to bring for the removal
        drift_chip = function(entry)
            if entry.option == 'drift_chip_remove' then return {} end
            return { { item = 'drift_chip', amount = 1 } }
        end,
        air_filter = { items = { { item = 'air_filter', amount = 1 } } },
        -- an intake is fitted with a new filter, nothing to bring for the factory airbox
        intake_type = function(entry)
            if entry.option == 'intake_type_stock' then return {} end
            return { { item = 'air_filter', amount = 1 } }
        end,
        -- drivetrain swap: a transmission kit, also going back to the factory layout
        drivetrain = { items = { { item = 'transmission_kit', amount = 1 } } },
        exhaust = { items = { { item = 'exhaust_system', amount = 1 } } },
        -- a system on the car, nothing to bring for the factory one (it is on the shelf)
        exhaust_type = function(entry)
            if entry.option == 'exhaust_type_stock' then return {} end
            return { { item = 'exhaust_system', amount = 1 } }
        end,

        -- ===== chassis =====================================================================
        brakes = {
            byLevel = {
                [0] = { { item = 'brake_pads', amount = 1 } },
                [1] = { { item = 'brake_pads', amount = 1 }, { item = 'brake_discs', amount = 1 } },
                [2] = { { item = 'brake_kit_sport', amount = 1 }, { item = 'brake_fluid', amount = 1 } }
            }
        },
        suspension = {
            byLevel = {
                [0] = { { item = 'shock_absorber', amount = 2 } },
                [1] = { { item = 'shock_absorber', amount = 4 } },
                [2] = { { item = 'coilover_kit', amount = 1 } },
                [3] = { { item = 'coilover_kit', amount = 1 }, { item = 'control_arm', amount = 2 } }
            }
        },
        struts = { items = { { item = 'strut_brace', amount = 1 } } },
        stance = { items = { { item = 'coilover_kit', amount = 1 } } },
        hydraulics = { items = { { item = 'hydraulic_kit', amount = 1 } } },
        armor = { items = { { item = 'armor_plating', amount = 1 } } },

        -- ===== wheels ======================================================================
        rims = { items = { { item = 'rim_set', amount = 1 } } },
        rims_rear = { items = { { item = 'rim_set', amount = 1 } } },
        tires = {
            items = { { item = 'tire_standard', amount = 4 } },
            byClass = {
                super = { { item = 'tire_sport', amount = 4 } },
                sports = { { item = 'tire_sport', amount = 4 } },
                openwheel = { { item = 'tire_sport', amount = 4 } },
                motorcycle = { { item = 'tire_standard', amount = 2 } }
            }
        },
        wheel_color = { items = { { item = 'paint_can', amount = 1 } } },

        -- ===== electrics ===================================================================
        headlights = { items = { { item = 'xenon_kit', amount = 1 } } },
        neon = { items = { { item = 'neon_kit', amount = 1 } } },
        tyre_smoke = { items = { { item = 'smoke_kit', amount = 1 } } },
        horn = { items = { { item = 'horn_unit', amount = 1 } } },
        speakers = { items = { { item = 'speaker_set', amount = 1 } } },
        door_speakers = { items = { { item = 'speaker_set', amount = 1 } } },
        dial_design = { items = { { item = 'dash_cluster', amount = 1 } } },

        -- ===== body ========================================================================
        spoiler = { items = { { item = 'body_panel', amount = 1 } } },
        front_bumper = { items = { { item = 'body_panel', amount = 1 } } },
        rear_bumper = { items = { { item = 'body_panel', amount = 1 } } },
        side_skirts = { items = { { item = 'body_panel', amount = 2 } } },
        frame = { items = { { item = 'body_panel', amount = 1 } } },
        grille = { items = { { item = 'body_panel', amount = 1 } } },
        hood = { items = { { item = 'body_panel', amount = 1 } } },
        fenders = { items = { { item = 'body_panel', amount = 2 } } },
        fenders_right = { items = { { item = 'body_panel', amount = 2 } } },
        roof = { items = { { item = 'body_panel', amount = 1 } } },
        trunk = { items = { { item = 'body_panel', amount = 1 } } },
        arch_cover = { items = { { item = 'body_panel', amount = 2 } } },
        aerials = { items = { { item = 'body_panel', amount = 1 } } },
        exterior_trim = { items = { { item = 'body_panel', amount = 1 } } },
        tank = { items = { { item = 'body_panel', amount = 1 } } },
        windows = { items = { { item = 'body_panel', amount = 1 } } },
        plate = { items = { { item = 'plate_holder', amount = 1 } } },
        plate_holder = { items = { { item = 'plate_holder', amount = 1 } } },
        plate_vanity = { items = { { item = 'plate_holder', amount = 1 } } },

        -- ===== interior ====================================================================
        interior_trim = { items = { { item = 'interior_kit', amount = 1 } } },
        ornaments = { items = { { item = 'interior_kit', amount = 1 } } },
        seats = { items = { { item = 'interior_kit', amount = 1 } } },
        steering_wheel = { items = { { item = 'interior_kit', amount = 1 } } },
        interior_color = { items = { { item = 'paint_can', amount = 1 } } },
        dashboard_color = { items = { { item = 'paint_can', amount = 1 } } },

        -- ===== paint =======================================================================
        primary_color = { items = { { item = 'paint_can', amount = 2 } } },
        secondary_color = { items = { { item = 'paint_can', amount = 1 } } },
        pearlescent = { items = { { item = 'paint_can', amount = 1 } } },
        chameleon = { items = { { item = 'paint_can', amount = 3 } } },
        livery = { items = { { item = 'vinyl_wrap', amount = 1 } } },
        window_tint = { items = { { item = 'tint_film', amount = 1 } } }
    }
}

-- ===== resolver (shared by client and server) =============================================

local function copyList(list)
    local out = {}
    for i = 1, #list do
        local part = list[i]
        if type(part) == 'table' and type(part.item) == 'string' then
            out[#out + 1] = { item = part.item, amount = math.max(1, math.floor(tonumber(part.amount) or 1)) }
        end
    end
    return out
end

--- Highest defined level at or below the requested one, else the 'default' entry
local function pickLevel(tbl, level)
    if type(tbl) ~= 'table' then return nil end
    local best, bestLevel
    for key, value in pairs(tbl) do
        if type(key) == 'number' and key <= level and (not bestLevel or key > bestLevel) then
            best, bestLevel = value, key
        end
    end
    return best or tbl.default
end

--- Variant level of a cart item (see the header comment)
function Config.TuningParts.level(entry)
    local category, option = entry.category or '', entry.option or ''
    if category == 'rims' or category == 'rims_rear' then
        return tonumber(option:match('_(%d+)_%d+$')) or 0
    end
    if option:find('_custom$') or option:find('_remove$') then return 0 end
    return tonumber(option:match('_(%d+)$')) or 0
end

--- Parts one cart item needs on this vehicle class; always a fresh list
function Config.TuningParts.resolve(entry, vehicleClass)
    local cfg = Config.TuningParts
    if not cfg.enabled or cfg.devMode or type(entry) ~= 'table' then return {} end
    -- a mod taken back to the factory part: nothing to bring
    if (entry.option or ''):find('_stock$') then return {} end
    -- ceramic brakes (the last option of Brakes): their own kit
    if entry.option == 'brakes_ceramic' then return { { item = 'ceramic_brake_kit', amount = 1 } } end

    local classId = tonumber(vehicleClass)
    local group = classId and cfg.classGroups[classId] or 'default'
    local level = cfg.level(entry)
    local rule = cfg.categories[entry.category or '']

    if rule == false then return {} end
    if type(rule) == 'function' then
        local list = rule(entry, group, level, classId)
        return copyList(type(list) == 'table' and list or cfg.fallback)
    end

    local list
    if type(rule) == 'table' then
        local byClassLevel = rule.byClassLevel and (rule.byClassLevel[group] or rule.byClassLevel[classId or -1])
        list = pickLevel(byClassLevel, level)
        if not list and rule.byClass then
            list = rule.byClass[group] or rule.byClass[classId or -1]
        end
        if not list then list = pickLevel(rule.byLevel, level) end
        if not list then list = rule.items end
    end
    return copyList(list or cfg.fallback)
end

--- Sums the parts of several cart items: ordered array of { item, amount } plus a lookup map
function Config.TuningParts.aggregate(items, vehicleClass)
    local totals, order, qualities = {}, {}, {}
    if Config.TuningParts.devMode or not Config.TuningParts.enabled then return {}, totals end
    for i = 1, #items do
        local entry = items[i]
        local parts = type(entry.parts) == 'table' and entry.parts or Config.TuningParts.resolve(entry, vehicleClass)
        for p = 1, #parts do
            local part = parts[p]
            if not totals[part.item] then
                totals[part.item] = 0
                order[#order + 1] = part.item
            end
            totals[part.item] += part.amount
            qualities[part.item] = part.quality
        end
    end
    local list = {}
    for i = 1, #order do
        list[i] = { item = order[i], amount = totals[order[i]], quality = qualities[order[i]] }
    end
    return list, totals
end
