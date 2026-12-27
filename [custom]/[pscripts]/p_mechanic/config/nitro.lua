Config.Nitro = {
    enabled = true,

    -- sold in the tuning menu (performance > Nitrous): the kit is fitted on the car
    -- (bracket, bottle, lines, pressure test); the jobs per option are set in config/tuning.lua
    -- (Orders.minigames: nitro / nitro_refill / nitro_remove)
    installPrice = 5000,       -- fallback kit price (a size without its own price)
    refillPrice = 750,         -- bottle refill
    removePrice = 0,           -- taking the kit out

    -- kit sizes ("shots"): a bigger shot pushes more power, empties the bottle faster and throws
    -- bigger flames. Swapping to another size in the tuning menu fits a new kit with a full bottle.
    --   power      = torque multiplier at speed; the kick is stronger off the line (see maxTorqueMult)
    --   drain      = % of the bottle burned per second of boost
    --   flame      = exhaust flame size
    --   engineWear = engine health lost per second of boost on an engine below `wearBelowEngine`
    --                (0 / nil = harmless)
    shots = {
        { id = '50', label = '50 shot', price = 4000, power = 1.5, drain = 8.0, flame = 1.0 },
        { id = '100', label = '100 shot', price = 6500, power = 2.0, drain = 12.0, flame = 1.3 },
        { id = '200', label = '200 shot', price = 11000, power = 2.8, drain = 18.0, flame = 1.7, engineWear = 6.0 }
    },
    defaultShot = '100',       -- the size of kits fitted before sizes existed
    wearBelowEngine = 2,       -- engine upgrade level (mod 11, 0 = stock) a big shot needs to be safe

    maxTorqueMult = 5.0,       -- cap for the torque multiplier off the line
    topSpeedBoost = 1.12,      -- a tuned car's top speed (ECU / engine swap) x this while the shot burns
    purgeDrainPerSecond = 5.0, -- % per second while purging
    sputterBelow = 10,         -- % left where the boost starts cutting in and out (0 = never)

    -- the game's own boost on top of the torque: the whoosh when it kicks in, a little extra
    -- engine power and the turbo whistle
    gameBoost = true,
    cheatPower = 1.6,          -- SetVehicleCheatPowerIncrease while boosting (1.0 = none)

    -- effects
    flameInterval = 60,        -- ms between exhaust flame bursts while boosting (lower = thicker)
    afterburn = true,          -- a steady jet flame on every exhaust tip on top of the bursts
    trails = true,             -- red light trails from the taillights while boosting
    flash = true,              -- screen flash the moment the boost kicks in
    motionBlur = true,         -- turbo look + motion blur while boosting, fading out after
    camShake = 0.25,           -- gameplay cam shake intensity while boosting (0 = off)
    hiss = true,               -- nitrous hiss from the car while boosting (heard by others too)
    purgeScale = 0.8,          -- size of the purge jets at the front corners

    -- default keys (players can rebind in GTA settings > key bindings > FiveM)
    boostKey = 'LSHIFT',
    purgeKey = 'B'
}

--- A kit size by id, nil when unknown
function Config.Nitro.shotById(id)
    id = tostring(id or '')
    for i = 1, #Config.Nitro.shots do
        if Config.Nitro.shots[i].id == id then return Config.Nitro.shots[i] end
    end
    return nil
end
