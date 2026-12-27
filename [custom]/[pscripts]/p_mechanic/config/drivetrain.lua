-- Drivetrain swap: sold and fitted in the tuning menu (performance > drivetrain) with a transmission
-- kit. Makes the car front, rear or all wheel drive. bias = how much of the power goes to the front
-- wheels (fDriveBiasFront): 1.0 front only, 0.0 rear only, in between both (0.5 even, 0.3 rear-biased).
-- Handling runs on the driver's game, so it is set there whenever someone drives the car.
Config.Drivetrain = {
    enabled = true,
    stockPrice = 2500,    -- back to the factory layout
    types = {
        { id = 'fwd', bias = 1.0, price = 12000 },
        { id = 'rwd', bias = 0.0, price = 12000 },
        { id = 'awd', bias = 0.5, price = 25000 }
    }
}

function Config.Drivetrain.typeById(id)
    for _, drivetrain in ipairs(Config.Drivetrain.types) do
        if drivetrain.id == id then return drivetrain end
    end
end
