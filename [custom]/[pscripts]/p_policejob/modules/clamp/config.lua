while not Config do Citizen.Wait(1) end

Config.Clamp = {
    ---@field enabled: boolean [master toggle for the wheel clamp feature]
    enabled = true,

    ---@field Prop: table [clamp prop - { model, boneIndex: the wheel it goes on (wheel_lf / wheel_rf / wheel_lr / wheel_rr), footAngle / footReach / designRadius: the prop's shape, only change them with another model }. It sits on the tyre's outer face and turns round the hub so its foot stands on the ground on any wheel size]
    Prop = {
        model = 'prop_pj_wheel_clamp',
        boneIndex = 'wheel_lf',
        footAngle = 35.93,
        footReach = 0.4199,
        designRadius = 0.34,
    },

    -- Clamp fine: the owner pays it at the police front desk (Pay clamp fine) and the clamp comes off
    -- remotely. autoImpoundHours > 0 = still clamped after that many hours -> impounded (impound module).
    Fine = {
        enabled = true,
        amount = 500,
        account = 'bank',
        autoImpoundHours = 0,
        impoundPrice = 1000,
    },

    ---@field onWheelClamped: function [called when a wheel is clamped - (entity: number)]
    onWheelClamped = function(entity)
    end,

    ---@field onWheelUnclamped: function [called when a wheel is unclamped - (entity: number)]
    onWheelUnclamped = function(entity)
    end,
}
