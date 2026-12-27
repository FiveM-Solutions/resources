while not Config do Citizen.Wait(1) end

Config.Rappel = {
    ---@field enabled: boolean [master toggle for the rappel feature]
    enabled = true,

    ---@field item: string [inventory item required (and consumed) to rappel from a helicopter]
    item = 'rappel_kit',

    ---@field consumeItem: boolean [if true remove one item per rappel; false keeps the kit]
    consumeItem = true,

    ---@field Jobs: nil|boolean|table [who may use it: nil or true = every police job (Config.Jobs from the department maps), false = everyone, or a list { 'police', 'sheriff' } / map { ['police'] = minGrade }]
    Jobs = true,

    ---@field keybind: table [key to start a rappel / release an active one - { description: string, key: string }]
    keybind = { description = 'Rappel / release rope', key = 'G' },

    ---@field heli: table [helicopter rappel settings]
    heli = {
        ---@field minHeight: number [minimum height (metres) above ground before a heli rappel is allowed; the game task itself refuses below ~10m, so keep this at 12+ for a clear error message]
        minHeight = 12.0,
    },

    ---@field building: table [rappelling down buildings: stand at a roof edge or ledge facing the drop and use the item. A rope is tied off at the edge and drops to the ground; everyone nearby sees it]
    building = {
        ---@field enabled: boolean [allow rappelling from buildings (on foot)]
        enabled = true,
        ---@field minHeight: number [smallest drop (metres) worth rappelling down]
        minHeight = 4.0,
        ---@field maxHeight: number [longest rope (metres) - higher drops are refused]
        maxHeight = 80.0,
        ---@field speed: number [metres per second going down (S)]
        speed = 1.6,
        ---@field fastSpeed: number [metres per second going down with SHIFT held]
        fastSpeed = 3.6,
        ---@field climbSpeed: number [metres per second climbing back up (W); climbing past the top puts you back on the roof]
        climbSpeed = 0.8,
        ---@field sideSpeed: number [metres per second moving along the wall (A / D)]
        sideSpeed = 0.6,
        ---@field wallOffset: number [distance (metres) from the wall]
        wallOffset = 0.55,
        ---@field ropeType: number [GTA rope type (4 = thin climbing rope)]
        ropeType = 4,
        ---@field ropeLifetime: number [seconds the rope keeps hanging after the rappel]
        ropeLifetime = 30,
        ---@field anim: table [animations on the rope - { dict, idle, walk } (the helicopter rappel's own: hanging on the rope, sliding down it)]
        anim = { dict = 'missrappel', idle = 'rope_idle', walk = 'rope_slide' },
        ---@field keys: table [control ids - descend (S), climb (W), left (A), right (D), fast (SHIFT), release (SPACE)]
        keys = { descend = 33, climb = 32, left = 34, right = 35, fast = 21, release = 22 },
    },
}
