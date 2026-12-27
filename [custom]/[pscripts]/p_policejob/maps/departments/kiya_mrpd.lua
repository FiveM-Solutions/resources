return {
    jobs = {
        ['sheriff'] = 0,
        ['police'] = 0,
    },
    -- BOLO board TV(s) (modules/bolo): screen = { topLeft, topRight, bottomLeft } world corners (16:9) on a
    -- wall / TV of your briefing room; coords = the "Add to BOLO" / "Manage BOLOs" target. Fill in and uncomment.
    bolo = {
        -- { coords = vec3(0.0, 0.0, 0.0), radius = 1.0, distance = 3.0, screen = { vec3(0.0, 0.0, 0.0), vec3(0.0, 0.0, 0.0), vec3(0.0, 0.0, 0.0) } },
    },

    -- Front desk kiosk(s) (modules/frontdesk): reports, weapon licence, impounded vehicles, status lookup.
    frontdesk = {
        -- { coords = vec3(0.0, 0.0, 0.0), radius = 0.8, distance = 2.0 },
    },


    blips = {
        {label = 'Mission Row Police Dept.', coords = vec3(440.2935, -983.1588, 30.7107), sprite = 60, color = 29, scale = 0.95},
    },

    trashes = {
        { coords = vec3(444.7488, -988.6925, 30.7222), radius = 1.0000, distance = 2.0000 },
    },

    lockers = {
        { coords = vec3(465.5076, -996.6069, 31.0527), radius = 1.0000, distance = 2.0000 },
        { coords = vec3(465.5803, -999.5976, 31.0278), radius = 1.0000, distance = 2.0000 },
    },

    wardrobes = {
        { coords = vec3(468.9814, -998.8068, 31.0018), radius = 1.0000, distance = 2.0000 },
        { coords = vec3(468.9814, -1001.0766, 31.0135), radius = 1.0000, distance = 2.0000 },
    },

    cctv = {
        { coords = vec3(465.2229, -997.1791, 35.5061), radius = 1.0000, distance = 2.0000, label = 'Watch cameras' },
    },

    bells = {
        {
            coords = vec3(445.8585, -980.6816, 30.4173), radius = 0.7500, distance = 2.0000,
            jobs = { ['sheriff'] = true, ['police'] = true },
        },
    },

    duty = {
        {
            coords = vec4(445.1548, -994.8954, 30.7107, 94.0000),
            radius = 1.2000,
            distance = 2.0000,
            ped = {
                model = 's_m_y_cop_01',
                scenario = 'WORLD_HUMAN_CLIPBOARD',
            },
        },
    },

    armouries = {
        {
            coords = vec4(455.0517, -999.8414, 30.7107, 0.0000),
            ped = {
                model = 's_m_y_cop_01',
                scenario = 'WORLD_HUMAN_GUARD_STAND',
                onCreate = function(ped) end
            },
            items = {
                {name = 'WEAPON_PISTOL', price = 100, category = 'weapons'},
                {name = 'WEAPON_COMBATPISTOL', price = 100, category = 'weapons'},
                {name = 'WEAPON_PUMPSHOTGUN', price = 100, category = 'weapons'},
                {name = 'WEAPON_CARBINERIFLE', price = 1000, category = 'weapons'},
                {name = 'WEAPON_STUNGUN', price = 100, category = 'weapons'},
                {name = 'WEAPON_FLASHLIGHT', price = 0, category = 'weapons'},
                {name = 'WEAPON_NIGHTSTICK', price = 100, category = 'weapons'},
                {name = 'handcuffs', price = 100, category = 'misc'},
                {name = 'bodycam', price = 100, category = 'misc'},
                {name = 'radio', price = 50, category = 'misc'},
            }
        },
    },

    extras = {
        {coords = vector3(448.7201, -972.9406, 25.7097), size = 10, label = 'Extras'},
    },

    garages = {
        ['garage_1'] = {
            label = 'Mission Row Garage',
            blip = {
                enabled = false,
                coords  = vector3(0.0000, 0.0000, 0.0000),
                sprite  = 357,
                color   = 3,
                scale   = 0.75,
                label   = 'Police Garage',
            },
            ped = {
                model    = 's_m_y_cop_01',
                coords   = vec4(441.9193, -981.9096, 25.7097, 183.0000),
                anim     = { dict = 'amb@world_human_cop_idles@male@idle_b', clip = 'idle_e' },
                onCreate = function(ped) end,
            },
            allowedJobs = {
                ['sheriff'] = 0,
                ['police'] = 0,
            },
            spawnPoints = {
                vector4(442.0880, -985.0317, 25.7097, 281.0000),
                vector4(442.1795, -988.4031, 25.7097, 278.0000),
                vector4(441.6623, -991.8844, 25.7097, 280.0000),
            },
            heliSpawnPoints = {
                vector4(449.6885, -981.3234, 43.6913, 102.0000),
            },
        },
    },

    laboratories = {
        {
            coords  = vec3(460.5271, -1009.6997, 26.5011),
            heading = 0.0000,
            label   = 'LSPD Crime Lab',
            jobs    = {['sheriff'] = 0, ['police'] = 0},
            blip    = {sprite = 458, color = 38, scale = 0.7, label = 'Crime Lab'},
        },
    },

    vehicleShops = {
        ['vshop_1'] = {
            label = 'Police Vehicle Shop',
            blip = {
                enabled = false,
                coords  = vector3(0.0000, 0.0000, 0.0000),
                sprite  = 326,
                color   = 29,
                scale   = 0.8,
                label   = 'Police Vehicle Shop',
            },
            ped = {
                model    = 's_m_y_cop_01',
                coords   = vec4(427.1924, -974.7437, 25.7097, 273.0000),
                scenario = 'WORLD_HUMAN_CLIPBOARD',
            },
            camera = {
                coords  = vector3(425.5813, -975.3476, 29.1428),
                pointAt = vector3(426.8061, -984.5930, 25.7097),
                fov     = 60.0000,
            },
            vehicleSpawn  = vector4(426.3769, -985.1151, 25.7097, 282.0000),
            purchaseSpawn = vector4(426.2914, -991.4526, 25.7097, 283.0000),
            allowedJobs = {
                ['sheriff'] = 0,
                ['police'] = 0,
            },
        },
    },

    mugshots = {
        ['mugshot_1'] = {
            coords       = vector3(470.6109, -978.5654, 26.2595),
            photoCoords  = vector3(469.1702, -974.2226, 26.3864),
            cameraCoords = vector3(468.9830, -973.7943, 27.8021),
            cameraFov    = 40.0000,
            jobs = {
                ['police'] = 0,
            },
        },
    },

    bodycams = {
        ['bodycam_1'] = {
            coords = vector3(471.2944, -1002.1573, 35.4937),
            radius = 0.5000,
            jobs = {
                ['sheriff'] = 0,
                ['police'] = 0,
            },
        },
    },

    -- Interrogation room(s) (modules/interrogation). `coords` = target in the observation room,
    -- `camera` = one-way mirror camera vec4(x, y, z, heading) with `pitch` / `fov`,
    -- `room` = centre of the interview room, `radius` = who counts as "in the room" (metres).
    -- !! PLACEHOLDER COORDS (copied near the bodycam point) - set them to this map's interview room !!
    interrogations = {
        {
            label = 'Interview room 1',
            coords = vec3(471.29, -1002.16, 35.49),
            camera = vec4(472.79, -1002.16, 36.69, 90.0),
            pitch = -15.0, fov = 60.0,
            room = vec3(469.29, -1002.16, 35.49),
            radius = 3.0,
        },
    },
}
