while not Config do Citizen.Wait(1) end

Config.Locker = {
    ---@field Enabled: boolean [master toggle for personal/shared lockers]
    Enabled = true,

    ---@field Slots: number [number of inventory slots in a locker stash]
    Slots = 100,

    ---@field MaxWeight: number [maximum locker weight in grams]
    MaxWeight = 250000,

    ---@field StashPrefix: string [prefix used to build each locker's unique stash id]
    StashPrefix = 'p_policejob_locker',

    -- Every officer has a personal locker (only they and the officers they grant access to can open it) and
    -- every department a shared one. AllowCustomIds keeps the old "type a locker ID" lockers (anyone on the
    -- job who knows the ID can open them; set false once nothing is left in them).
    Personal = true,
    Shared = true,
    AllowCustomIds = true,
}
