while not Config do Citizen.Wait(1) end

Config.K9 = {
    ---@field enabled: boolean [master toggle for the K9 feature]
    enabled = true,

    ---@field models: table [selectable dogs - list of { name: string, model: string, breed: string }]
    models = {
        { name = 'German Shepherd', model = 'a_c_shepherd', breed = 'german_shepherd' },
        { name = 'Retriever', model = 'a_c_retriever', breed = 'retriever' },
        { name = 'Rottweiler', model = 'a_c_rottweiler', breed = 'rottweiler' },
    },

    ---@field Jobs: nil|boolean|table [who may use it: nil or true = every police job (Config.Jobs from the department maps), false = everyone, or a list { 'police', 'sheriff' } / map { ['police'] = minGrade }]
    Jobs = nil,
    -- e.g. Jobs = { ['police'] = 0, ['sheriff'] = 0 }

    ---@field cert: string | nil [certificate id (Config.Certs.List) needed to spawn a K9, e.g. 'k9'; nil = none]
    cert = nil,

    ---@field health: number [K9 max health]
    health = 200,

    ---@field armor: number [K9 armour]
    armor = 50,

    ---@field despawnDistance: number [auto-despawn the K9 if the handler wanders this far (metres) away]
    despawnDistance = 300.0,

    ---@field vehicle: table [dog-in-vehicle behaviour when the handler calls the dog (follow/heel) while sitting in a vehicle]
    vehicle = {
        ---@field enabled: boolean [calling the dog while in a vehicle makes it jump into a back seat]
        enabled = true,
        ---@field allowFrontSeat: boolean [use the front passenger seat when no back seat is free]
        allowFrontSeat = true,
        ---@field exitWithHandler: boolean [the dog hops out and resumes following when the handler leaves the vehicle]
        exitWithHandler = true,
    },

    ---@field searchDistance: number [max distance (metres) between handler and target to allow a K9 search]
    searchDistance = 5.0,

    ---@field searchDuration: number [how long (milliseconds) the K9 sniffs a suspect before the search result]
    searchDuration = 6000,

    ---@field searchItems: table [item names the K9 flags as illegal when searching a suspect]
    searchItems = {
        'weed_brick',
        'cocaine_brick',
        'meth',
        'lockpick',
        'WEAPON_PISTOL',
    },

    ---@field commandWheel: table [hold-to-talk K9 command wheel: the handler gives a spoken/whistled command that nearby players hear, and the dog reacts]
    commandWheel = {
        ---@field enabled: boolean [enable the K9 command wheel]
        enabled = true,
        ---@field key: string|boolean [key to hold for the wheel (players can rebind it, false = no keybind)]
        key = 'K',
        ---@field holdToOpen: boolean [true = hold, aim, release; false = press to open, click a command]
        holdToOpen = true,
        ---@field command: string|boolean [chat command that opens the wheel (false to disable)]
        command = 'k9wheel',
        ---@field range: number [metres in which other players hear the command]
        range = 25.0,
        ---@field volume: number [0.0 - 1.0 volume at the handler's position (fades out with distance)]
        volume = 0.45,
        ---@field cooldown: number [ms between two commands]
        cooldown = 800,
        ---@field gestures: boolean [play the handler's hand gesture set on each command]
        gestures = true,
        ---@field commands: table [wheel entries, in order - { id, label, icon?, action, sound, gesture? }
        --- action: 'heel' | 'follow' | 'sit' | 'lay' | 'stay' | 'search' | 'attack' | 'release' | 'enter_vehicle' | 'exit_vehicle' | 'dismiss'
        --- sound: { whistle = 'short'|'double'|'triple'|'long'|'rising'|'falling'|'trill' } (built-in synthesized whistle)
        ---        { file = 'k9_sit' } (your own recording: web/build/sounds/k9_sit.ogg - e.g. "Sitz!", "Platz!", "Fass!")
        --- gesture: { dict, clip } upper-body hand signal (optional)]
        commands = {
            { id = 'heel',    label = 'Heel',          icon = 'arrow-back-up', action = 'heel',          sound = { whistle = 'double' },  gesture = { dict = 'gestures@m@standing@casual', clip = 'gesture_come_here_soft' } },
            { id = 'sit',     label = 'Sit',           icon = 'armchair',      action = 'sit',           sound = { whistle = 'short' } },
            { id = 'lay',     label = 'Down',          icon = 'arrow-down',    action = 'lay',           sound = { whistle = 'falling' } },
            { id = 'stay',    label = 'Stay',          icon = 'hand-stop',     action = 'stay',          sound = { whistle = 'long' } },
            { id = 'search',  label = 'Search',        icon = 'search',        action = 'search',        sound = { whistle = 'trill' },   gesture = { dict = 'gestures@m@standing@casual', clip = 'gesture_point' } },
            { id = 'attack',  label = 'Attack',        icon = 'target',        action = 'attack',        sound = { whistle = 'rising' },  gesture = { dict = 'gestures@m@standing@casual', clip = 'gesture_point' } },
            { id = 'release', label = 'Release',       icon = 'hand-off',      action = 'release',       sound = { whistle = 'triple' } },
            { id = 'load',    label = 'Into vehicle',  icon = 'door-enter',    action = 'enter_vehicle', sound = { whistle = 'double' },  gesture = { dict = 'gestures@m@standing@casual', clip = 'gesture_point' } },
            { id = 'unload',  label = 'Out of vehicle', icon = 'door-exit',    action = 'exit_vehicle',  sound = { whistle = 'short' } },
            { id = 'sniff_vehicle', label = 'Sniff vehicle', icon = 'car',  action = 'sniff_vehicle', sound = { whistle = 'trill' },   gesture = { dict = 'gestures@m@standing@casual', clip = 'gesture_point' } },
            { id = 'sniff_person',  label = 'Sniff person',  icon = 'paw',  action = 'sniff_person',  sound = { whistle = 'trill' },   gesture = { dict = 'gestures@m@standing@casual', clip = 'gesture_point' } },
        },
    },

    ---@field track: table [scent tracking: the handler lets the dog smell a bagged trace (blood, fingerprint, DNA, fibre...) and the dog leads to where that person is now, if they are still close]
    track = {
        ---@field enabled: boolean
        enabled = true,
        ---@field types: table [evidence types that carry a scent]
        types = { blood = true, fingerprint = true, dna_trace = true, fiber = true },
        ---@field maxAgeMinutes: number [traces collected longer ago than this are too old to follow]
        maxAgeMinutes = 45,
        ---@field maxDistance: number [the person must be within this many metres of the handler]
        maxDistance = 600.0,
        ---@field fuzz: number [metres of error in where the dog heads (the scent trail is not a GPS)]
        fuzz = 6.0,
        ---@field seconds: number [how long one track lasts]
        seconds = 180,
        ---@field command: string|false [chat command to start a track]
        command = 'k9track',
    },

    ---@field injuries: table [the dog gets hurt: below `injuredAt` health it limps and will not attack; when it goes down it is out of service until treated at a vet point or `outMinutes` pass]
    injuries = {
        ---@field enabled: boolean
        enabled = true,
        ---@field injuredAt: number [share of max health (0-1) below which the dog limps]
        injuredAt = 0.5,
        ---@field limpRate: number [move speed while injured (1.0 = normal)]
        limpRate = 0.6,
        ---@field outMinutes: number [minutes a downed dog is out of service without a vet]
        outMinutes = 30,
        ---@field vetPrice: number [cost of a vet visit, paid by the handler (0 = free)]
        vetPrice = 250,
        ---@field vetAccount: string [account the vet visit is paid from]
        vetAccount = 'bank',
        ---@field vets: table [vet points: treat the deployed dog (heals it) or get a downed dog back into service]
        vets = {
            { coords = vec3(562.15, 2741.05, 42.87), label = 'Animal Ark' },
        },
    },

    ---@field sniff: table [zone-by-zone sniff of a vehicle or a person (command wheel "Sniff vehicle" / "Sniff person", K9 category of the action menu). The dog walks the zones, each turns Clear or Alert; any alert gives probable cause to search]
    sniff = {
        ---@field enabled: boolean [enable Sniff vehicle / Sniff person]
        enabled = true,
        ---@field distance: number [max distance (metres) between the handler and the vehicle / person to start a sniff]
        distance = 6.0,
        ---@field zoneTime: number [ms the dog sniffs at each zone]
        zoneTime = 1500,
        ---@field resultTime: number [ms the result stays on screen]
        resultTime = 6000,
        ---@field items: table [item names the dog alerts on (drugs, weapons...) - checked in the person's inventory / the vehicle's stashes]
        items = {
            'weed_brick',
            'cocaine_brick',
            'meth',
            'WEAPON_PISTOL',
        },
        ---@field vehicleStashes: table [stash ids of a vehicle's trunk / glovebox in your inventory, %s = plate. ox_inventory: 'trunk%s' / 'glove%s' - qb-inventory: 'trunk-%s' / 'glovebox-%s'. Remove a line to skip that stash]
        vehicleStashes = {
            trunk = 'trunk%s',
            glovebox = 'glove%s',
        },
        ---@field noStashAlertChance: number [0-100: chance that a stash zone alerts when your inventory can't read vehicle stashes (no getStashItems support)]
        noStashAlertChance = 0,
        ---@field vehicleZones: table [zones around a vehicle in order - at = vec2(side, length) from -1 to 1 of the model size (x: -1 left, 1 right; y: -1 rear, 1 front); stash = vehicleStashes key that makes this zone alert]
        vehicleZones = {
            { label = 'Driver door',    at = vec2(-1.0, 0.25) },
            { label = 'Passenger door', at = vec2(1.0, 0.25),  stash = 'glovebox' },
            { label = 'Rear doors',     at = vec2(-1.0, -0.35) },
            { label = 'Trunk',          at = vec2(0.0, -1.0),  stash = 'trunk' },
            { label = 'Wheel arches',   at = vec2(1.0, -0.6) },
        },
        ---@field personZones: table [points around a person in metres - at = vec2(right, forward); stash = 'inventory' marks the zone that alerts on the person's inventory]
        personZones = {
            { label = 'Front',     at = vec2(0.0, 0.8) },
            { label = 'Pockets',   at = vec2(0.7, 0.0), stash = 'inventory' },
            { label = 'Back',      at = vec2(0.0, -0.8) },
            { label = 'Left side', at = vec2(-0.7, 0.0) },
        },
    },
}
