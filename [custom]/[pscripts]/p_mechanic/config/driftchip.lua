-- Drift chip: sold and fitted in the tuning menu (category 'drift_chip', the 'drift_chip' part is
-- plugged in with the wiring minigame). The driver of a car with the chip switches drift mode on
-- and off with a key; in drift mode the car breaks traction easily and holds a slide.
Config.DriftChip = {
    enabled = true,
    installPrice = 18000,
    removePrice = 1500,

    -- key to switch drift mode (players can rebind it in Settings > Key Bindings > FiveM)
    key = 'LMENU',

    -- what drift mode does to the handling (multipliers on the car's own values unless noted)
    handling = {
        tractionMax = 0.78,     -- peak grip: lower breaks loose easier
        tractionMin = 0.70,     -- grip while sliding: lower slides further
        tractionLateral = 1.35, -- slip angle where the tyres grip best: higher holds wider angles
        lowSpeedLoss = 1.6,     -- fLowSpeedTractionLossMult (set, not multiplied): wheelspin from low speed
        steeringLock = 1.3,     -- more steering angle for counter-steer (capped at 65 degrees)
        tractionBiasFront = 0.53, -- set: a bit more grip at the front keeps the slide controllable
        rearWheelDrive = true   -- AWD / FWD cars send all power to the rear in drift mode
    }
}
