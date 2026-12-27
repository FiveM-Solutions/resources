while not Config do Citizen.Wait(1) end

Config.Tackle = {
    ---@field Enabled: boolean [master toggle for the tackle feature]
    Enabled = true,

    ---@field Jobs: nil|boolean|table [who may use it: nil or true = every police job (Config.Jobs from the department maps), false = everyone, or a list { 'police', 'sheriff' } / map { ['police'] = minGrade }]
    Jobs = false,

    ---@field Type: string [tackle behaviour - 'ragdoll' or 'animation']
    Type = 'animation',

    ---@field Distance: number [max distance (metres) to the target ped to start a tackle]
    Distance = 3.0,

    ---@field MinSpeed: number [m/s the tackler must be moving at when sprinting is blocked or
    --- capped by another resource (common inside interiors). ~1.5 = walk, ~4.5 = jog, ~7 = sprint]
    MinSpeed = 3.0,

    ---@field Debug: boolean [print to the client console why a tackle attempt was rejected]
    Debug = false,

    ---@field Timeout: number [cooldown (ms) before the same officer can tackle again]
    Timeout = 10000,

    -- Stamina: you need at least `min` % sprint stamina left to tackle, and a tackle uses `cost` (0-1) of it.
    Stamina = { min = 25, cost = 0.35 },

    -- Missing: base % chance to miss, plus `perSpeed` % for every m/s the target is faster than you
    -- (capped at `max`). A miss makes the tackler fall alone. Set Miss = false to always hit.
    Miss = { base = 10, perSpeed = 12, max = 70, fallMs = 2500 },

    ---@field Keybind: string [default key used to trigger a tackle]
    Keybind = 'E',
}
