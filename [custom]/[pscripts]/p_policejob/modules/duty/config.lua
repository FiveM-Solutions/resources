while not Config do Citizen.Wait(1) end

-- Duty tracking: every clock in / out at the department duty points (maps/departments > duty)
-- is stored as a shift; bosses get the "Duty Log" app on the station PC (Config.BossMenu, native mode).
Config.Duty = {
    ---@field Enabled: boolean [master toggle: store shifts (table p_policejob_duty) and add the Duty Log boss PC app]
    Enabled = true,

    ---@field WeeklyTarget: number [hours per week used for the "below target" count in the Duty Log; 0 = no target]
    WeeklyTarget = 40,

    ---@field HistoryDays: number [how many days of shifts the Duty Log shows per officer]
    HistoryDays = 14,

    ---@field KeepDays: number [shifts older than this many days are deleted on resource start; 0 = keep forever]
    KeepDays = 90,

    -- AFK clock-out: an on-duty officer who doesn't move, turn the camera or use a menu for
    -- `minutes` is clocked out (warned `warnBefore` seconds earlier). Minutes = 0 turns it off.
    AFK = {
        minutes = 15,
        warnBefore = 60,
    },

    ---@field Pay: table [optional pay for time on duty, paid by p_bridge (Bridge.Framework.addMoney) while on duty and on clock out]
    Pay = {
        ---@field Enabled: boolean [pay officers per hour on duty]
        Enabled = false,

        ---@field PerHour: number [$ per hour on duty for every grade not listed in PerGrade]
        PerHour = 50,

        ---@field PerGrade: table [optional rate per job and grade - { [jobName] = { [grade] = $ per hour } }]
        PerGrade = {
            -- ['police'] = { [0] = 45, [1] = 60, [2] = 75, [3] = 90, [4] = 110 },
        },

        ---@field Account: string [account the pay goes to: 'bank' or 'money']
        Account = 'bank',

        ---@field Interval: number [minutes between payouts while on duty; the rest is paid on clock out. Time after a disconnect is not paid]
        Interval = 15,
    },
}
