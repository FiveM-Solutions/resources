# ox_inventory

Paste the snippet below inside `ox_inventory/data/items.lua` (inside the `return { ... }` table).

> **Important:** keep these items exactly as written: do **not** add a `consume` field (not even `consume = 0`) or `client`/`server` export blocks. ox_inventory skips the framework usable-item callback for any item that has `consume` set, so the tablet, RGB controller, flatbed remote, tuning project, dyno sheet and repair kits would silently stop working. Also make sure no other resource registers a usable item with the same name, the last registration wins.

Item images are in `INSTALL/ITEM_IMAGES`; copy them into `ox_inventory/web/images`.

```lua
['mechanic_tablet'] = {
    label = 'Mechanic Tablet',
    weight = 500,
    stack = false,
    close = true,
    description = 'Workshop tablet: diagnostics, orders, invoices and management.',
},

['rgb_controller'] = {
    label = 'RGB Controller',
    weight = 200,
    stack = false,
    close = true,
    description = 'Controls the underglow and headlight colors.',
},

['flatbed_remote'] = {
    label = 'Flatbed Remote',
    weight = 100,
    stack = false,
    close = true,
    description = 'Lowers, raises and winches the flatbed bed.',
},

['tuning_project'] = {
    label = 'Tuning Project',
    weight = 50,
    stack = false,
    close = true,
    description = 'A signed tuning project for a vehicle.',
},

['dyno_sheet'] = {
    label = 'Dyno Sheet',
    weight = 10,
    stack = false,
    close = true,
    description = 'Printed dynamometer report. Use it to read it or show it.',
},

['repair_kit'] = {
    label = 'Repair Kit',
    weight = 2500,
    stack = true,
    close = true,
    description = 'Basic roadside repair.',
},

['advanced_repair_kit'] = {
    label = 'Advanced Repair Kit',
    weight = 4000,
    stack = true,
    close = true,
    description = 'Thorough roadside repair.',
},

['mechanic_parts'] = {
    label = 'Mechanic Parts',
    weight = 50,
    stack = true,
    close = true,
    description = 'Assorted small parts for work orders.',
},

['engine_oil'] = {
    label = 'Engine Oil',
    weight = 500,
    stack = true,
    close = true,
    description = 'Motor oil for oil changes.',
},

['brake_fluid'] = {
    label = 'Brake Fluid',
    weight = 600,
    stack = true,
    close = true,
    description = 'DOT4 brake fluid.',
},

['paint_can'] = {
    label = 'Paint Can',
    weight = 1000,
    stack = true,
    close = true,
    description = 'Automotive paint.',
},

['vinyl_wrap'] = {
    label = 'Vinyl Wrap',
    weight = 2000,
    stack = true,
    close = true,
    description = 'Roll of vehicle wrap film.',
},

['tint_film'] = {
    label = 'Tint Film',
    weight = 500,
    stack = true,
    close = true,
    description = 'Window tint film.',
},

['oil_filter'] = {
    label = 'Oil Filter',
    weight = 400,
    stack = true,
    close = true,
    description = 'Engine oil filter.',
},

['air_filter'] = {
    label = 'Air Filter',
    weight = 500,
    stack = true,
    close = true,
    description = 'Engine air filter.',
},

['spark_plug'] = {
    label = 'Spark Plug',
    weight = 100,
    stack = true,
    close = true,
    description = 'Ignition spark plug.',
},

['engine_kit'] = {
    label = 'Engine Repair Kit',
    weight = 8000,
    stack = true,
    close = true,
    description = 'Parts for an engine repair or upgrade.',
},

['engine_kit_stage2'] = {
    label = 'Engine Kit Stage 2',
    weight = 9000,
    stack = true,
    close = true,
    description = 'Stage 2 engine upgrade parts.',
},

['engine_kit_stage3'] = {
    label = 'Engine Kit Stage 3',
    weight = 10000,
    stack = true,
    close = true,
    description = 'Stage 3 engine upgrade parts.',
},

['engine_kit_race'] = {
    label = 'Race Engine Kit',
    weight = 10000,
    stack = true,
    close = true,
    description = 'Full race engine internals.',
},

['engine_block'] = {
    label = 'Engine Block',
    weight = 60000,
    stack = false,
    close = true,
    description = 'Bare engine block for engine swaps.',
},

['transmission_kit'] = {
    label = 'Transmission Kit',
    weight = 7000,
    stack = true,
    close = true,
    description = 'Gearbox repair and upgrade parts.',
},

['transmission_kit_race'] = {
    label = 'Race Transmission Kit',
    weight = 7500,
    stack = true,
    close = true,
    description = 'Race gearbox parts.',
},

['turbo_kit'] = {
    label = 'Turbo Kit',
    weight = 6000,
    stack = true,
    close = true,
    description = 'Turbocharger with piping.',
},

['turbo_kit_race'] = {
    label = 'Race Turbo Kit',
    weight = 6500,
    stack = true,
    close = true,
    description = 'Large racing turbocharger.',
},

['nitrous_kit'] = {
    label = 'Nitrous Kit',
    weight = 8000,
    stack = true,
    close = true,
    description = 'Bottle, solenoid, lines and bracket for a nitrous install.',
},

['nitrous_bottle'] = {
    label = 'Nitrous Bottle',
    weight = 6000,
    stack = true,
    close = true,
    description = 'Full nitrous bottle for refilling an installed kit.',
},

['exhaust_system'] = {
    label = 'Exhaust System',
    weight = 9000,
    stack = true,
    close = true,
    description = 'Performance exhaust system.',
},

['car_battery'] = {
    label = 'Car Battery',
    weight = 12000,
    stack = true,
    close = true,
    description = '12V vehicle battery.',
},

['alternator'] = {
    label = 'Alternator',
    weight = 5000,
    stack = true,
    close = true,
    description = 'Vehicle alternator.',
},

['brake_pads'] = {
    label = 'Brake Pads',
    weight = 1500,
    stack = true,
    close = true,
    description = 'Standard brake pads.',
},

['brake_pads_sport'] = {
    label = 'Sport Brake Pads',
    weight = 1500,
    stack = true,
    close = true,
    description = 'Sport brake pads.',
},

['brake_discs'] = {
    label = 'Brake Discs',
    weight = 8000,
    stack = true,
    close = true,
    description = 'Pair of brake discs.',
},

['brake_kit_sport'] = {
    label = 'Sport Brake Kit',
    weight = 12000,
    stack = true,
    close = true,
    description = 'Sport discs and calipers.',
},

['ceramic_brake_kit'] = {
    label = 'Ceramic Brake Kit',
    weight = 10000,
    stack = true,
    close = true,
    description = 'Carbon-ceramic brakes.',
},
['drift_chip'] = {
    label = 'Drift Chip',
    weight = 300,
    stack = true,
    close = true,
    description = 'Drift mode module, fitted in the tuning menu.',
},
['coolant'] = {
    label = 'Coolant',
    weight = 1000,
    stack = true,
    close = true,
    description = 'Engine coolant, one canister.',
},
['mechanic_kit'] = {
    label = 'Mechanic Kit',
    weight = 3000,
    stack = false,
    close = true,
    description = 'Roadside repairs for mechanics on duty.',
},
['fake_plate'] = {
    label = 'Fake Plate',
    weight = 500,
    stack = true,
    close = true,
    description = 'A plate that does not belong to this car.',
},
['scrap_metal'] = {
    label = 'Scrap Metal',
    weight = 250,
    stack = true,
    close = true,
    description = 'Leftovers from a dismantled car.',
},
['odometer_tool'] = {
    label = 'Odometer Programmer',
    weight = 500,
    stack = false,
    close = true,
    description = 'Gets under the dashboard. Not exactly legal.',
},
['drag_slip'] = {
    label = 'Time Slip',
    weight = 10,
    stack = false,
    close = true,
    description = 'Printed 1/4 mile time slip. Use it to read or show it.',
},
['carshow_trophy'] = {
    label = 'Car Show Trophy',
    weight = 1500,
    stack = true,
    close = true,
    description = 'Awarded to the winner of a car show.',
},

['shock_absorber'] = {
    label = 'Shock Absorber',
    weight = 3000,
    stack = true,
    close = true,
    description = 'Suspension shock absorber.',
},

['control_arm'] = {
    label = 'Control Arm',
    weight = 3500,
    stack = true,
    close = true,
    description = 'Suspension control arm.',
},

['coilover_kit'] = {
    label = 'Coilover Kit',
    weight = 12000,
    stack = true,
    close = true,
    description = 'Adjustable coilover suspension.',
},

['strut_brace'] = {
    label = 'Strut Brace',
    weight = 2500,
    stack = true,
    close = true,
    description = 'Front strut tower brace.',
},

['hydraulic_kit'] = {
    label = 'Hydraulic Kit',
    weight = 15000,
    stack = true,
    close = true,
    description = 'Lowrider hydraulics.',
},

['armor_plating'] = {
    label = 'Armor Plating',
    weight = 20000,
    stack = true,
    close = true,
    description = 'Vehicle armor plates.',
},

['tire_standard'] = {
    label = 'Tire',
    weight = 9000,
    stack = true,
    close = true,
    description = 'Standard tire.',
},

['tire_sport'] = {
    label = 'Sport Tire',
    weight = 9500,
    stack = true,
    close = true,
    description = 'Sport tire.',
},

['tire_performance'] = {
    label = 'Performance Tire',
    weight = 10000,
    stack = true,
    close = true,
    description = 'Semi-slick performance tire.',
},

['rim_set'] = {
    label = 'Rim Set',
    weight = 30000,
    stack = true,
    close = true,
    description = 'Set of four wheels.',
},

['headlight'] = {
    label = 'Headlight',
    weight = 2500,
    stack = true,
    close = true,
    description = 'Headlight assembly.',
},

['xenon_kit'] = {
    label = 'Xenon Kit',
    weight = 1500,
    stack = true,
    close = true,
    description = 'Xenon headlight kit.',
},

['neon_kit'] = {
    label = 'Neon Kit',
    weight = 2000,
    stack = true,
    close = true,
    description = 'Underglow neon kit.',
},

['smoke_kit'] = {
    label = 'Tire Smoke Kit',
    weight = 1500,
    stack = true,
    close = true,
    description = 'Colored tire smoke.',
},

['horn_unit'] = {
    label = 'Horn',
    weight = 800,
    stack = true,
    close = true,
    description = 'Vehicle horn.',
},

['speaker_set'] = {
    label = 'Speaker Set',
    weight = 4000,
    stack = true,
    close = true,
    description = 'Car audio speakers.',
},

['dash_cluster'] = {
    label = 'Dashboard Cluster',
    weight = 1500,
    stack = true,
    close = true,
    description = 'Instrument cluster.',
},

['body_panel'] = {
    label = 'Body Panel',
    weight = 6000,
    stack = true,
    close = true,
    description = 'Body panel for bodywork.',
},

['plate_holder'] = {
    label = 'Plate Holder',
    weight = 400,
    stack = true,
    close = true,
    description = 'License plate frame.',
},

['interior_kit'] = {
    label = 'Interior Kit',
    weight = 6000,
    stack = true,
    close = true,
    description = 'Seats, wheel and trim.',
},
```
