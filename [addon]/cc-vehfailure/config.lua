Config = {}

-- Configure thresholds and effects here

-- A hit must clear BOTH of these before it's even considered for a stall.
-- This is what stops light bumps/curb scrapes from ever triggering anything.
Config.MinRawDamageToStall = 15   -- raw health points removed in one hit (vehicle max health is usually 1000)
Config.StallDamageThreshold = 8   -- % of max health removed in one hit

-- Hits at or above this % count as "heavy" and get the longer stall time.
-- Anything between StallDamageThreshold and this counts as "moderate".
Config.HeavyDamageThreshold = 20

Config.StallTimeLight = 2000   -- ms stalled for a moderate hit
Config.StallTimeHeavy = 6000   -- ms stalled for a heavy hit

-- How long (ms) health has to stay unchanged before a hit is considered
-- "finished" and gets judged as a whole. Crashes play out over several
-- frames, so this stops one real hit from being sliced into several
-- sub-threshold pieces that never individually trigger a stall.
Config.ImpactSettleMs = 300

-- How many times a vehicle is allowed to stall before the engine dies for good.
-- With this at 3: the 4th qualifying hard hit kills the engine instead of
-- just stalling it. Repairing the vehicle resets this counter and revives
-- a dead engine.
Config.MaxStallsBeforeEngineDeath = 3


Config.DamageMultipliers = {
    WeaponDamage = 0.2,       -- Uniform multiplier for weapon damage
    EngineDamage = 0.0,       -- Uniform multiplier for engine damage
    DeformationDamage = 0.2,  -- Uniform multiplier for deformation damage
    CollisionDamage = 0.2,    -- Uniform multiplier for collision damage
}



Config.HealthThresholds = {
    {health = 0.7, disableTime = 0},
    {health = 0.6, disableTime = 1},
    {health = 0.5, disableTime = 1},
    {health = 0.4, disableTime = 2},
    {health = 0.3, disableTime = 2},
    {health = 0.2, disableTime = 2},
    {health = 0.1, disableTime = 3},
}