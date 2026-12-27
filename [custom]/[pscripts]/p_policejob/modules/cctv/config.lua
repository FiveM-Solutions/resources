while not Config do Citizen.Wait(1) end

Config.CCTV = {
    ---@field enabled: boolean [master toggle for the CCTV feature]
    enabled = true,

    ---@field creatorAccess: table [job names allowed to place/manage cameras - list of strings]
    creatorAccess = {'police', 'sheriff'},

    ---@field defaultJobs: table [job names allowed to view cameras - list of strings]
    defaultJobs = {'police', 'sheriff'},

    ---@field loadDistance: number [distance (metres) at which camera props stream in]
    loadDistance = 150.0,

    ---@field placementMode: string ['gizmo' = full move/rotate editor (requires the object_gizmo resource, falls back to raycast if it isn't running), 'raycast' = aim at a wall/pole, scroll to rotate, E to place]
    placementMode = 'gizmo',

    ---@field raycastDistance: number [max placement distance (metres) in raycast mode]
    raycastDistance = 20.0,

    ---@field models: table [placeable camera props - list of { label: string, model: string }]
    models = {
        {label = 'Camera 1', model = 'prop_cctv_cam_01a'},
        {label = 'Camera 2', model = 'prop_cctv_cam_01b'},
        {label = 'Camera 3', model = 'prop_cctv_cam_02a'},
        {label = 'Camera 4', model = 'prop_cctv_cam_03a'},
        {label = 'Camera 5', model = 'prop_cctv_cam_04a'},
        {label = 'Camera 6', model = 'prop_cctv_cam_04c'},
        {label = 'Camera 7', model = 'prop_cctv_cam_05a'},
        {label = 'Camera 8', model = 'prop_cctv_cam_06a'},
        {label = 'Camera 9', model = 'prop_cctv_cam_07a'},
    },

    ---@field cameraRotation: table [pan/tilt limits while viewing - { speed: number, minPitch/maxPitch/minHeading/maxHeading: number }]
    cameraRotation = {
        speed = 0.3,
        minPitch = -45.0,
        maxPitch = 45.0,
        minHeading = -180.0,
        maxHeading = 180.0
    },

    ---@field cameraOffset: number [distance (metres) the view camera sits from the prop]
    cameraOffset = 2.0,

    ---@field teleportDistance: number [max distance (metres) a camera can be reached/teleported to]
    teleportDistance = 100.0,

    ---@field screenEffect: table [post-fx applied to the CCTV view - { name: string, looped: boolean }]
    screenEffect = {
        name = 'CamPushInNeutral',
        looped = true
    },

    ---@field damage: table [camera damage settings - { enabled: boolean, healthThreshold: number, autoRepairTime: number, breakDistance: number }]
    damage = {
        enabled = true,
        healthThreshold = 0,

        ---@field autoRepairTime: number [time (ms) after which a broken camera repairs itself; 0 disables auto-repair]
        autoRepairTime = 5 * 60 * 1000,

        ---@field breakDistance: number [max distance (metres) a player may be from a camera to break it server-side]
        breakDistance = 10.0,

        -- "Camera offline" alert to police when a camera is shot, sprayed or hacked
        offlineAlert = true,
    },

    -- Motion alerts: chosen cameras alert police when somebody who is not police moves in front of them during
    -- the given hours (24h, server time; from > to wraps over midnight). Every alert is kept in a short motion
    -- log officers open with /cctvlog (time, camera, number of people).
    -- cameras = list of camera ids (see /cctv_editor) or 'all'.
    motion = { enabled = true, cameras = {}, radius = 12.0, hours = { from = 22, to = 6 }, cooldown = 180, interval = 5, logMinutes = 30, command = 'cctvlog' },

    ---@field interactions: table [target options on camera props: officers repair offline cameras, anyone with a spray can blinds one]
    interactions = {
        ---@field distance: number [target distance (metres) - cameras hang high, keep it generous]
        distance = 4.5,

        ---@field repairTime: number [time (ms) an officer needs to repair an offline camera]
        repairTime = 10000,

        ---@field repairItem: string|false [item needed to repair (not consumed) - false = no item needed]
        repairItem = false,

        ---@field repairAnim: table [animation while repairing - { dict: string, clip: string, flag: number }]
        repairAnim = {dict = 'mini@repair', clip = 'fixing_a_ped', flag = 1},

        ---@field sprayTime: number [time (ms) needed to spray-paint a lens]
        sprayTime = 5000,

        ---@field sprayItem: string|false [item needed to spray-paint a lens - false disables spray-painting]
        sprayItem = 'spraycan',

        ---@field consumeSprayItem: boolean [remove one spray item after a successful spray]
        consumeSprayItem = true,

        ---@field sprayAnim: table [animation while spraying - { dict: string, clip: string, flag: number }]
        sprayAnim = {dict = 'switch@franklin@lamar_tagging_wall', clip = 'lamar_tagging_wall_loop_lamar', flag = 1},

        -- Hacking a camera offline with an item: a skill check, then `hackTime` of work. false = off
        hackItem = 'hack_device',
        hackTime = 8000,
        hackSkill = { 'easy', 'medium', 'medium' },
        consumeHackItem = false,
        hackAnim = {dict = 'anim@heists@prison_heiststation@cop_reactions', clip = 'cop_b_idle', flag = 1},
    },

    ---@field facial: table [facial recognition through the installed cameras: snapshots run on demand, the watchlist scan only runs while someone is flagged]
    facial = {
        ---@field enabled: boolean [master toggle for facial recognition (snapshots + watchlist)]
        enabled = true,

        ---@field jobs: table [job names allowed to take snapshots, browse them and manage the watchlist - list of strings]
        jobs = {'police', 'sheriff'},

        ---@field snapshotKey: number [control id that takes a snapshot while viewing a camera (38 = E)]
        snapshotKey = 38,

        ---@field snapshotKeyLabel: string [key label shown in the CCTV key hints]
        snapshotKeyLabel = 'E',

        ---@field snapshotCooldown: number [time (ms) between two snapshots of the same officer]
        snapshotCooldown = 5000,

        ---@field uploadImage: boolean [capture the camera view as an image through the camera module's media provider (falls back to a record without image)]
        uploadImage = true,

        ---@field snapshotItem: string|false [item handed to the officer for every snapshot (metadata: snapshot id, camera, time, image) - false = record only. Register the item in your inventory first]
        snapshotItem = false,

        ---@field maxSubjects: number [max people analysed in one snapshot (closest first)]
        maxSubjects = 6,

        ---@field fov: number [vertical field of view (degrees) of the camera view - must match the CCTV view (70.0)]
        fov = 70.0,

        ---@field aspectRatio: number [screen aspect used for the horizontal field of view]
        aspectRatio = 16 / 9,

        ---@field maxDistance: number [beyond this distance (metres) a face is never recognised]
        maxDistance = 30.0,

        ---@field idealDistance: number [up to this distance (metres) distance costs no confidence]
        idealDistance = 8.0,

        ---@field idealFaceAngle: number [face turned up to this many degrees away from the lens costs no confidence]
        idealFaceAngle = 25.0,

        ---@field maxFaceAngle: number [face turned further than this (degrees) from the lens = face not visible]
        maxFaceAngle = 75.0,

        ---@field idealElevation: number [camera up to this many degrees above the face costs no confidence]
        idealElevation = 30.0,

        ---@field maxElevation: number [camera this steep above the face (degrees) gives the worst elevation factor]
        maxElevation = 70.0,

        ---@field baseConfidence: number [confidence (0-1) of a perfect frontal, close, daylight, uncovered shot]
        baseConfidence = 0.93,

        ---@field maxConfidence: number [hard cap (0-1) - recognition is never 100%]
        maxConfidence = 0.97,

        ---@field minConfidence: number [below this (0-1) the face is reported as too unclear to compare]
        minConfidence = 0.30,

        ---@field jitter: number [random +/- spread (0-1) applied once per capture]
        jitter = 0.05,

        ---@field factors: table [multipliers applied to the confidence - { minDistance: worst distance factor, maxFaceAngle: worst face-angle factor, maxElevation: worst elevation factor, edgeOfFrame: factor at the edge of the frame, hat: wearing a hat/cap, glasses: wearing glasses, vehicle: subject inside a vehicle }]
        factors = {
            minDistance = 0.40,
            maxFaceAngle = 0.45,
            maxElevation = 0.60,
            edgeOfFrame = 0.85,
            hat = 0.85,
            glasses = 0.85,
            vehicle = 0.80,
        },

        ---@field night: table [darkness penalty - { startHour: number, endHour: number, multiplier: number, interiorsLit: boolean (cameras inside interiors ignore the night) }]
        night = {
            startHour = 21,
            endHour = 6,
            multiplier = 0.70,
            interiorsLit = true,
        },

        ---@field coverings: table [what hides a face - per ped model name, 'default' is used for any model not listed. Drawable/prop ids depend on your clothing packs: verify them in your clothing menu]
        coverings = {
            ---@field openMasks: table [mask (component 1) drawables that leave the face visible - every other mask drawable covers the face]
            openMasks = {
                default = {0},
            },

            ---@field faceHats: table [hat (prop 0) ids that cover the face: full-face helmets, welding masks... any other hat only lowers confidence]
            faceHats = {
                mp_m_freemode_01 = {16, 17, 18, 38, 50, 52, 62, 91, 92, 111, 115, 116, 117, 118, 119, 125, 126},
                mp_f_freemode_01 = {15, 16, 17, 37, 49, 51, 61, 90, 91, 110, 114, 115, 116, 117, 118, 124, 125},
                default = {},
            },

            ---@field faceGlasses: table [glasses (prop 1) ids that cover the face (e.g. night-vision / full goggles) - any other glasses only lower confidence]
            faceGlasses = {
                default = {},
            },
        },

        ---@field watchlist: table [flag a booked person - any working camera that sees their uncovered face may raise a dispatch alert]
        watchlist = {
            ---@field enabled: boolean [false = no watchlist and no background scan at all]
            enabled = true,

            ---@field interval: number [time (ms) between scans - the scan only loops over flagged players that are online, and is skipped entirely while the watchlist is empty]
            interval = 5000,

            ---@field resolveInterval: number [time (ms) between re-matching flagged names to online players]
            resolveInterval = 15000,

            ---@field fov: number [horizontal cone (degrees) an idle camera covers around its mounting direction (idle cameras sweep, so wider than the view)]
            fov = 140.0,

            ---@field minConfidence: number [sightings below this confidence (0-1) are ignored]
            minConfidence = 0.45,

            ---@field alertChance: number [the alert fires with probability confidence * alertChance, so it is never certain]
            alertChance = 0.85,

            ---@field alertCooldown: number [time (ms) before the same person can raise another alert]
            alertCooldown = 120000,

            ---@field retryCooldown: number [time (ms) before a person that passed a camera without being recognised is checked again]
            retryCooldown = 20000,

            ---@field maxEntries: number [max people on the watchlist]
            maxEntries = 50,

            ---@field alert: table [dispatch alert sent through p_bridge - { code: string, icon: string, priority: 'low'|'medium'|'high', time: number (minutes), blip: table }]
            alert = {
                code = '10-66',
                icon = 'fa-solid fa-video',
                priority = 'medium',
                time = 5,
                blip = {sprite = 604, scale = 1.0, color = 1},
            },
        },
    },
}
