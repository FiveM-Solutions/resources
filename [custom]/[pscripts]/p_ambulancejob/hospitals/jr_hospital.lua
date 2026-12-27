return {
    Hospital = {
        ['jr_hospital'] = {
            jobs = { 'ambulance' }, -- which jobs are allowed to use this hospital
            blip = {
                enabled = true,
                name = locale('hospital'),
                sprite = 61,
                scale = 0.9,
                color = 25,
                coords = vec3(-394.469, -433.406, 32.986)
            },
            duty = {
                enabled = true,
                coords = vec4(-386.41, -436.10, 33.00, 145.00),
                -- ped = 's_m_m_paramedic_01',
                -- anim = {dict = 'missfam4', clip = 'base', flag = 1},
                -- prop = {model = 'p_amb_clipboard_01', bone = 36029, coords = vec3(0.16, 0.08, 0.1), rot = vec3(-130.0, -50.0, 0.0)}
            },
            wardrobe = vec3(-451.20, -427.28, 33.10),
            management = {
                coords = vec3(-378.29, -435.07, 32.80),              -- coords of boss menu [script will open your boss menu!]
                allowedGrades = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 } -- which job grades are allowed to use management menu
            },
        },
    },

    TV = {
        ['jr_hospital'] = {
            ['Entrance TV'] = {
                coords = vec3(-442.96, -428.31, 34.89),
                rot = vec3(0.0000, 0.0000, 80.00),
            },
        },
    },

    CheckIn = {
        ['jr_hospital'] = {
            label = 'jr_hospital',
            coords = vec4(-444.567, -428.73, 33.003, 207.651),
            driveCoords = vec4(-436.188, -435.908, 32.823, 170.014), -- optional, if you want ai medic to drive to specific coords before going to bed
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

    CheckInBeds = { -- Adjust to your likeing!
        ['jr_hospital'] = {
            vec4(-440.678, -433.768, 32.912, 81.296),
            vec4(-440.929, -436.108, 32.912, 79.834),
            vec4(-441.27, -438.07, 32.912, 89.356),
            vec4(-441.841, -440.028, 32.912, 43.044),
            vec4(-441.377, -438.236, 32.912, 96.743),
            vec4(-445.927, -433.177, 32.929, 84.47),
            vec4(-450.162, -438.4, 32.91, 356.804),
            vec4(-452.243, -438.089, 32.91, 353.604),
        },
    },

    Insurances = {
        ['jr_hospital'] = {
            coords = vec4(-444.382, -427.378, 33.002, 317.53),
            ped = 's_m_m_doctor_01',
            anim = { dict = 'amb@world_human_clipboard@male@idle_a', clip = 'idle_a', flag = 1 },
            prop = { model = 'p_amb_clipboard_01', bone = 36029, coords = vec3(0.16, 0.08, 0.1), rot = vec3(-130.0, -50.0, 0.0) },
        },
    },

    Shops = {
        ['jr_hospital'] = {
            label = 'Hospital Cabinet',
            blip = { name = locale('cabinet'), sprite = 59, scale = 0.85, color = 25 },
            coords = vec4(-409.353, -429.277, 37.335, 107.917),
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
        ['jr_hospital'] = {
            blip = { sprite = 225, color = 1, scale = 0.8, label = locale('garage') },
            coords = vec4(-428.488, -449.803, 32.521, 264.337),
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
                vec4(-416.198, -450.084, 31.246, 202.406),
                vec4(-412.065, -451.126, 31.245, 201.735),
                vec4(-407.558, -451.344, 31.245, 200.104),
                vec4(-403.136, -452.12, 31.245, 203.382),
                vec4(-398.392, -451.993, 31.245, 212.548),
            }
        },
    },

    Elevators = {
        ['jr_hospital'] = {
            {
                coords = vec3(-390.12, -448.02, 33.20),
                floors = {
                    { label = 'Rooftop', coords = vec4(-427.177, -439.606, 51.57, 36.749) },
                }
            },


            {
                coords = vec3(-427.177, -439.606, 51.57),
                floors = {
                    { label = 'Plan -2', coords = vec4(-388.528, -447.658, 32.995, 353.877) },
                }
            },
        },
    }
}
