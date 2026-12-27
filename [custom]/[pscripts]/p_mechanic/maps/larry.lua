-- Larry's, Route 68 (Harmony / Grand Senora Desert), on the cfx-fm-larrys MLO.
-- The garage has two bays side by side behind the south roller doors: the west bay (open door,
-- the MLO's own 2-post lift) and the east bay (closed roller door, FM-LarrysGDoor1 - open it with
-- your door lock script). The shop counter / office is east of the garage, the carport west of
-- the front lot holds the dyno.
return {
    -- jobs from Config.Jobs (config/main.lua) that work at this workshop; the business name and
    -- boss grades come from there. List several to share the workshop: every job keeps its own
    -- money, parts storage, shared stash and orders. Add `label = '...'` to name the location.
    jobs = { 'mechanic' },
    label = "Larry's",
    -- map blip of the workshop (leave it out for none); label defaults to the business name
    blip = { coords = vec3(1224.97, 2728.43, 38.10), sprite = 446, color = 47, scale = 0.8 },
    -- both bays, the office and the front pavement
    tuningZones = {
        { coords = vec3(1223.5, 2728.5, 38.1), radius = 13.0 }
    },
    -- on the workbench at the north wall, between the two bays
    workOrderStorage = { coords = vec3(1224.0, 2733.45, 38.1), radius = 1.2 },
    -- lockers (Config.Stashes): type = 'personal' (own locker per mechanic) or 'shared' (crew stash)
    -- personal in the red tool chest by the east bay, shared in the blue tool cabinets at the north wall
    stashes = {
        { type = 'personal', coords = vec3(1228.56, 2730.67, 38.2), radius = 1.0 },
        { type = 'shared', coords = vec3(1228.0, 2733.55, 38.1), radius = 1.0 }
    },
    -- courier spawn for 'npc' deliveries (walks from here to the storage): on the lot by the west
    -- entrance, facing the open door of the west bay
    deliveryPoint = { coords = vec4(1215.0, 2701.0, 37.01, 0.0) },
    -- self-pickup point for orders placed with 'I will collect it myself': the loading dock of the
    -- YouTool warehouse on the Senora Fwy
    partsPickup = { coords = vec3(2690.3, 3453.7, 55.0), heading = 180.0, radius = 2.5 },
    -- the road the courier takes on the PC's delivery map, from the supplier to the workshop. Without
    -- one the map draws a straight line between partsPickup and deliveryPoint.
    -- YouTool dock -> round the warehouse -> Senora Fwy south -> Route 68 west -> Larry's lot
    courierRoute = {
        vec2(2690.3, 3453.7), vec2(2690.0, 3445.0), vec2(2705.0, 3431.0), vec2(2740.0, 3424.0), vec2(2777.0, 3430.0),
        vec2(2781.0, 3406.0), vec2(2774.0, 3389.0), vec2(2764.0, 3368.0), vec2(2753.0, 3339.0), vec2(2740.0, 3312.0),
        vec2(2728.0, 3286.0), vec2(2717.0, 3266.0), vec2(2696.0, 3180.0), vec2(2674.0, 3150.0), vec2(2652.0, 3121.0),
        vec2(2625.0, 3088.0), vec2(2600.0, 3062.0), vec2(2574.0, 3036.0), vec2(2548.0, 3011.0), vec2(2512.0, 2979.0),
        vec2(2510.0, 2941.0), vec2(2485.0, 2908.0), vec2(2460.0, 2883.0), vec2(2437.0, 2874.0), vec2(2415.0, 2901.0),
        vec2(2393.0, 2930.0), vec2(2370.0, 2957.0), vec2(2340.0, 2977.0), vec2(2307.0, 2992.0), vec2(2273.0, 3004.0),
        vec2(2238.0, 3011.0), vec2(2202.0, 3011.0), vec2(2131.0, 3006.0), vec2(2060.0, 2996.0), vec2(1990.0, 2983.0),
        vec2(1904.0, 2964.0), vec2(1844.0, 2946.0), vec2(1779.0, 2923.0), vec2(1724.0, 2894.0), vec2(1667.0, 2859.0),
        vec2(1632.0, 2837.0), vec2(1582.0, 2804.0), vec2(1524.0, 2763.0), vec2(1456.0, 2721.0), vec2(1420.0, 2705.0),
        vec2(1381.0, 2690.0), vec2(1350.0, 2684.0), vec2(1312.0, 2683.0), vec2(1269.0, 2682.0), vec2(1230.0, 2687.0),
        vec2(1214.0, 2695.0), vec2(1215.0, 2701.0)
    },
    -- the engine swap job: where the workshop's hoist, the engine stand and the pallet the new
    -- engine arrives on stand (x, y, floor z, heading). The hoist is parked between the bays at the
    -- north wall and pushed to the car; stand and pallet wait between the bays at the doors
    engineSwap = {
        hoist = vec4(1222.3, 2732.4, 37.10, 180.0),
        stand = vec4(1221.6, 2727.4, 37.10, 0.0),
        pallet = vec4(1221.3, 2725.9, 37.10, 0.0)
    },
    -- car lifts: park a vehicle on the spot to raise it (oil changes happen underneath). Cars drive in
    -- nose first through the roller doors (heading 0 = facing the north wall).
    -- options per lifter:
    --   spawnProp = false -> use a lift prop already present on the map at these
    --                        coords (mapped interior/ymap) instead of spawning one
    --   model = `prop_carlift_02` -> override the spawned lift model
    lifters = {
        -- west bay: the MLO's own lift (FM-LarrysLift) between its posts. To have a moving lift here
        -- delete FM-LarrysLift.ydr from cfx-fm-larrys/stream (as the map's readme says) and remove
        -- spawnProp = false
        -- east bay: a full lift, posts clear of the tyre changer at the east side
        { coords = vec4(1225.0, 2728.40, 37.10, 0.0) }
    },
    -- dyno bays: the vehicle has to be parked on one for the tablet's Dyno app to run a pull.
    -- options per bay:
    --   radius = 2.5      -> how close to coords the vehicle must stand
    --   spawnProp = false -> the platform is already part of the map, spawn nothing
    --   model = 'my_dyno' -> a streamed dyno prop instead of Config.Dyno.run.platformModel
    --   screen = { coords = vec4(x, y, z, heading) } -> TV showing the run live (leave it out for no TV);
    --            add model = '...' to use another TV prop than Config.Dyno.screen.model
    -- under the carport west of the lot, drive in from the lot's south end facing north; the TV hangs
    -- on the carport's back wall beside the car. If you see the back of the TV, add 180 to its heading
    dynos = {
        {
            coords = vec4(1218.5531, 2729.9612, 37.1015, 0.9506),
            screen = { coords = vec4(1218.5, 2733.5, 38.76, 0.0), }
        }
    },
    -- workshop PCs for ECU mapping (Config.Ecu.workflow = 'pc'): coords = the desk's base on the floor
    -- and, as the 4th value, the way the mechanic faces when sitting at it. Desk, monitor, tower, keyboard and
    -- mouse are spawned (Config.Ecu.pc.props); spawnProp = false uses a desk that is part of the map.
    -- in the shop office, against the front windows right of the entrance door
    ecuPcs = {
        { coords = vec4(1234.0, 2724.65, 37.22, 180.0) }
    },
    -- company flatbeds (Config.Flatbed): the clerk opens the fleet garage, trucks are taken out
    -- at `spawn` and stored anywhere within Config.Flatbed.storeRange of it.
    -- clerk at the east end of the front pavement, trucks out on the east side of the lot facing the
    -- east entrance onto Route 68
    fleetGarage = {
        ped = { coords = vec4(1243.5, 2718.0, 38.01, 180.0) },
        spawn = { coords = vec4(1243.5, 2703.0, 37.3, 180.0) }
    },
    -- NPC customers (config/npccustomers.lua): where they come from, park and wait.
    -- they come in on Route 68 from the east, park nose first in the three marked spaces of the lot
    -- and wait on the pavement in front of the garage
    npcCustomers = {
        spawn = vec4(1349.75, 2684.0, 36.72, 91.5),
        spots = {
            { car = vec4(1224.7, 2708.9, 37.1, 0.0), wait = vec4(1223.1063, 2710.6997, 38.0072, 357.9615) },
            { car = vec4(1228.4, 2708.9, 37.1, 0.0), wait = vec4(1226.6957, 2711.4167, 38.0073, 357.7137) },
            { car = vec4(1232.2, 2708.9, 37.1, 0.0), wait = vec4(1230.5762, 2711.4458, 38.0073, 359.8427) }
        }
    }
}
