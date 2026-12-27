-- Intakes: sold and fitted in the tuning menu (performance > intake) with the 'air_filter' part.
-- Sound only, no power: a gulp when the throttle is stabbed open, a roar at high revs on full
-- throttle and a thump when it snaps shut. The waves are in the turbo bank (tools/build_turbo_bank.js).
Config.Intake = {
    enabled = true,
    stockPrice = 800,     -- putting the factory airbox back in

    -- level = how loud (1-3), pitch = 1 (deep) to 3 (high), roar = false: no sustained roar
    types = {
        { id = 'sport', price = 3500, level = 1, pitch = 2, roar = false },
        { id = 'cone', price = 6500, level = 2, pitch = 2, roar = true },
        { id = 'itb', price = 18000, level = 3, pitch = 3, roar = true } -- individual throttle bodies
    },

    stabFrom = 0.35,      -- the pedal goes from under this...
    stabTo = 0.8,         -- ...to over this, quickly: the gulp
    stabMs = 350,         -- "quickly" (ms)
    stabCooldown = 1200,  -- at most this often (ms)
    roarRpm = 0.6,        -- revs (0-1) where the roar starts on full throttle...
    roarEvery = 1300,     -- ...played again this often (ms; the wave lasts 1500)
    snapRpm = 0.4,        -- a throttle shut above these revs thumps
    snapCooldown = 600
}

function Config.Intake.typeById(id)
    for _, intake in ipairs(Config.Intake.types) do
        if intake.id == id then return intake end
    end
end
