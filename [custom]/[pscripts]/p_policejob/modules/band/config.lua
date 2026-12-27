while not Config do Citizen.Wait(1) end

Config.Band = {
    ---@field Enabled: boolean [master toggle for the tracking band feature]
    Enabled = true,

    ---@field Jobs: nil|boolean|table [who may use it: nil or true = every police job (Config.Jobs from the department maps), false = everyone, or a list { 'police', 'sheriff' } / map { ['police'] = minGrade }]
    Jobs = nil,
    -- e.g. Jobs = { ['police'] = 0, ['sheriff'] = 0 }

    ---@field Blip: table [tracking band blip appearance]
    Blip = {
        ---@field scale: number [blip size]
        scale = 1.2,
        ---@field sprite: number [blip icon id]
        sprite = 1,
        ---@field category: number [blip category id (12 = PLAYER)]
        category = 12,
        ---@field shrink: boolean [shrink the blip at distance]
        shrink = true,
        ---@field priority: number [blip draw priority]
        priority = 5,
        ---@field height: boolean [show height indicator]
        height = false,
        ---@field color: number [blip colour id]
        color = 6,
        ---@field heading: boolean [show heading arrow]
        heading = true,
        ---@field pulse: boolean [pulse the blip]
        pulse = true,
    },

    ---@field LoopRate: number [how often (ms) band blips refresh on the client]
    LoopRate = 1100,

    ---@field UpdateCoordsRate: number [how often (ms) a banded player's coords sync from the server]
    UpdateCoordsRate = 900,

    ---@field Prop: table [band prop attachment - { model: string, coords: vector3, rotation: vector3 }]
    Prop = {
        model = 'prop_trackingband_01',
        coords = vector3(-0.03, 0.11, 0.01),
        rotation = vector3(-87.96, 0.0, 24.44),
    },

    ---@field ApplyAnim: table [animation played on the officer while putting the band on - { dict: string, clip: string, flag: number }]
    ApplyAnim  = { dict = 'random@train_tracks', clip = 'idle_e', flag = 1 },

    ---@field RemoveAnim: table [animation played on the officer while removing the band - { dict: string, clip: string, flag: number }]
    RemoveAnim = { dict = 'random@train_tracks', clip = 'idle_e', flag = 1 },

    -- Tampering: anyone without police access can try to cut a band off (their own with the
    -- /cutband command, or someone else's who is cuffed / has hands up) with one of `tools`.
    -- Every attempt alerts police with the band's last position; `chance` % of attempts succeed.
    Tamper = {
        enabled = true,
        tools = { 'wire_cutters', 'lockpick' },
        consumeTool = false,     -- true = the tool breaks on a failed attempt
        chance = 50,
        duration = 12000,        -- ms of cutting
        cooldown = 120,          -- seconds between attempts per player
        selfCommand = 'cutband', -- nil = no command
        alert = { code = '10-98', priority = 'high', blip = { sprite = 459, color = 1, scale = 1.1 } },
    },

    -- House arrest: police can set a zone (radius around the wearer's current spot) from the
    -- action menu / target. Leaving it alerts police (once per `repeatAfter` seconds while outside).
    HouseArrest = {
        enabled = true,
        radii = { 25, 50, 100, 250 },
        repeatAfter = 120,
        alert = { code = '10-98', priority = 'high', blip = { sprite = 459, color = 1, scale = 1.1 } },
    },

    ---@field onAttach: function [CLIENT - called when a band is attached]
    onAttach = function()
    end,

    ---@field onRemove: function [CLIENT - called when a band is removed]
    onRemove = function()
    end,

    ---@field onAttach_Server: function [SERVER - called when a band is attached - (playerId: number, targetId: number)]
    onAttach_Server = function(playerId, targetId)
    end,

    ---@field onRemove_Server: function [SERVER - called when a band is removed - (playerId: number, targetId: number)]
    onRemove_Server = function(playerId, targetId)
    end,
}
