return {
    Hospital = {
        ['kivo_medical_center'] = {
            jobs = { 'ambulance' }, -- which jobs are allowed to use this hospital
            blip = {
                enabled = true,
                name = locale('hospital'),
                sprite = 61,
                scale = 0.9,
                color = 25,
                coords = vec3(-928.9843, -750.0150, 17.0501)
            },
            duty = {
                enabled = true,
                coords = vec4(-925.53, -751.90, 19.07, 178.00),
                -- ped = 's_m_m_paramedic_01',
                -- anim = {dict = 'missfam4', clip = 'base', flag = 1},
                -- prop = {model = 'p_amb_clipboard_01', bone = 36029, coords = vec3(0.16, 0.08, 0.1), rot = vec3(-130.0, -50.0, 0.0)}
            },
            wardrobe = vec3(-915.92, -716.07, 25.05),
            management = {
                coords = vec3(-904.52, -728.81, 24.52),              -- coords of boss menu [script will open your boss menu!]
                allowedGrades = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 } -- which job grades are allowed to use management menu
            },
        },
    },

    TV = {
        ['kivo_medical_center'] = {
            ['Entrance TV'] = {
                coords = vec3(-933.05, -753.01, 20.00),
                rot = vec3(0.0000, 0.0000, 0.0000),
            },
        },
    },

    CheckIn = {
        ['kivo_medical_center'] = {
            label = 'kivo_medical_center',
            coords = vec4(-926.38, -751.45, 18.05, 174.58),
            driveCoords = vec4(-938.63, -776.04, 16.69, 88.44), -- optional, if you want ai medic to drive to specific coords before going to bed
            ped = 's_m_m_doctor_01',
            anim = { dict = 'amb@world_human_clipboard@male@idle_a', clip = 'idle_a', flag = 1 },
            prop = { model = 'p_amb_clipboard_01', bone = 36029, coords = vec3(0.16, 0.08, 0.1), rot = vec3(-130.0, -50.0, 0.0) },
            duration = 5000,
            maxDutyMedics = 2,
            -- hide = true, -- hide in respawn menu [useful for illegal hospitals]
            price = {
                money = 500,       -- price in cash
                bank = 500,        -- price in bank
                black_money = 500, -- price in black money [if you want to disable some payment method, just remove it from table]
                insurance = true,  -- can be used insurance for check-in? [only will work if player own insurance]
            }
        },
    },

    CheckInBeds = {
        ['kivo_medical_center'] = {
            vec4(-911.29, -725.54, 17.89, 181.00),
            vec4(-907.42, -725.75, 17.89, 185.00),
            vec4(-903.47, -725.62, 17.89, 190.00),
            vec4(-902.24, -734.89, 17.89, 0.00),
            vec4(-905.82, -734.92, 17.89, 0.00),
        },
    },

    Insurances = {
        ['kivo_medical_center'] = {
            coords = vec4(-927.87, -751.36, 18.05, 179.86),
            ped = 's_m_m_doctor_01',
            anim = { dict = 'amb@world_human_clipboard@male@idle_a', clip = 'idle_a', flag = 1 },
            prop = { model = 'p_amb_clipboard_01', bone = 36029, coords = vec3(0.16, 0.08, 0.1), rot = vec3(-130.0, -50.0, 0.0) },
        },
    },

    Shops = {
        ['kivo_medical_center'] = {
            label = 'Hospital Cabinet',
            blip = { name = locale('cabinet'), sprite = 59, scale = 0.85, color = 25 },
            coords = vec4(-914.4803, -735.9169, 18.0501, 332.0000),
            ped = 's_m_m_paramedic_01',
            anim = { dict = 'amb@world_human_clipboard@male@idle_a', clip = 'idle_a', flag = 1 },
            prop = { model = 'p_amb_clipboard_01', bone = 36029, coords = vec3(0.16, 0.08, 0.1), rot = vec3(-130.0, -50.0, 0.0) },
            jobRestricted = true, -- only for jobs from Config.Hospitals?
            items = {
                { name = 'medicbag',             price = 0 },
                { name = 'ambulance_gps',        price = 0 },
                { name = 'wheelchair',           price = 0 },
                { name = 'crutch',               price = 0 },
                { name = 'stretcher',            price = 0 },
                { name = 'bodybag',              price = 0 },
                { name = 'bandage',              price = 0 },
                { name = 'icepack',              price = 0 },
                { name = 'ointment',             price = 0 },
                { name = 'defibrilator',         price = 0 },
                { name = 'splint',               price = 0 },
                { name = 'suture_kit',           price = 0 },
                { name = 'morphine',             price = 0 },
                { name = 'medical_kit',          price = 0 },
                { name = 'disinfectant',         price = 0 },
                { name = 'advanced_medical_kit', price = 0 },
                { name = 'blood_bag_250',        price = 0 },
                { name = 'blood_bag_500',        price = 0 },
                { name = 'antipyretics',         price = 0 },
                { name = 'painkillers',          price = 0 },
                { name = 'gauze',                price = 5 },
                { name = 'adrenaline',           price = 10 },
                { name = 'cyclonamine',          price = 15 },
                { name = 'tourniquet',           price = 20 },
            }
        },
    },

    Garages = {
        ['kivo_medical_center'] = {
            blip = { sprite = 225, color = 1, scale = 0.8, label = locale('garage') },
            coords = vec4(-897.72, -737.39, 18.05, 234.08),
            ped = 's_m_m_paramedic_01',
            anim = { dict = 'amb@world_human_clipboard@male@idle_a', clip = 'idle_a', flag = 1 },
            prop = { model = 'p_amb_clipboard_01', bone = 36029, coords = vec3(0.16, 0.08, 0.1), rot = vec3(-130.0, -50.0, 0.0) },
            spawnInVehicle = true,
            platePrefix = 'EMS',
            parkDistance = 20,
            vehicles = {
                ['ambulance'] = {
                    label = 'Ambulance',
                    image = 'https://docs.fivem.net/vehicles/ambulance.webp',
                    mods = {},
                    allowedGrades = { 0, 1, 2, 3, 4, 5 },
                },
                ['YOUR_VEHICLE'] = {
                    label = 'Your Vehicle',
                    image = '',
                    mods = {},
                    allowedGrades = { 0, 1, 2, 3, 4, 5 },
                }
            },
            spawnPoints = {
                vec4(-889.17, -740.78, 17.05, 268.61),
                vec4(-889.07, -747.63, 17.05, 269.79),
            }
        },
    },

    Elevators = {
        ['kivo_medical_center'] = {
            {
                coords = vec3(-910.42, -749.32, 18.19),
                floors = {
                    { label = 'Plan 2',  coords = vec4(-908.72, -750.27, 23.64, 88.95) },
                    { label = 'Rooftop', coords = vec4(-938.403, -717.639, 39.063, 266.492) },
                }
            },
            {
                coords = vec3(-910.42, -745.86, 18.19),
                floors = {
                    { label = 'Plan 2',  coords = vec4(-908.86, -746.83, 23.64, 89.68) },
                    { label = 'Rooftop', coords = vec4(-938.403, -717.639, 39.063, 266.492) },
                }
            },



            {
                coords = vec3(-910.42, -745.86, 24.78),
                floors = {
                    { label = 'Plan 1',  coords = vec4(-908.78, -746.84, 17.06, 89.39) },
                    { label = 'Rooftop', coords = vec4(-938.403, -717.639, 39.063, 266.492) },
                }
            },
            {
                coords = vec3(-910.42, -749.27, 24.77),
                floors = {
                    { label = 'Plan 1',  coords = vec4(-908.81, -750.24, 17.06, 88.5) },
                    { label = 'Rooftop', coords = vec4(-938.403, -717.639, 39.063, 266.492) },
                }
            },

            -- Rooftop
            {
                coords = vec3(-938.72, -717.62, 39.10),
                floors = {
                    { label = 'Plan 2', coords = vec4(-908.909, -750.299, 24.637, 90.179) },
                    { label = 'Plan 1', coords = vec4(-908.932, -750.303, 18.049, 88.904) },
                }
            },
        },
    }
}
