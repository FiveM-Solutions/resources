while not Config do Citizen.Wait(1) end

Config.DivingSuit = {
    ---@field enabled: boolean [master toggle for the diving suit feature]
    enabled = true,

    ---@field outfit: table [suit clothing components. Per-gender tables (EUP drawable ids differ between male/female freemode models): { male = {...}, female = {...} }, each a list of { component, drawable, texture }. A legacy flat list (no male/female keys) is applied to both]
    outfit = {
        male = {
            {component = 3, drawable = 1, texture = 0},
            {component = 4, drawable = 1, texture = 0},
            {component = 6, drawable = 1, texture = 0},
        },
        female = {
            {component = 3, drawable = 1, texture = 0},
            {component = 4, drawable = 1, texture = 0},
            {component = 6, drawable = 1, texture = 0},
        },
    },

    ---@field scubaEnabled: boolean [give the player a scuba/oxygen tank while the suit is on]
    scubaEnabled = true,

    ---@field underwaterTime: number [extra underwater breath time (seconds) granted by the suit]
    underwaterTime = 50.0,

    ---@field progressBarDuration: number [equip/remove progress bar duration in milliseconds]
    progressBarDuration = 5000,

    ---@field underwaterEvidence: table [weapons dropped into water (from the inventory while swimming or standing at the water's edge) sink and stay there; officers in the diving suit find them on the bottom and bag them as evidence]
    underwaterEvidence = {
        ---@field enabled: boolean
        enabled = true,
        ---@field itemPrefix: string [items that sink: names starting with this (weapons)]
        itemPrefix = 'WEAPON_',
        ---@field keepDays: number [sunken items disappear after this many days]
        keepDays = 7,
        ---@field searchRadius: number [metres around the diver in which sunken items show up]
        searchRadius = 12.0,
        ---@field searchTime: number [ms to dig an item out of the bottom]
        searchTime = 6000,
        ---@field bagItem: string [evidence bag item the find goes into (like confiscation)]
        bagItem = 'evidence_sample',
    },

    ---@field allowKeybindRemoval: boolean [if true a keybind can remove the suit; false = only the 'player_clothes' item removes it]
    allowKeybindRemoval = false,

    ---@field deactivateKey: string [keybind to remove the suit when allowKeybindRemoval is true]
    deactivateKey = 'G',

    ---@field hudMoveCommand: string [command to enter "move HUD" mode and drag the oxygen UI (position is remembered)]
    hudMoveCommand = 'divingsuithud',

    ---@field onSuitActivated: function [CLIENT - called when the suit is put on]
    onSuitActivated = function()
    end,

    ---@field onSuitDeactivated: function [CLIENT - called when the suit is taken off]
    onSuitDeactivated = function()
    end,
}
