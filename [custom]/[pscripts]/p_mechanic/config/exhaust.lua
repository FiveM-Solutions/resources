-- Exhaust systems: sold and fitted in the tuning menu (performance > exhaust system) with the
-- 'exhaust_system' part. They change how long the ECU pops & bangs go on and how much fire comes
-- out. The body kit style in the 'exhaust' mod slot stays a separate choice.
Config.Exhaust = {
    enabled = true,
    valveKey = 'PERIOD',  -- the driver opens and closes a valved exhaust (rebindable in the game's key settings)
    stockPrice = 1500,    -- putting the factory exhaust back on

    -- length = x how long a burst lasts, flame = x the size of the fire (0 = none), police = its
    -- violation in Config.VehicleRecords.police.violations (nil = legal).
    -- `closed` = a valve: these values replace the others while it is shut, and shut it is legal.
    -- silent = the game's own pops (and its backfire flames) are switched off on the car
    types = {
        { id = 'decat', price = 6000, length = 1.1, flame = 1.0, police = 'exhaust_decat' },
        { id = 'straight', price = 12000, length = 1.6, flame = 1.4, police = 'exhaust_straight' },
        { id = 'valved', price = 22000, length = 1.6, flame = 1.4, police = 'exhaust_valve',
            closed = { length = 0.35, flame = 0.0, silent = true } }
    }
}

function Config.Exhaust.typeById(id)
    for _, exhaust in ipairs(Config.Exhaust.types) do
        if exhaust.id == id then return exhaust end
    end
end
