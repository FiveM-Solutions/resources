Config = Config or {}

Config.Armoury = {
    ---@field UseStock: boolean [if true track armoury item stock; false = unlimited and shows "∞" in the UI]
    UseStock = true,

    ---@field DefaultStock: number [stock value used when an item is first initialised (and no `stock` set in the map config)]
    DefaultStock = 50,

    ---@field ManageGrade: number [minimum job grade required to manage stock and per-grade limits in-game]
    ManageGrade = 4,

    ---@field AllowSocietyPayment: boolean [if false officers can only pay with cash or bank: the society funds option is hidden and refused by the server]
    AllowSocietyPayment = true,

    ---@field RegisterWeaponsInMDT: boolean [if true, weapons purchased in the armoury are registered to the buyer; by default in p_mdt - change Editable:registerArmouryWeapon in editable/server.lua for custom logic]
    RegisterWeaponsInMDT = true,

    -- Loadout presets: "Take a loadout" at the armoury takes the whole kit in one go (same checks as buying:
    -- licences, certs, limits, stock). Items the armoury does not sell are skipped. account = who pays.
    Loadouts = {
        { label = 'Patrol kit', minGrade = 0, account = 'society', items = {
            { id = 'WEAPON_COMBATPISTOL', quantity = 1 }, { id = 'ammo-9', quantity = 48 }, { id = 'WEAPON_STUNGUN', quantity = 1 },
            { id = 'WEAPON_NIGHTSTICK', quantity = 1 }, { id = 'WEAPON_FLASHLIGHT', quantity = 1 }, { id = 'handcuffs', quantity = 1 }, { id = 'radio', quantity = 1 },
        } },
        { label = 'Rifle kit', minGrade = 2, account = 'society', items = {
            { id = 'WEAPON_CARBINERIFLE', quantity = 1 }, { id = 'ammo-rifle', quantity = 90 }, { id = 'vest_strong', quantity = 1 },
        } },
    },

    -- Weapon sign-out log: every weapon taken is logged with its serial; "Return weapons" hands them back
    -- (stock goes up again). Managers see the log in the manage menu, with weapons not returned after
    -- `overdueHours` marked.
    SignOut = { enabled = true, overdueHours = 12 },
}
