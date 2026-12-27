return {
    -- jobs from Config.Jobs (config/main.lua) that work at this workshop; the business name and
    -- boss grades come from there. List several to share the workshop: every job keeps its own
    -- money, parts storage, shared stash and orders. Add `label = '...'` to name the location.
    jobs = { 'mechanic' },
    -- map blip of the workshop (leave it out for none); label defaults to the business name
    blip = { coords = vec3(-211.7, -1324.5, 30.9), sprite = 446, color = 47, scale = 0.8 },
    tuningZones = {
        { coords = vec3(-211.7, -1324.5, 30.9), radius = 12.0 }
    },
    workOrderStorage = { coords = vec3(-228.41, -1329.53, 30.78), radius = 1.5 },
    -- lockers (Config.Stashes): type = 'personal' (own locker per mechanic) or 'shared' (crew stash)
    -- on the green lockers at the back bay's north wall
    stashes = {
        { type = 'personal', coords = vec3(-225.1, -1320.2, 30.89), radius = 1.0 },
        { type = 'shared', coords = vec3(-223.9, -1320.2, 30.89), radius = 1.0 }
    },
    -- courier spawn for 'npc' deliveries (walks from here to the storage). Inside the main door with
    -- a clear straight walk to the storage: the workshop has no navmesh inside
    deliveryPoint = { coords = vec4(-205.5, -1326.0, 29.89, 100.0) },
    -- self-pickup point for orders placed with 'I will collect it myself'
    partsPickup = { coords = vec3(-424.8, -2789.9, 6.0), radius = 2.0 },
    -- the road the courier takes on the PC's delivery map, from the supplier to the workshop. Without
    -- one the map draws a straight line between partsPickup and deliveryPoint
    courierRoute = {
        vec2(-424.4, -2790.2), vec2(-380.0, -2791.4), vec2(-320.0, -2700.5), vec2(-275.6, -2618.1), vec2(-32.0, -2618.1),
        vec2(160.0, -2615.6), vec2(196.0, -2585.3), vec2(286.0, -2518.6), vec2(340.0, -2470.1), vec2(354.4, -2312.5),
        vec2(358.0, -2191.3), vec2(328.0, -2167.0), vec2(256.0, -2082.1), vec2(196.0, -2033.6), vec2(4.0, -2033.6),
        vec2(-80.0, -2057.9), vec2(-146.0, -2082.1), vec2(-146.0, -1973.0), vec2(-176.0, -1912.4), vec2(-242.0, -1833.6),
        vec2(-320.0, -1821.4), vec2(-380.0, -1815.4), vec2(-398.0, -1766.9), vec2(-386.0, -1706.3), vec2(-332.0, -1609.3),
        vec2(-278.0, -1500.1), vec2(-269.6, -1427.4), vec2(-269.6, -1360.7), vec2(-202.4, -1340.1)
    },
    -- the engine swap job: where the workshop's hoist, the engine stand and the pallet the new
    -- engine arrives on stand (x, y, floor z, heading)
    -- an engine corner along the back bay's workbench wall, in front of the 2-post lift (the car
    -- goes up nose first towards it); the red tool chest between stand and hoist stays free for
    -- the work order storage
    -- more than one hoist: a list, engineSwap = { { hoist = ..., stand = ..., pallet = ... }, { ... } }
    -- (a job uses the hoist closest to the car)
    engineSwap = {
        hoist = vec4(-227.9, -1327.5, 29.89, 270.0),
        stand = vec4(-227.7, -1331.4, 29.89, 0.0),
        pallet = vec4(-227.8, -1325.3, 29.89, 0.0)
    },
    -- car lifts: park a vehicle on the spot to raise it (oil changes happen underneath)
    -- options per lifter:
    --   spawnProp = false -> use a lift prop already present on the map at these
    --                        coords (mapped interior/ymap) instead of spawning one
    --   model = `prop_carlift_02` -> override the spawned lift model
    lifters = {
        { coords = vec4(-221.6751, -1329.5391, 29.8504, 90.9356) },
        -- inside the Benny's workshop floor (adjust coords to taste)
        -- { coords = vec4(-205.5, -1302.5, 30.9, 270.0) }
    },
    -- dyno bays: the vehicle has to be parked on one for the tablet's Dyno app to run a pull.
    -- options per bay:
    --   radius = 2.5      -> how close to coords the vehicle must stand
    --   spawnProp = false -> the platform is already part of the map, spawn nothing
    --   model = 'my_dyno' -> a streamed dyno prop instead of Config.Dyno.run.platformModel
    --   screen = { coords = vec4(x, y, z, heading) } -> TV showing the run live (leave it out for no TV);
    --            add model = '...' to use another TV prop than Config.Dyno.screen.model
    -- workshop PCs for ECU mapping (Config.Ecu.workflow = 'pc'): coords = the desk's base on the floor
    -- and, as the 4th value, the way the mechanic faces when sitting at it. Desk, monitor, tower, keyboard and
    -- mouse are spawned (Config.Ecu.pc.props); spawnProp = false uses a desk that is part of the map.
    -- the tuning station under the Declasse catwalk: desk beside the dyno, the TV above both
    -- (add more { coords = ... } lines for more PCs)
    ecuPcs = {
        { coords = vec4(-212.45, -1333.72, 29.89, 180.0) }
    },
    -- company flatbeds (Config.Flatbed): the clerk opens the fleet garage, trucks are taken out
    -- at `spawn` and stored anywhere within Config.Flatbed.storeRange of it.
    -- PLACEHOLDER POSITIONS: put the clerk on the lot and the spawn on a free, open road spot
    fleetGarage = {
        ped = { coords = vec4(-196.5, -1309.5, 31.3, 90.0) },
        spawn = { coords = vec4(-188.0, -1300.0, 31.3, 270.0) }
    },
    -- NPC customers (config/npccustomers.lua): where they come from, park and wait.
    -- PLACEHOLDER POSITIONS: put the spots on free parking places in front of the workshop
    npcCustomers = {
        -- spawn = vec4(x, y, z, heading), -- optional road point they drive in from
        spots = {
            { car = vec4(-192.0, -1306.0, 31.3, 270.0), wait = vec4(-199.60, -1309.47, 31.29, 0.00) },
            { car = vec4(-192.0, -1312.0, 31.3, 270.0), wait = vec4(-199.60, -1309.47, 31.29, 0.00) }
        }
    },
    -- against the south wall, ramp towards the hall (cars drive straight on from the display
    -- floor); the TV hangs on the wall above the bay's front and the ECU PC desk. If you see the
    -- back of the TV, add 180 to its 4th value (heading)
    dynos = {
        {
            coords = vec4(-215.0, -1330.7, 29.89, 180.0),
            screen = { coords = vec4(-213.0, -1334.3, 32.02, 180.0) }
        }
    }
}