return {
    Hospital = {
        ['ocean_hospital'] = {
            jobs = {'ambulance'}, -- jakie prace mogą korzystać ze szpitala/what jobs can benefit from the hospital
            blip = {
                enabled = true,
                name = locale('hospital'),
                sprite = 61, 
                scale = 0.9,
                color = 3, 
                coords = vec3(-1870.0079, -363.1881, 49.5823),
            },
            duty = {
                enabled = true,
                coords = vec4(-1812.9910, -353.9980, 49.4684, 136.8526),
                ped = 's_m_m_paramedic_01',
                anim = {dict = 'missfam4', clip = 'base', flag = 1},
                prop = {model = 'p_amb_clipboard_01', bone = 36029, coords = vec3(0.16, 0.08, 0.1), rot = vec3(-130.0, -50.0, 0.0)}
            },
            wardrobe = vec3(-1814.1459, -358.0885, 49.4604),
            management = {
                coords = vec3(-1882.3201, -298.2797, 84.8004-1), -- koordynaty menu zarządzania (boss menu)/management menu coordinates (boss menu)
                allowedGrades = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10} -- dozwolone stopnie pracy/degrees of work allowed
            }, 
        },
    },

    TV = {
        ['ocean_hospital'] = {
            ['Entrance TV'] = {
                coords = vec3(-1852.5509, -338.3255, 51.3799),
                rot = vec3(25.00, 0.00, -44.00)
            },
        },
    },

    CheckIn = {
        ['ocean_hospital'] = {
            label = 'Szpital Ocean',
            coords = vec4(-1865.3816, -322.1964, 49.4539, 319.2640),
            driveCoords = vec4(-1868.7021, -330.0005, 50.1888, 322.5352), -- opcjonalne AI podwożenie pacjenta/optional AI patient driving
            ped = 's_m_m_doctor_01',
            anim = {dict = 'amb@world_human_clipboard@male@idle_a', clip = 'idle_a', flag = 1},
            prop = {model = 'p_amb_clipboard_01', bone = 36029, coords = vec3(0.16, 0.08, 0.1), rot = vec3(-130.0, -50.0, 0.0)},
            duration = 5000,
            maxDutyMedics = 2,
            price = {
                money = 500, -- gotówka/cash
                bank = 500, -- konto bankowe/bank account
                black_money = 500, -- brudne pieniądze/dirty money
                insurance = true, -- obsługa ubezpieczenia/insurance handling
            }
        },
    },

    CheckInBeds = {
        ['ocean_hospital'] = {
            vec4(-1868.7021, -330.0005, 50.1888, 322.5352),
        },
    },

    Insurances = {
        ['ocean_hospital'] = {
            coords = vec4(-1851.4229, -337.5259, 49.4468, 142.7650),
            ped = 's_m_m_doctor_01',
            anim = {dict = 'amb@world_human_clipboard@male@idle_a', clip = 'idle_a', flag = 1},
            prop = {model = 'p_amb_clipboard_01', bone = 36029, coords = vec3(0.16, 0.08, 0.1), rot = vec3(-130.0, -50.0, 0.0)},
        },
    },

    Shops = {
        ['ocean_hospital'] = {
            label = 'Szafka Medyczna',
            blip = {name = locale('cabinet'), sprite = 59, scale = 0.85, color = 25},
            coords = vec4(-1827.5374, -382.4386, 49.4049, 297.3622),
            ped = 's_m_m_paramedic_01',
            anim = {dict = 'amb@world_human_clipboard@male@idle_a', clip = 'idle_a', flag = 1},
            prop = {model = 'p_amb_clipboard_01', bone = 36029, coords = vec3(0.16, 0.08, 0.1), rot = vec3(-130.0, -50.0, 0.0)},
            jobRestricted = true,
            items = {
                {name = 'medicbag', price = 0},
                {name = 'ambulance_gps', price = 0},
                {name = 'wheelchair', price = 0},
                {name = 'crutch', price = 0},
                {name = 'stretcher', price = 0},
                {name = 'bodybag', price = 0},
                {name = 'bandage', price = 0},
                {name = 'icepack', price = 0},
                {name = 'ointment', price = 0},
                {name = 'defibrilator', price = 0},
                {name = 'splint', price = 0},
                {name = 'suture_kit', price = 0},
                {name = 'morphine', price = 0},
                {name = 'medical_kit', price = 0},
                {name = 'disinfectant', price = 0},
                {name = 'advanced_medical_kit', price = 0},
                {name = 'blood_bag_250', price = 0},
                {name = 'blood_bag_500', price = 0},
                {name = 'antipyretics', price = 0},
                {name = 'painkillers', price = 0},
                {name = 'gauze', price = 5},
                {name = 'adrenaline', price = 10},
                {name = 'cyclonamine', price = 15},
                {name = 'tourniquet', price = 20},
            }
        },

        ['ocean_hospital_pharmacy'] = {
            label = 'Apteka Szpitalna',
            blip = {name = locale('pharmacy'), sprite = 403, scale = 0.85, color = 69},
            coords = vec4(-1830.4547, -381.1187, 49.4034, 45.9328),
            ped = 's_m_m_paramedic_01',
            items = {
                {name = 'gauze', price = 50},
                {name = 'adrenaline', price = 100},
                {name = 'bandage', price = 200},
                {name = 'cyclonamine', price = 300},
                {name = 'tourniquet', price = 500},
            }
        },
    },

    Garages = {
        ['ocean_hospital'] = {
            blip = {sprite = 225, color = 1, scale = 0.8, label = locale('garage')},
            coords = vec4(-1834.4836, -380.1911, 40.7086, 50.8544),
            ped = 's_m_m_paramedic_01',
            anim = {dict = 'amb@world_human_clipboard@male@idle_a', clip = 'idle_a', flag = 1},
            prop = {model = 'p_amb_clipboard_01', bone = 36029, coords = vec3(0.16, 0.08, 0.1), rot = vec3(-130.0, -50.0, 0.0)},
            spawnInVehicle = true,
            platePrefix = 'EMS',
            parkDistance = 10.0,
            vehicles = {
                ['ambulance'] = {
                    label = 'Karetka',
                    image = 'https://docs.fivem.net/vehicles/ambulance.webp',
                    mods = {
                        [0] = 1,
                    },
                    allowedGrades = {0, 1, 2, 3, 4, 5},
                }
            },
            spawnPoints = {
                vec4(-1849.1039, -377.7440, 40.5503, 231.9197),
                vec4(-1846.1467, -373.7908, 40.5516, 231.2046),
                vec4(-1847.8746, -384.8202, 40.5230, 318.9889),
                vec4(-1845.6439, -389.7641, 40.4969, 319.4138)
            }
        },

        ['ocean_hospital_heli'] = {
            blip = {sprite = 759, color = 1, scale = 0.8, label = locale('helipad')},
            coords = vec4(-1850.1461, -354.0881, 58.0422, 140.4380),
            ped = 's_m_m_paramedic_01',
            anim = {dict = 'amb@world_human_clipboard@male@idle_a', clip = 'idle_a', flag = 1},
            prop = {model = 'p_amb_clipboard_01', bone = 36029, coords = vec3(0.16, 0.08, 0.1), rot = vec3(-130.0, -50.0, 0.0)},
            spawnInVehicle = true,
            platePrefix = 'EMS',
            parkDistance = 15.0,
            vehicles = {
                ['maverick'] = {
                    label = 'Helikopter Maverick',
                    image = 'https://docs.fivem.net/vehicles/maverick.webp',
                    mods = {
                        [0] = -1,
                    },
                    allowedGrades = {0, 1, 2, 3, 4, 5},
                }
            },
            spawnPoints = {
                vec4(-1867.3107, -352.7115, 58.4283, 141.9469),
                vec4(-1832.4619, -380.9717, 58.4286, 141.4672),
            }
        },
    },

    Elevators = {
        ['ocean_hospital'] = {
            {
                coords = vec3(-1830.6069, -337.2433, 84.0588), -- dach/roof
                jobRestricted = true,
                floors = {
                    {label = locale('2 piętro'), coords = vec4(-1835.8683, -339.4786, 58.1575, 145.5891)},
                    {label = locale('1 piętro'), coords = vec4(-1837.4257, -337.5794, 53.7798, 145.5891)},
                    {label = locale('recepcja'), coords = vec4(-1843.7175, -342.5683, 49.4525, 145.5891)},
                    {label = locale('garaż'), coords = vec4(-1846.7959, -343.2624, 41.2482, 145.5891)},
                }
            },
            {
                coords = vec3(-1837.0421, -339.5841, 58.1574), -- 2 piętro/second floor
                 jobRestricted = true,
                floors = {
                    {label = locale('Dach'), coords = vec4(-1829.2218, -336.7413, 84.0602, 145.5891)},
                    {label = locale('1 piętro'), coords = vec4(-1837.4257, -337.5794, 53.7798, 145.5891)},
                    {label = locale('recepcja'), coords = vec4(-1843.7175, -342.5683, 49.4525, 145.5891)},
                    {label = locale('garaż'), coords = vec4(-1846.7959, -343.2624, 41.2482, 145.5891)},
                }
            },
            {
                coords = vec3(-1838.8954, -337.4684, 53.7798), -- 1 piętro/first floor
                floors = {
                    {label = locale('Dach'), coords = vec4(-1829.2218, -336.7413, 84.0602, 145.5891)},
                    {label = locale('2 piętro'), coords = vec4(-1835.8683, -339.4786, 58.1575, 145.5891)},
                    {label = locale('recepcja'), coords = vec4(-1843.7175, -342.5683, 49.4525, 145.5891)},
                    {label = locale('garaż'), coords = vec4(-1846.7959, -343.2624, 41.2482, 145.5891)},
                }
            },
            {
                coords = vec3(-1844.6992, -342.1879, 49.4526), -- recepcja/reception
                floors = {
                    {label = locale('Dach'), coords = vec4(-1829.2218, -336.7413, 84.0602, 145.5891)},
                    {label = locale('2 piętro'), coords = vec4(-1835.8683, -339.4786, 58.1575, 145.5891)},
                    {label = locale('1 piętro'), coords = vec4(-1837.4257, -337.5794, 53.7798, 145.5891)},
                    {label = locale('garaż'), coords = vec4(-1846.7959, -343.2624, 41.2482, 145.5891)},
            },
            {
                coords = vec3(-1847.9430, -342.7760, 41.2481), -- garaż/garage
                floors = {
                    {label = locale('Dach'), coords = vec4(-1829.2218, -336.7413, 84.0602, 145.5891)},
                    {label = locale('2 piętro'), coords = vec4(-1835.8683, -339.4786, 58.1575, 145.5891)},
                    {label = locale('1 piętro'), coords = vec4(-1837.4257, -337.5794, 53.7798, 145.5891)},
                    {label = locale('recepcja'), coords = vec4(-1843.7175, -342.5683, 49.4525, 145.5891)},
                }
            },
            }
        }
    }
}
