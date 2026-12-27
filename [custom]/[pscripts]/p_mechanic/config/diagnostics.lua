-- The tablet's link to a car is an OBD cable plugged in at the car (modules/minigames/games/obd.lua);
-- false = the tablet connects with one click, as if wireless
Config.ObdCable = {
    enabled = true,
    cover = true,         -- a trim flap hides the port and has to be opened first
    moved = 3.0,          -- m the car can move before the cable is ripped out
    redline = 8000,       -- rpm the live data shows at the car's limit
    -- where the port sits from the steering wheel: towards the door, forward, down (m)
    portOut = 0.14,
    portForward = 0.33,
    portDrop = 0.20
}

Config.DtcPool = {
    engine = {
        { code = 'P0301', description = locale('dtc_P0301'), severity = 'high', below = 45 },
        { code = 'P0171', description = locale('dtc_P0171'), severity = 'medium', below = 65 },
        { code = 'P0420', description = locale('dtc_P0420'), severity = 'medium', below = 80 }
    },
    transmission = {
        { code = 'P0700', description = locale('dtc_P0700'), severity = 'high', below = 45 },
        { code = 'P0730', description = locale('dtc_P0730'), severity = 'medium', below = 70 }
    },
    brakes = {
        { code = 'C0035', description = locale('dtc_C0035'), severity = 'high', below = 45 },
        { code = 'C1234', description = locale('dtc_C1234'), severity = 'medium', below = 70 }
    },
    suspension = {
        { code = 'C1725', description = locale('dtc_C1725'), severity = 'medium', below = 60 }
    },
    body = {
        { code = 'B0004', description = locale('dtc_B0004'), severity = 'low', below = 60 }
    },
    electronics = {
        { code = 'B1342', description = locale('dtc_B1342'), severity = 'low', below = 75 },
        { code = 'U0100', description = locale('dtc_U0100'), severity = 'high', below = 40 }
    },
    -- oil life: 100 while the oil change is not due, 0 at Config.Maintenance.check.overRangeKm overdue
    oil = {
        { code = 'P0521', description = locale('dtc_P0521'), severity = 'medium', below = 100 },
        { code = 'P0524', description = locale('dtc_P0524'), severity = 'high', below = 40 }
    },
    -- tread, battery and cooling wear with km since their own service (Config.Maintenance)
    tyres = {
        { code = 'C0750', description = locale('dtc_C0750'), severity = 'medium', below = 45 },
        { code = 'C0755', description = locale('dtc_C0755'), severity = 'high', below = 20 }
    },
    battery = {
        { code = 'P0562', description = locale('dtc_P0562'), severity = 'medium', below = 40 },
        { code = 'P0A80', description = locale('dtc_P0A80'), severity = 'high', below = 15 }
    },
    cooling = {
        { code = 'P0128', description = locale('dtc_P0128'), severity = 'medium', below = 50 },
        { code = 'P0217', description = locale('dtc_P0217'), severity = 'high', below = 25 }
    }
}

-- How a fault goes away: the Workshop services (Config.Services ids) that repair each system.
-- A code stays stored after the repair until a mechanic clears it; while its fault is still
-- there it is active and cannot be cleared.
Config.DtcRepairs = {
    engine = { 'repair_engine' },
    transmission = { 'gearbox_service', 'repair_engine' },
    brakes = { 'brake_service' },
    suspension = { 'tire_change' },
    body = { 'repair_body' },
    electronics = { 'battery_replace', 'repair_engine' },
    oil = { 'oil_change' },
    tyres = { 'tire_change' },
    battery = { 'battery_replace' },
    cooling = { 'coolant_flush' }
}
