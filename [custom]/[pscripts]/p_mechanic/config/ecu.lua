Config.Ecu = {
    enabled = true,

    -- how a car gets its map:
    --  'pc'   -> the real job: take the ECU out of the engine bay (target on the car), carry it
    --            to a workshop PC (maps/*.lua -> ecuPcs), plug it in, unlock it, map it in the
    --            tuner software and write it, then fit it back into the car
    --  'menu' -> the old way: Stage 1/2/3 bought in the tuning menu and flashed on the spot
    workflow = 'pc',

    -- 'pc' workflow: what writing a map costs the business: base + per % of power gained
    pricing = { base = 1500, perPercent = 450 },

    pc = {
        -- the ECU in the mechanic's hands and on the desk (falls back to a parts box)
        ecuProp = 'prop_ecu',
        -- how the unit sits in the right hand while carried (no carry animation): offset from
        -- the hand bone in metres and rotation in degrees. Line it up live with
        -- /mdev ecu.carry x y z rx ry rz while holding a unit, then copy the values here
        carryOffset = vec3(0.16, 0.02, -0.02),
        carryRotation = vec3(0.0, 0.0, 90.0),
        -- security unlock on the PC (match your key to the ECU's challenge, one round per level).
        -- difficulty = 'easy' | 'normal' | 'hard' | 'expert' picks a preset; any key below that
        -- you uncomment overrides that part of it:
        --   easy   8/12/16 bits, short scramble, match bars, no limits
        --   normal 12/16/20 bits, longer scramble, match bars, no limits
        --   hard   16/20/24 bits, no match bars, 25 moves per round
        --   expert 20/24/32 bits, no match bars, 20 moves per round, 3 minutes in total
        unlock = {
            difficulty = 'normal',
            minSeconds = 8,         -- anti-cheat: the server refuses an unlock faster than this after
                                    -- plugging the unit in (raise it for harder presets)
            -- rounds = {                      -- key length in bits (4-32, multiple of 4) and the
            --     { bits = 12, ops = { 'rol', 'ror', 'inv' } },          -- buttons the key generator
            --     { bits = 20, ops = { 'rol', 'ror', 'inv', 'rev' } }    -- offers: rol/ror shift,
            -- },                                                         -- inv invert, rev mirror
            -- scramble = 1.0,     -- how far the key starts from the answer (2.0 = twice as far)
            -- showMatches = true, -- green per-bit match bars + "x of y match" (false = much harder)
            -- maxMoves = 0,       -- moves per round before the ECU sends a new challenge (0 = no limit)
            -- timeLimit = 0       -- seconds for all rounds; running out starts over (0 = no limit)
        },
        -- workbench jobs taking the unit out / putting it back (1-3)
        removeDifficulty = 2,
        installDifficulty = 2,
        -- anti-cheat: the server refuses a removal / fitting finished faster than this after it
        -- started (the real job takes longer; developers with /mdev are exempt)
        jobMinSeconds = 6,
        -- the workshop PC spawned at every station. The desk stands on the station point,
        -- turned so its long side faces the mechanic. Everything else is placed from the
        -- middle of the desk top, measured on the real model: offset x = along the desk
        -- (+ right), y = towards the back (+ away from the mechanic), z = height above the
        -- top (0 = standing on it). rotation = degrees on top of the station heading;
        -- screen = the prop the live DUI is drawn on
        desk = 'prop_office_desk_01',
        props = {
            { model = 'prop_monitor_w_large', offset = vec3(0.0, 0.18, 0.0), rotation = 0.0, screen = true },
            { model = 'prop_pc_02a', offset = vec3(0.62, 0.12, 0.0), rotation = 0.0 },
            { model = 'prop_keyboard_01b', offset = vec3(0.0, -0.14, 0.0), rotation = 0.0 },
            { model = 'prop_cs_mouse_01', offset = vec3(0.3, -0.14, 0.0), rotation = 0.0 }
        },
        -- where the ECU lies on the desk while it is plugged in (same measure as the props)
        benchOffset = vec3(-0.55, 0.0, 0.0),
        -- how far in front of the desk's front edge the mechanic stands (m)
        userDistance = 0.45,
        -- live picture of the screen on the monitor for everyone around (same as the tablet)
        mirror = {
            enabled = true,
            distance = 12.0,
            resolution = { 1920, 1080 },
            -- where the picture sits on the monitor; tune it live with /ecupcscreen while looking
            -- at a PC somebody else is using, then copy the printed values here
            screenWidth = 0.94,   -- share of the monitor's width covered by the picture
            aspect = 1.6,         -- width / height of the panel (prop_monitor_w_large is 16:10)
            offsetX = 0.010,        -- move the picture sideways (m)
            offsetZ = 0.003,       -- move the picture up (m)
            surfaceOffset = -0.015 -- out from the front face (m)
        },
        -- a map past this engine risk (0-100) knocks: the engine wears while driven hard
        wearRisk = 70,
        wearPerSecond = 2.0       -- engine health lost per second at full throttle and 100 risk
    },

    -- 'menu' workflow: remap stages; society pays the map cost when flashing; gains apply to
    -- engine power and torque while driving
    stages = {
        [1] = { price = 8000, gain = 1.12, label = 'Stage 1' },
        [2] = { price = 15000, gain = 1.22, label = 'Stage 2' },
        [3] = { price = 25000, gain = 1.35, label = 'Stage 3' }
    },
    stockPrice = 500,          -- flashing back to the stock map
    flashDuration = 12000,     -- ms the ECU write takes

    -- hardware that must be installed on the car before a map can be flashed
    -- turbo = turbo toggle, exhaust = any exhaust upgrade, engineLevel = engine mod index
    requirements = {
        [2] = { turbo = true, exhaust = true },
        [3] = { turbo = true, exhaust = true, engineLevel = 2 }
    },

    -- pops & bangs (needs stage 1+ and pops on the map): the sound is the game's own exhaust pops,
    -- these time the flames. Lifting off at revs burbles until the revs are down, flat-out upshifts
    -- crack, downshifts blip, the limiter and launch control cut
    popBurst = {
        -- a lift-off from these revs (0-1) opens with one huge bang and a few smaller ones...
        bigBangRpm = 0.68,
        followBangs = { 1, 2, 4 }, -- ...this many at most, per map intensity I / II / III
        minRpm = 0.45,        -- below these revs (0-1) nothing pops, an overrun burst dies out here
        shiftRpm = 0.7,        -- an upshift only cracks from these revs
        -- the game's own exhaust pops on shifts: right after an upshift's new gear is in, the pedal
        -- is shut shiftHoldMs - the game pops on that lift (longer = surer pops, a touch slower
        -- pull); a downshift blips it open blipMs at blipThrottle (0-1), then shuts it
        shiftHoldMs = 120,
        blipMs = 170,
        blipThrottle = 1.0,
        limiterRpm = 0.97,     -- at these revs, flat out, the limiter cuts...
        limiterHold = 450,     -- ...once held there this long (ms): a normal upshift only touches them
        burbleMs = 1800,       -- ms a full overrun burst lasts from the limiter in 3rd on a II map...
        gearLength = { 0.7, 0.6, 0.8, 1.0, 1.2, 1.4, 1.5 }, -- ...x this: free-revving, 1st, 2nd... (the road holds the revs up in a high gear)
        mapLength = { 0.55, 1.0, 1.5 }, -- ...x this for map intensity I / II / III
        bangChance = { 0.1, 0.4, 0.75 }, -- chance per map intensity that a hard lift-off opens with a bang
        heatUp = 7.0,          -- seconds flat out at the limiter to get the exhaust hot
        coolDown = 25.0        -- how slowly it cools (s)
    },
    -- per engine type: gap = pause between pops (x the normal rhythm: low = rapid-fire crackle),
    -- pops = how long a burble lasts
    popRhythm = {
        i4     = { gap = 0.85, pops = 1.0 },
        vtec   = { gap = 0.75, pops = 1.1 },
        i6     = { gap = 0.9, pops = 1.0 },
        rotary = { gap = 0.5, pops = 1.6 },
        flat6  = { gap = 0.8, pops = 1.1 },
        v6     = { gap = 0.95, pops = 1.0 },
        v8     = { gap = 1.3, pops = 0.85 },
        big    = { gap = 1.15, pops = 0.9 }
    },

    -- flame look (the on/off per car still comes from the ECU settings in the tuning menu). The game's own
    -- exhaust fire is used for every flame: it cannot be recoloured
    flameSize = 1.0,           -- size of every exhaust flame: 1.0 = the game's own backfire flame
    flameIntensity = 0.5,      -- 0-1: how often the hits show fire (0 = almost never, 1 = every bang
                               -- and a good part of the pops, the sustained flame every time)
    bigFlame = {
        enabled = false,       -- a long nitrous-style jet after a hard lift-off at high rpm (the game
                               -- has nothing like it: off for the game's own look)
        duration = 2000,       -- ms the flame keeps burning before it fades out
        scale = 0.6            -- size of the looped flame (x flameSize)
    },
    -- what a remap (and a swapped engine) does on the road. The top speed a tuned car reaches is the
    -- dyno's: its stock top speed x (1 + extra gain x Config.Dyno.gainToTopSpeed) - raise that one for
    -- faster tuned cars. Nitrous may go past it by Config.Nitro.topSpeedBoost while the shot burns
    road = {
        capTopSpeed = true,    -- false = no cap: the game's power multiplier alone decides (can run away)
        fadeFrom = 0.8,        -- full extra power up to this share of the top speed (0-1)...
        keepAtTop = 0.8,       -- ...then it eases off to this share of the extra power at the top speed
        limiterBonus = 1.03    -- top speed x this when the map took the factory speed limiter off
    },
    -- launch control ECU option: standing still, throttle pinned with the brake (or the handbrake)
    -- held, the revs sit at the map's launch rpm; letting go gives a torque kick off the line
    launch = {
        kick = 1.4,            -- torque x this right after the brake comes off...
        kickMs = 2000,         -- ...for this long (ms)
        handbrake = true       -- the handbrake arms it too, not only the brake
    },
    -- anti-lag ECU option (needs the turbo): shutting the throttle keeps the engine firing into the
    -- exhaust so the turbine keeps spinning. Bangs on overrun, a kick when the throttle comes back
    antilag = {
        minRpm = 0.3,          -- below these revs (0-1) it stops firing
        maxMs = 3500,          -- how long one lift-off keeps it firing
        shotMs = { 130, 260 }, -- ms between the bangs
        kick = 1.12,           -- torque x this when the throttle comes back while it is firing...
        kickMs = 1200,         -- ...for this long (ms)
        wearPerSecond = 3.0,   -- engine health lost per second while it fires
        risk = 12              -- added to the map's engine risk
    },
    -- turbo sounds on every car with the turbo mod; the bank is built by tools/build_turbo_bank.js
    turbo = {
        enabled = true,
        bank = 'dlc_mechturbo/mechturbo',
        set = 'mechturbo_soundset',
        boostFromRpm = 0.3,    -- revs (0-1) where the turbo starts making boost
        spoolTime = 0.9,       -- seconds to full boost on the smallest turbine
        dropTime = 0.25,       -- seconds it takes to fall off with the throttle shut
        spoolFrom = 0.25,      -- the wind-up whistle plays when the boost passes this...
        spoolCooldown = 2500,  -- ...at most this often (ms)
        gateAt = 0.92,         -- the wastegate chirps at this boost
        blowOffFrom = 0.4,     -- shutting the throttle above this boost vents it
        sizes = { 0.4, 0.9 },  -- ECU map boost (bar) where the turbine is medium, then big
        flutterChance = { 0.45, 0.3, 0.2 } -- per turbine size: chatter instead of venting
    }
}

-- ===== ECU maps (mirror of web/src/components/ecupc/ecuModel.ts, keep both in step) =====

local function clamp(v, min, max)
    v = tonumber(v) or 0
    if v ~= v then v = 0 end
    return math.max(min, math.min(max, v))
end

local function round(v) return math.floor(v + 0.5) end

--- The map as the server keeps it: every field clamped, nothing unknown
function Config.Ecu.sanitizeMap(map)
    if type(map) ~= 'table' then return nil end
    local color
    if type(map.flameColor) == 'table' then
        local r, g, b = tonumber(map.flameColor[1]), tonumber(map.flameColor[2]), tonumber(map.flameColor[3])
        if r and g and b then color = { round(clamp(r, 0, 255)), round(clamp(g, 0, 255)), round(clamp(b, 0, 255)) } end
    end
    return {
        boost = round(clamp(map.boost, 0, 1.6) * 100) / 100,
        timing = round(clamp(map.timing, -4, 8) * 10) / 10,
        fuel = round(clamp(map.fuel, -10, 15)),
        revLimit = round(clamp(map.revLimit, -500, 1500) / 100) * 100,
        throttle = round(clamp(map.throttle, 0, 100)),
        launch = map.launch == true,
        launchRpm = round(clamp(map.launchRpm, 2500, 7000) / 100) * 100,
        antilag = map.antilag == true,
        speedLimiter = map.speedLimiter == true,
        pops = map.pops == true,
        intensity = round(clamp(map.intensity, 1, 3)),
        flames = map.flames == true and map.pops == true,
        flameColor = color
    }
end

--- Boost the hardware takes safely (bar over stock)
local function safeBoost(hw)
    if not hw.turbo then return 0 end
    return 0.6 + math.max(0, (tonumber(hw.engineLevel) or -1) + 1) * 0.15
end

--- Power and risk of a map on this hardware: { gain, percent, risk, stage, afr }
function Config.Ecu.evaluate(map, hw)
    hw = type(hw) == 'table' and hw or {}
    local exhaust = tonumber(hw.exhaust) or -1
    local boost = hw.turbo and clamp(map.boost, 0, 1.6) or 0
    local timing = clamp(map.timing, -4, 8)
    local fuel = clamp(map.fuel, -10, 15)
    local rev = clamp(map.revLimit, -500, 1500)

    local pct = 0
    pct = pct + boost * 16
    pct = pct + timing * 1.4
    local function fuelPower(f) return math.max(0, 3 - math.abs(f - 5) * 0.45) end
    pct = pct + fuelPower(fuel) - fuelPower(0)
    pct = pct + math.max(0, rev) / 1500 * 3
    if exhaust >= 0 and pct > 0.5 then pct = pct + math.min(4, 1.5 + exhaust * 0.8) end
    pct = clamp(pct, -10, 45)

    local risk = 0
    risk = risk + math.max(0, timing - 4) * 9
    risk = risk + math.max(0, -fuel) * 4
    risk = risk + math.max(0, boost - safeBoost(hw)) * 70
    risk = risk + math.max(0, rev - 800) / 100 * 3
    risk = risk - math.max(0, fuel - 5) * 1.5
    if boost > 0.2 and exhaust < 0 then risk = risk + 10 end
    if map.antilag and hw.turbo then risk = risk + (Config.Ecu.antilag.risk or 0) end
    risk = clamp(round(risk), 0, 100)

    local percent = round(pct)
    local stage = percent >= 30 and 3 or percent >= 18 and 2 or percent >= 6 and 1 or 0
    local afr = round((14.7 - fuel * 0.12 - boost * 1.4) * 10) / 10
    return { gain = 1 + pct / 100, percent = percent, risk = risk, stage = stage, afr = afr }
end

--- Parts the car lacks for a map of this stage (Config.Ecu.requirements): a list of
--- 'turbo' | 'exhaust' | 'engine'; empty when the hardware takes the map
function Config.Ecu.missingHardware(stage, hw)
    local reqs = Config.Ecu.requirements and Config.Ecu.requirements[stage]
    local missing = {}
    if not reqs then return missing end
    hw = type(hw) == 'table' and hw or {}
    if reqs.turbo and not hw.turbo then missing[#missing + 1] = 'turbo' end
    if reqs.exhaust and (tonumber(hw.exhaust) or -1) < 0 then missing[#missing + 1] = 'exhaust' end
    if reqs.engineLevel and (tonumber(hw.engineLevel) or -1) < reqs.engineLevel then missing[#missing + 1] = 'engine' end
    return missing
end

--- What writing this map costs the business
function Config.Ecu.price(result)
    local p = Config.Ecu.pricing or { base = 0, perPercent = 0 }
    return round(p.base + math.max(0, result.percent) * p.perPercent)
end
