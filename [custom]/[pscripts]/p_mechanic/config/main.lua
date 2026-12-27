Config = {}

-- Language: set once for every pScripts resource in p_bridge/config.lua (Config.Language).
-- Bundled: en, pl, de, es, fr, it, pt-br, tr, cs, nl, ru. A code with no locales/<code>.json
-- falls back to English, and any text missing from a translation is shown in English.
do
    local aliases = { pt = 'pt-br', br = 'pt-br', ['pt_br'] = 'pt-br', cz = 'cs' }
    local lang = Bridge and Bridge.Config and Bridge.Config.Language
    lang = type(lang) == 'string' and lang:lower() or 'en'
    lang = aliases[lang] or lang
    if not LoadResourceFile(GetCurrentResourceName(), ('locales/%s.json'):format(lang)) then lang = 'en' end
    Config.Language = lang
end
lib.locale(Config.Language)
-- ox_lib's own language menu switches every resource to its choice: keep p_bridge's
AddEventHandler('ox_lib:setLocale', function() lib.locale(Config.Language) end)

---@class Config.Jobs: Record<jobName: string, MechanicJob>
---@class MechanicJob
---@field label string [Business name shown on the tablet, invoices and documents]
---@field bossGrades number[] [These grades can do everything and set up the permissions of every other grade in the tablet (Management > Permissions)]
---@field tuning? string[] [Specialised shop: only these tuning menu sections - 'performance', 'exterior', 'interior', 'wheels', 'stance', 'colors' (nil = all)]
---@field services? string[] [Specialised shop: only these services, ids from Config.Services in config/catalog.lua (nil = all)]
-- Every job listed here is a mechanic job. Which job(s) work at a workshop is set in
-- Config.EnabledMaps below (or in the map file itself: maps/*.lua -> jobs).
Config.Jobs = {
    ['mechanic'] = {
        label = "Benny's Original Motor Works",
        bossGrades = { 3, 4 }
    },
    -- ['mechanic2'] = {
    --     label = 'Los Santos Customs',
    --     bossGrades = { 4 }
    -- },
    -- Specialised shops: `tuning` / `services` limit what the job sells and does (customers of
    -- the workshop see only that too). Left out = everything.
    -- ['mags'] = {
    --     label = 'Mag Shop',
    --     bossGrades = { 3 },
    --     tuning = { 'wheels', 'stance' },
    --     services = { 'tire_change', 'wash' }
    -- },
    -- ['paint'] = {
    --     label = 'Paint Shop',
    --     bossGrades = { 3 },
    --     tuning = { 'colors' },
    --     services = {}
    -- },
}

-- Tuning menu: categories or whole sections hidden for every workshop, e.g. { 'nitro', 'hydraulics' }
-- or { 'interior' } (ids as in the lists below)
Config.HiddenTuning = {}

-- The tuning menu section of every category (used by Config.Jobs[...].tuning)
local TUNING_SECTIONS = {
    performance = { 'engine', 'transmission', 'brakes', 'suspension', 'armor', 'hydraulics', 'turbo', 'ecu', 'engine_swap', 'nitro', 'drift_chip', 'exhaust_type', 'intake_type', 'drivetrain' },
    exterior = {
        'spoiler', 'front_bumper', 'rear_bumper', 'side_skirts', 'exhaust', 'frame', 'grille', 'hood', 'fenders', 'fenders_right',
        'roof', 'livery', 'plate_vanity', 'plate_holder', 'trunk', 'engine_block', 'air_filter', 'struts', 'arch_cover', 'aerials',
        'exterior_trim', 'tank', 'windows', 'horn', 'headlights', 'neon', 'window_tint', 'plate'
    },
    interior = { 'interior_trim', 'ornaments', 'dashboard', 'dial_design', 'door_speakers', 'seats', 'steering_wheel', 'shifter', 'plaques', 'speakers', 'interior_color', 'dashboard_color' },
    wheels = { 'rims', 'rims_rear', 'tires', 'wheel_color', 'tyre_smoke' },
    stance = { 'stance' },
    colors = { 'primary_color', 'secondary_color', 'pearlescent', 'chameleon' }
}
local CATEGORY_SECTION = {}
for section, list in pairs(TUNING_SECTIONS) do
    for i = 1, #list do CATEGORY_SECTION[list[i]] = section end
end
-- vehicle extras (extra_0 ... extra_20) sit in exterior
for id = 0, 20 do CATEGORY_SECTION['extra_' .. id] = 'exterior' end

--- Is this tuning category (or its section) hidden by Config.HiddenTuning?
function Config.TuningHidden(id)
    local section = TUNING_SECTIONS[id] and id or CATEGORY_SECTION[id]
    for _, hidden in ipairs(Config.HiddenTuning or {}) do
        if hidden == id or hidden == section then return true end
    end
    return false
end

--- Does the job sell this tuning section/category ('tuning') or do this service ('services')?
function Config.JobAllows(jobName, kind, id)
    if kind == 'tuning' and Config.TuningHidden(id) then return false end
    local job = jobName and Config.Jobs[jobName]
    local list = job and job[kind]
    if type(list) ~= 'table' then return true end
    if kind == 'tuning' and not TUNING_SECTIONS[id] then id = CATEGORY_SECTION[id] end
    for i = 1, #list do
        if list[i] == id then return true end
    end
    return false
end

-- Mechanic minigames: mistakes allowed before a round starts over. nil = each game's own
-- (2-3); a number (e.g. 5) sets it for every minigame that counts mistakes
Config.Minigames = {
    mistakes = nil
}

-- The car HUD (nitrous, oil, brakes, engine wear, launch control): every player can move,
-- resize and hide it with this command; their choice is kept on their own PC
Config.CarHud = {
    command = 'carhud',
    -- false = hidden until the player turns it on with the command above
    enabled = true,
    -- where it starts for players who never moved it: its top-left corner as a share of the
    -- screen (0.0 - 1.0) and its size (0.6 - 2.0)
    default = { x = 0.17, y = 0.9, scale = 1.0 }
}

-- Who gets what from a job a customer paid for. The money always lands on the workshop account
-- first and the shares below are paid out of it; what is left is the workshop's.
-- For the kinds switched on here it replaces Config.Progression.commission
Config.PayoutSplit = {
    enabled = false,
    kinds = {
        tuning = true,          -- tuning menu, paid by the customer
        tuning_order = true,    -- tuning orders
        invoice = false,        -- tablet invoices
        contract = false        -- fleet contracts
    },
    mechanic = 20,              -- % for the mechanic who did the job
    account = 'bank',           -- the mechanic's 'bank' or 'cash'
    -- other society accounts, e.g. a tax for the DOJ (job name, %)
    societies = {
        { job = 'doj', percent = 10 }
    }
}

-- Map files from the maps/ folder to activate (by map id), and the job(s) working there:
--   'bennys'                                          -> the jobs written in maps/bennys.lua
--   { map = 'larry', jobs = { 'mechanic' } }          -> these jobs instead (replace the map file's)
--   { map = 'larry', jobs = { 'mechanic', 'mechanic2' } } -> a shared workshop: every job keeps its
--                                                          own money, parts, stash and orders
-- Every job used must be listed in Config.Jobs above.
Config.EnabledMaps = {
    { map = 'bennys', jobs = { 'mechanic' } },
    { map = 'larry', jobs = { 'mechanic' } },
}

Config.VehicleClasses = setmetatable({}, {
    __index = function(_, class)
        return locale(('veh_class_%s'):format(class)) or ''
    end
})
