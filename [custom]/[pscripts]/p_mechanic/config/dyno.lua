-- Dyno: every figure is derived from the connected vehicle's real state (handling data,
-- performance mods, ECU map, engine swap, engine wear), so the same car measures the same
-- numbers run after run. The calibration values only scale the physics into spec-sheet
-- looking figures; they never add randomness.
Config.Dyno = {
    -- the physical run on a dyno bay (bays are placed per workshop in maps/*.lua -> dynos)
    run = {
        -- drive-on platform spawned at each bay; the lowered car-lift deck that ships with
        -- the resource by default. Put the name of a streamed roller-dyno prop here to use it
        platformModel = 'car_dyno_prop',
        bayRadius = 2.5,     -- how close to the bay's centre the vehicle has to be parked (m)
        -- a run like on a real roller dyno (about 30 s in total):
        strapMs = 2000,      -- strapped down, engine at idle, wheels still
        spinupMs = 5000,     -- rolling the drum up through the low gears to the start of the pull
        pullMs = 12000,      -- full throttle in the test gear, from pullStartRpm to the limiter
        limiterMs = 600,     -- bouncing off the limiter before the throttle is cut
        cooldownMs = 9000,   -- throttle off: the drum's inertia slowly spins everything down
        testGear = 4,        -- the gear the pull is made in (like a real dyno: 4th, roughly 1:1)
        pullStartRpm = 0.3,  -- where the pull starts (0-1 of the rev range)
        wheelSpeed = 90.0,   -- how fast the driven wheels spin at the top of the pull (rad/s)
        -- coastDecay = nil, -- how quickly the drum slows down when coasting (nil = ends nearly stopped)
        -- the car is held this far up on the rollers during a run so its driven wheels are
        -- free to turn; raise it if the wheels still do not spin, lower it if it floats
        liftHeight = 0.08
    },

    -- TV next to the bay that shows the run live to everyone nearby. Placed per bay in
    -- maps/*.lua (dynos -> screen = { coords, heading }). The model must have a render
    -- target; prop_tv_flat_01 draws on 'tvscreen'. All screens of one model share that
    -- target, so only the nearest one of them shows at a time.
    screen = {
        enabled = true,
        model = 'prop_tv_flat_01',
        renderTarget = 'tvscreen',
        drawDistance = 30.0,
        -- pixel size the screen page is rendered at; higher is sharper but costs more. Keep it 16:9
        resolution = { 1920, 1080 },
        -- 'face': the page is drawn straight onto the TV's screen at full resolution (sharp)
        -- 'rendertarget': through the model's own render target (blurry, the target is tiny),
        --                 only for TV models whose screen face is not found correctly
        mode = 'face',
        -- where the picture sits on the TV (metres); every value is optional, left out it is
        -- taken from the model (94% x 90% of its front, centred). Line it up live in game with
        -- /mdev dyno.screen <width> <height> [offsetX] [offsetZ] [depth] [auto|front|back]
        -- (it prints the line to paste here). A bay can have its own: in maps/*.lua
        -- dynos -> screen = { coords = vec4(...), area = { ... } }
        --   width / height = picture size
        --   offsetX = sideways (+ = right as you look at the screen), offsetZ = up / down
        --   depth   = how far in front of the TV's surface (raise it if the TV shows through)
        --   face    = 'auto' (the side facing the bay), 'front' or 'back' of the model
        area = { width = 2.145, height = 1.200, offsetX = 0.000, offsetZ = 0.062, depth = -0.030, face = 'auto' },
    },

    -- fInitialDriveForce * fMass * g is the tractive force the engine can push with; times the
    -- flat-out speed that gives mechanical power in watts. calibration maps that onto figures
    -- that read like a real spec sheet (1.0 = raw physics)
    powerCalibration = 1.15,
    -- GTA's drive force yields more real-world acceleration than F = m*a suggests; tuned so a
    -- 0.30 drive force car does 0-100 in ~5.5 s
    accelCalibration = 1.7,
    -- rpm the peak torque is quoted at (Nm = kW * 9549 / rpm)
    torqueRpm = 4300,

    -- multipliers for the performance mods on top of the handling values
    -- (index = installed level from GetVehicleMod, stock = -1 = no bonus)
    engineLevels = { [0] = 1.03, [1] = 1.06, [2] = 1.10, [3] = 1.15 },
    turbo = 1.08,
    exhaustLevels = { [0] = 1.02, [1] = 1.03, [2] = 1.04, [3] = 1.05 },
    -- gearbox upgrades shorten the 0-100 time (multiplier on the seconds)
    transmissionLevels = { [0] = 0.97, [1] = 0.94, [2] = 0.91 },

    -- how much of the extra engine gain shows up in top speed (aero and gearing limit it). Also the
    -- real top speed on the road: a tuned car is capped there (modules/ecu/client.lua)
    gainToTopSpeed = 0.5,
    -- launch traction; lower = more wheelspin off the line
    launchTraction = { default = 0.88, awd = 0.96, rwd = 0.85, fwd = 0.90 },

    -- printed dyno sheets (tablet > Dyno > Print): an inventory item carrying the run in its
    -- metadata. Using it opens the sheet; it can be handed over in the inventory or shown to
    -- the nearest player. Needs the 'dyno.print' permission
    print = {
        enabled = true,
        item = 'dyno_sheet',
        price = 0,          -- charged to the society per sheet (0 = free)
        showRange = 3.0     -- how close the player you show the sheet to has to stand (m)
    }
}
