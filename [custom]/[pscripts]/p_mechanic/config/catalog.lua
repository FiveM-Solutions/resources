Config.Parts = {
    { id = 'engine_oil', name = locale('part_engine_oil'), category = locale('part_cat_engine'), price = 120 },
    { id = 'drift_chip', name = locale('part_drift_chip'), category = locale('part_cat_electrics'), price = 4200 },
    { id = 'coolant', name = locale('part_coolant'), category = locale('part_cat_engine'), price = 70 },
    { id = 'oil_filter', name = locale('part_oil_filter'), category = locale('part_cat_engine'), price = 45 },
    { id = 'air_filter', name = locale('part_air_filter'), category = locale('part_cat_engine'), price = 60 },
    { id = 'spark_plug', name = locale('part_spark_plug'), category = locale('part_cat_engine'), price = 35 },
    { id = 'engine_kit', name = locale('part_engine_kit'), category = locale('part_cat_engine'), price = 850 },
    { id = 'brake_pads', name = locale('part_brake_pads'), category = locale('part_cat_brakes'), price = 180 },
    { id = 'brake_pads_sport', name = locale('part_brake_pads_sport'), category = locale('part_cat_brakes'), price = 460 },
    { id = 'ceramic_brake_kit', name = locale('part_ceramic_brake_kit'), category = locale('part_cat_brakes'), price = 9500 },
    { id = 'brake_discs', name = locale('part_brake_discs'), category = locale('part_cat_brakes'), price = 320 },
    { id = 'brake_fluid', name = locale('part_brake_fluid'), category = locale('part_cat_brakes'), price = 55 },
    { id = 'shock_absorber', name = locale('part_shock_absorber'), category = locale('part_cat_suspension'), price = 410 },
    { id = 'control_arm', name = locale('part_control_arm'), category = locale('part_cat_suspension'), price = 290 },
    { id = 'tire_standard', name = locale('part_tire_standard'), category = locale('part_cat_wheels'), price = 250 },
    { id = 'tire_sport', name = locale('part_tire_sport'), category = locale('part_cat_wheels'), price = 480 },
    { id = 'tire_performance', name = locale('part_tire_performance'), category = locale('part_cat_wheels'), price = 950 },
    { id = 'car_battery', name = locale('part_car_battery'), category = locale('part_cat_electrics'), price = 340 },
    { id = 'alternator', name = locale('part_alternator'), category = locale('part_cat_electrics'), price = 620 },
    { id = 'headlight', name = locale('part_headlight'), category = locale('part_cat_body'), price = 210 },
    { id = 'body_panel', name = locale('part_body_panel'), category = locale('part_cat_body'), price = 380 },
    -- tuning parts (config/parts.lua)
    { id = 'mechanic_parts', name = locale('part_mechanic_parts'), category = locale('part_cat_misc'), price = 60 },
    { id = 'engine_kit_stage2', name = locale('part_engine_kit_stage2'), category = locale('part_cat_engine'), price = 2400 },
    { id = 'engine_kit_stage3', name = locale('part_engine_kit_stage3'), category = locale('part_cat_engine'), price = 5200 },
    { id = 'engine_kit_race', name = locale('part_engine_kit_race'), category = locale('part_cat_engine'), price = 9800 },
    { id = 'engine_block', name = locale('part_engine_block'), category = locale('part_cat_engine'), price = 14000 },
    { id = 'turbo_kit', name = locale('part_turbo_kit'), category = locale('part_cat_engine'), price = 4500 },
    { id = 'turbo_kit_race', name = locale('part_turbo_kit_race'), category = locale('part_cat_engine'), price = 8500 },
    { id = 'nitrous_kit', name = locale('part_nitrous_kit'), category = locale('part_cat_engine'), price = 2800 },
    { id = 'nitrous_bottle', name = locale('part_nitrous_bottle'), category = locale('part_cat_engine'), price = 450 },
    { id = 'exhaust_system', name = locale('part_exhaust_system'), category = locale('part_cat_engine'), price = 1600 },
    { id = 'transmission_kit', name = locale('part_transmission_kit'), category = locale('part_cat_drivetrain'), price = 1900 },
    { id = 'transmission_kit_race', name = locale('part_transmission_kit_race'), category = locale('part_cat_drivetrain'), price = 4800 },
    { id = 'brake_kit_sport', name = locale('part_brake_kit_sport'), category = locale('part_cat_brakes'), price = 2600 },
    { id = 'coilover_kit', name = locale('part_coilover_kit'), category = locale('part_cat_suspension'), price = 2200 },
    { id = 'strut_brace', name = locale('part_strut_brace'), category = locale('part_cat_suspension'), price = 450 },
    { id = 'hydraulic_kit', name = locale('part_hydraulic_kit'), category = locale('part_cat_suspension'), price = 6500 },
    { id = 'rim_set', name = locale('part_rim_set'), category = locale('part_cat_wheels'), price = 2800 },
    { id = 'xenon_kit', name = locale('part_xenon_kit'), category = locale('part_cat_electrics'), price = 420 },
    { id = 'neon_kit', name = locale('part_neon_kit'), category = locale('part_cat_electrics'), price = 650 },
    { id = 'smoke_kit', name = locale('part_smoke_kit'), category = locale('part_cat_electrics'), price = 300 },
    { id = 'horn_unit', name = locale('part_horn_unit'), category = locale('part_cat_electrics'), price = 150 },
    { id = 'speaker_set', name = locale('part_speaker_set'), category = locale('part_cat_electrics'), price = 900 },
    { id = 'dash_cluster', name = locale('part_dash_cluster'), category = locale('part_cat_electrics'), price = 700 },
    { id = 'armor_plating', name = locale('part_armor_plating'), category = locale('part_cat_body'), price = 7500 },
    { id = 'paint_can', name = locale('part_paint_can'), category = locale('part_cat_body'), price = 140 },
    { id = 'vinyl_wrap', name = locale('part_vinyl_wrap'), category = locale('part_cat_body'), price = 600 },
    { id = 'tint_film', name = locale('part_tint_film'), category = locale('part_cat_body'), price = 180 },
    { id = 'plate_holder', name = locale('part_plate_holder'), category = locale('part_cat_body'), price = 90 },
    { id = 'interior_kit', name = locale('part_interior_kit'), category = locale('part_cat_body'), price = 1800 }
}

-- `price` is what the tablet shows for the service. `classPrices` overrides it per vehicle
-- class of the connected car (group names from Config.TuningParts.classGroups or the numeric
-- class id); the parts each class needs are in Config.ServiceParts (config/workorders.lua).
Config.Services = {
    { id = 'repair_engine', name = locale('service_repair_engine'), description = locale('service_repair_engine_desc'), price = 750, time = 45 },
    { id = 'repair_body', name = locale('service_repair_body'), description = locale('service_repair_body_desc'), price = 500, time = 30 },
    { id = 'oil_change', name = locale('service_oil_change'), description = locale('service_oil_change_desc'), price = 220, time = 15 },
    {
        id = 'brake_service', name = locale('service_brake_service'), description = locale('service_brake_service_desc'), price = 380, time = 20,
        classPrices = { muscle = 750, sports_classic = 750, sports = 850, super = 1600, openwheel = 1600 }
    },
    {
        id = 'tire_change', name = locale('service_tire_change'), description = locale('service_tire_change_desc'), price = 1300, time = 20,
        classPrices = { muscle = 2300, sports_classic = 2300, sports = 2400, super = 4500, openwheel = 4500, motorcycle = 650, cycle = 650, industrial = 1900, commercial = 1900 }
    },
    { id = 'wash', name = locale('service_wash'), description = locale('service_wash_desc'), price = 150, time = 10 },
    { id = 'battery_replace', name = locale('service_battery_replace'), description = locale('service_battery_replace_desc'), price = 320, time = 10 },
    { id = 'coolant_flush', name = locale('service_coolant_flush'), description = locale('service_coolant_flush_desc'), price = 260, time = 15 },
    {
        id = 'gearbox_service', name = locale('service_gearbox_service'), description = locale('service_gearbox_service_desc'), price = 1400, time = 30,
        classPrices = { sports = 2200, super = 3800, openwheel = 3800 }
    }
}

--- Price of a service on this vehicle class
function Config.ServicePrice(service, vehicleClass)
    local prices = service.classPrices
    if type(prices) ~= 'table' then return service.price end
    local classId = tonumber(vehicleClass)
    local group = classId and Config.TuningParts and Config.TuningParts.classGroups[classId]
    return (group and prices[group]) or (classId and prices[classId]) or service.price
end
