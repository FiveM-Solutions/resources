while not Config do Citizen.Wait(1) end

-- An item that lets police force a locked door open with an animation + prop.
-- The doorlock interaction lives in getTargetDoor / forceDoor so it can be adapted
-- to any doorlock script (ox_doorlock by default).
Config.BatteringRam = {
    ---@field enabled: boolean [master toggle for the battering ram feature]
    enabled = true,

    ---@field item: string [inventory item that triggers the ram (registered as a usable item)]
    item = 'battering_ram',

    ---@field Jobs: nil|boolean|table [who may use it: nil or true = every police job (Config.Jobs from the department maps), false = everyone, or a list { 'police', 'sheriff' } / map { ['police'] = minGrade }]
    Jobs = nil,

    ---@field duration: number [time (ms) the forcing animation plays before the door is forced]
    duration = 10000,

    ---@field cooldown: number [cooldown (ms) between uses]
    cooldown = 6000,

    ---@field anim: table [forcing animation - { dict: string, clip: string, flag: number }]
    anim = { dict = 'battering_ram', clip = 'hit', flag = 1 },

    ---@field prop: table [ram prop attached to the officer hand - { model: string, bone: number, pos: vector3, rot: vector3 }]
    prop = {
        model = 'rambar',
        bone = 28422,
        pos = vector3(0.25, -0.1, -0.21),
        rot = vector3(103.8, -27.51, -125.08),
    },

    ---@field strength: table [how many successful hits a door takes. `default` for every door; `doors` by ox_doorlock door id or name; `reinforcedWords` = doors whose name contains one of these words take `reinforced` hits]
    strength = {
        default = 1,
        reinforced = 3,
        reinforcedWords = { 'vault', 'reinforced', 'steel', 'bank', 'safe' },
        doors = {
            -- [12] = 4,
            -- ['mrpd_armoury'] = 5,
        },
        ---@field resetSeconds: number [hits on a door are forgotten after this long without a new hit]
        resetSeconds = 120,
    },

    ---@field breachLog: table [every breach is saved (who, where, which door) with the case number or warrant reference the officer gives]
    breachLog = {
        ---@field enabled: boolean
        enabled = true,
        ---@field ask: boolean [ask for a case / warrant before the first hit (can be left empty)]
        ask = true,
        ---@field requireReference: boolean [refuse to breach without a case number or warrant reference]
        requireReference = false,
        ---@field command: string|false [chat command for bosses to read the last breaches]
        command = 'breachlog',
    },

    ---@field getTargetDoor: function [edit for your doorlock - return the door in front of the player, or nil. The return value is passed to forceDoor]
    getTargetDoor = function()
        if GetResourceState('ox_doorlock') ~= 'started' then return nil end
        return exports.ox_doorlock:getClosestDoor()
    end,

    ---@field forceDoor: function [edit for your doorlock - force the given door open, return true on success - (door: any)]
    forceDoor = function(door)
        if not door then return false end
        if door.state == 0 then return false end
        -- returns the hits still needed (0 = the door gave way)
        return lib.callback.await('p_policejob/server/batteringram/hit', false, door.id, door.name)
    end,
}
