while not Config do Citizen.Wait(1) end

Config.Evidences = {
    ---@field enabled: boolean [master toggle for the evidence system]
    enabled = true,

    ---@field MaxWorldEvidences: number [max evidences kept world-wide (oldest removed first)]
    MaxWorldEvidences = 500,

    ---@field MaxPerArea: number [max evidences kept within AreaRadius (oldest in that cell removed first)]
    MaxPerArea = 20,

    ---@field AreaRadius: number [radius (metres) used for the per-area evidence cap]
    AreaRadius = 50.0,

    ---@field StreamDistance: number [only evidences within this range (metres) are sent/rendered to a client]
    StreamDistance = 90.0,

    ---@field StreamInterval: number [interval (ms) between server->client stream refreshes]
    StreamInterval = 1500,

    ---@field RenderDistance: number [distance (metres) at which the 3D prop/glow becomes visible]
    RenderDistance = 25.0,

    ---@field InteractDistance: number [distance (metres) at which evidence can be collected]
    InteractDistance = 1.8,

    ---@field Interactive: boolean [officers collect evidence by hand in the world (tweezers into a bag, swab, fingerprint powder) instead of a progress bar; each type picks its way with `collect`]
    Interactive = true,

    ---@field SceneMarkers: boolean [evidence in the world is shown as a numbered scene marker (prop_pj_ev_marker_1..9) with the item itself lying beside it (casing, cigarette butt, glass...) instead of each type's `prop`]
    SceneMarkers = true,

    ---@field Quality: table [sample quality 0-100 written on the evidence bag - { min: lowest it can get, ageLoss: lost by the time the trace would expire, mistakeLoss: lost per mistake while collecting }]
    Quality = { min = 30, ageLoss = 40, mistakeLoss = 10 },

    ---@field ReconstructionItem: string [item that reveals nearby evidence as non-collectable holograms]
    ReconstructionItem = 'evidence_reconstructor',

    ---@field ReconstructionRadius: number [reveal radius (metres) for the reconstruction tool]
    ReconstructionRadius = 30.0,

    ---@field ReconstructionDuration: number [how long (ms) the reconstruction reveal lasts]
    ReconstructionDuration = 25 * 1000,

    ---@field ResultsInItemMetadata: boolean [write analysis results onto the evidence item itself: readable description (shown in inventory tooltips that support metadata.description, e.g. ox_inventory) plus flat result_* metadata keys - for servers that don't want the results to live only in the crime lab UI]
    ResultsInItemMetadata = true,

    ---@field StorageStashPrefix: string [prefix used to build the long-term evidence storage stash id]
    StorageStashPrefix = 'p_policejob_evidence_storage',

    ---@field StorageStashSlots: number [slots in the evidence storage stash]
    StorageStashSlots = 200,

    ---@field StorageStashWeight: number [max weight (grams) of the evidence storage stash]
    StorageStashWeight = 500000,

    ---@field LegacyLabStash: string|false [v2 lab stash id (the old lab "Open locker"); on start its leftover items are moved into the LegacyLabTarget evidence storage locker (ox_inventory only, v2's lab never supported other inventories). false = skip]
    LegacyLabStash = 'p_policejob_evidence_lab',

    ---@field LegacyLabTarget: string [evidence storage locker id that receives the v2 lab items]
    LegacyLabTarget = 'main',

    ---@field Types: table [evidence type definitions, keyed by type name]
    ---@field Types.analysis: string|nil [bench work in the crime lab before the result: 'ballistics' | 'dna' | 'prints' | 'chem'; nil = analysed straight away]
    ---@field Types.collect: string|nil ['pickup' (tweezers -> bag -> seal) | 'swab' (rub -> tube) | 'dust' (powder -> tape -> bag) | 'cast' (frame -> plaster -> lift); nil = progress bar. collectProp = the prop_pj_ev_* model picked up]
    ---@field Types.entry: table [{ label: string, item: string, prop: string|nil, offset: vector3, rotation: vector3, scale: number, color: { r,g,b }, expire: number(seconds), requiredItems: { police: {item=count}, civilian: {item=count} } }]
    Types = {
        ['blood'] = {
            label  = locale('evidence_type_blood'),
            item   = 'evidence_blood',
            collect = 'swab',
            analysis = 'dna',
            prop   = 'e_ch_b',
            offset = vector3(0.0, 0.0, -0.95),
            rotation = vector3(0.0, 0.0, 0.0),
            scale  = 1.0,
            color  = { r = 180, g = 30, b = 30 },
            expire = 60 * 60,
            requiredItems = {
                police   = { ['evidence_kit'] = 1, ['swab_kit'] = 1 },
                civilian = { ['cleaning_kit'] = 1 },
            },
        },
        ['bullet_casing'] = {
            label  = locale('evidence_type_bullet_casing'),
            item   = 'evidence_casing',
            collect = 'pickup',
            collectProp = 'ev_casing_pistol',
            analysis = 'ballistics',
            prop   = 'e_ch_a',
            offset = vector3(0.0, 0.0, -0.97),
            rotation = vector3(0.0, 0.0, 0.0),
            scale  = 1.0,
            color  = { r = 220, g = 170, b = 60 },
            expire = 45 * 60,
            requiredItems = {
                police   = { ['evidence_kit'] = 1 },
                civilian = { ['broom'] = 1 },
            },
        },
        ['fingerprint'] = {
            label  = locale('evidence_type_fingerprint'),
            item   = 'evidence_fingerprint',
            collect = 'dust',
            analysis = 'prints',
            prop   = nil,
            offset = vector3(0.0, 0.0, -0.95),
            rotation = vector3(0.0, 0.0, 0.0),
            scale  = 1.0,
            color  = { r = 80, g = 200, b = 230 },
            expire = 90 * 60,
            requiredItems = {
                police   = { ['evidence_kit'] = 1, ['fingerprint_kit'] = 1 },
                civilian = { ['cleaning_kit'] = 1 },
            },
        },
        ['drug_residue'] = {
            label  = locale('evidence_type_drug_residue'),
            item   = 'evidence_drug_residue',
            collect = 'swab',
            analysis = 'chem',
            prop   = 'sf_prop_sf_bag_weed_open_01c',
            offset = vector3(0.0, 0.0, -0.95),
            rotation = vector3(0.0, 0.0, 0.0),
            scale  = 0.6,
            color  = { r = 180, g = 110, b = 220 },
            expire = 50 * 60,
            requiredItems = {
                police   = { ['evidence_kit'] = 1, ['swab_kit'] = 1 },
                civilian = { ['cleaning_kit'] = 1 },
            },
        },
        ['weapon_fragment'] = {
            label  = locale('evidence_type_weapon_fragment'),
            item   = 'evidence_fragment',
            collect = 'pickup',
            collectProp = 'ev_bullet',
            analysis = 'ballistics',
            prop   = 'e_ch_b',
            offset = vector3(0.0, 0.0, -0.95),
            rotation = vector3(0.0, 0.0, 0.0),
            scale  = 1.0,
            color  = { r = 230, g = 220, b = 100 },
            expire = 75 * 60,
            requiredItems = {
                police   = { ['evidence_kit'] = 1 },
                civilian = { ['cleaning_kit'] = 1 },
            },
        },
        -- v4 types: they all go into the shared evidence_sample bag (the type is in its metadata)
        ['projectile'] = {
            label  = locale('evidence_type_projectile'),
            item   = 'evidence_sample',
            collect = 'pickup',
            collectProp = 'ev_bullet',
            analysis = 'ballistics',
            prop   = 'e_ch_a',
            offset = vector3(0.0, 0.0, -0.97),
            rotation = vector3(0.0, 0.0, 0.0),
            scale  = 1.0,
            color  = { r = 200, g = 200, b = 210 },
            expire = 90 * 60,
            requiredItems = {
                police   = { ['evidence_kit'] = 1 },
                civilian = { ['cleaning_kit'] = 1 },
            },
        },
        ['shoeprint'] = {
            label  = locale('evidence_type_shoeprint'),
            item   = 'evidence_sample',
            collect = 'cast',
            prop   = 'e_ch_a',
            offset = vector3(0.0, 0.0, -0.97),
            rotation = vector3(0.0, 0.0, 0.0),
            scale  = 1.0,
            color  = { r = 150, g = 120, b = 90 },
            expire = 40 * 60,
            requiredItems = {
                police   = { ['evidence_kit'] = 1 },
                civilian = { ['cleaning_kit'] = 1 },
            },
        },
        ['tiretrack'] = {
            label  = locale('evidence_type_tiretrack'),
            item   = 'evidence_sample',
            collect = 'cast',
            prop   = 'e_ch_a',
            offset = vector3(0.0, 0.0, -0.97),
            rotation = vector3(0.0, 0.0, 0.0),
            scale  = 1.0,
            color  = { r = 90, g = 90, b = 95 },
            expire = 40 * 60,
            requiredItems = {
                police   = { ['evidence_kit'] = 1 },
                civilian = { ['cleaning_kit'] = 1 },
            },
        },
        ['dna_trace'] = {
            label  = locale('evidence_type_dna_trace'),
            item   = 'evidence_sample',
            collect = 'pickup',
            collectProp = 'ev_cig_butt',
            analysis = 'dna',
            prop   = 'e_ch_a',
            offset = vector3(0.0, 0.0, -0.97),
            rotation = vector3(0.0, 0.0, 0.0),
            scale  = 1.0,
            color  = { r = 120, g = 200, b = 140 },
            expire = 120 * 60,
            requiredItems = {
                police   = { ['evidence_kit'] = 1, ['swab_kit'] = 1 },
                civilian = { ['cleaning_kit'] = 1 },
            },
        },
        ['glass'] = {
            label  = locale('evidence_type_glass'),
            item   = 'evidence_sample',
            collect = 'pickup',
            collectProp = 'ev_glass_shards',
            prop   = 'e_ch_a',
            offset = vector3(0.0, 0.0, -0.97),
            rotation = vector3(0.0, 0.0, 0.0),
            scale  = 1.0,
            color  = { r = 140, g = 210, b = 230 },
            expire = 120 * 60,
            requiredItems = {
                police   = { ['evidence_kit'] = 1 },
                civilian = { ['cleaning_kit'] = 1 },
            },
        },
        ['fiber'] = {
            label  = locale('evidence_type_fiber'),
            item   = 'evidence_sample',
            collect = 'pickup',
            collectProp = 'ev_fiber',
            prop   = 'e_ch_a',
            offset = vector3(0.0, 0.0, -0.97),
            rotation = vector3(0.0, 0.0, 0.0),
            scale  = 1.0,
            color  = { r = 230, g = 150, b = 90 },
            expire = 120 * 60,
            requiredItems = {
                police   = { ['evidence_kit'] = 1 },
                civilian = { ['cleaning_kit'] = 1 },
            },
        },
    },

    ---@field AutoCreate: table [rules for automatically spawning evidence from world events]
    AutoCreate = {
        ---@field gunshot: table [on gunshot - { enabled: boolean, tracerLength: number(m), tracerDuration: number(ms), fingerprintChance: number(0-1) }]
        gunshot = {
            enabled = true,
            tracerLength = 4.0,
            tracerDuration = 3000,
            fingerprintChance = 0.10,
            ---@field projectile: boolean [leave the projectile where the shot hit (wall, ground, vehicle)]
            projectile = true,
            ---@field shoeprintChance: number [chance (0-1) that the shooter leaves a shoe print where they stood]
            shoeprintChance = 0.35,
        },
        ---@field tireTracks: table [a burnout leaves a tyre track tied to the vehicle - { enabled: boolean, cooldown: number(s) per player }]
        tireTracks = {
            enabled = true,
            cooldown = 30,
        },
        ---@field bloodOnDamage: table [on significant ped damage spawn blood - { enabled: boolean, minDamage: number, cooldown: number(ms) }]
        bloodOnDamage = {
            enabled = true,
            minDamage = 15.0,
            -- Minimum time (ms) between blood drops so bursts don't stack records
            cooldown = 2500,
        },
        ---@field drugResidue: table [on drug use/drop spawn residue - { enabled: boolean }]
        drugResidue = {
            enabled = true,
        },
    },

    ---@field WeaponCalibers: table [caliber label per weapon hash, keyed by weapon hash = string]
    WeaponCalibers = {
        [`WEAPON_PISTOL`]        = '9mm',
        [`WEAPON_PISTOL_MK2`]    = '9mm',
        [`WEAPON_COMBATPISTOL`]  = '9mm',
        [`WEAPON_APPISTOL`]      = '.45 ACP',
        [`WEAPON_PISTOL50`]      = '.50 AE',
        [`WEAPON_SNSPISTOL`]     = '.380',
        [`WEAPON_HEAVYPISTOL`]   = '.45 ACP',
        [`WEAPON_VINTAGEPISTOL`] = '.45 ACP',
        [`WEAPON_MICROSMG`]      = '9mm',
        [`WEAPON_SMG`]           = '9mm',
        [`WEAPON_ASSAULTSMG`]    = '5.56',
        [`WEAPON_MINISMG`]       = '9mm',
        [`WEAPON_PUMPSHOTGUN`]   = '12 GA',
        [`WEAPON_SAWNOFFSHOTGUN`]= '12 GA',
        [`WEAPON_ASSAULTSHOTGUN`]= '12 GA',
        [`WEAPON_BULLPUPSHOTGUN`]= '12 GA',
        [`WEAPON_ASSAULTRIFLE`]  = '7.62x39',
        [`WEAPON_CARBINERIFLE`]  = '5.56',
        [`WEAPON_ADVANCEDRIFLE`] = '5.56',
        [`WEAPON_SPECIALCARBINE`]= '5.56',
        [`WEAPON_BULLPUPRIFLE`]  = '5.56',
        [`WEAPON_MG`]            = '7.62x51',
        [`WEAPON_COMBATMG`]      = '7.62x51',
        [`WEAPON_SNIPERRIFLE`]   = '.338',
        [`WEAPON_HEAVYSNIPER`]   = '.50 BMG',
        [`WEAPON_MARKSMANRIFLE`] = '7.62x51',
    },

    ---@field SearchCitizens: function|nil [optional: your own lookup for adding people to a case - function(query: string, exact: boolean) returning { { id = identifier, name = string, tag = string|nil } }; exact = the query is one identifier. nil = built-in search of ESX users / QB players by name, SSN or identifier]
    SearchCitizens = nil,

    ---@field Counterplay: table [what criminals can do against the evidence system - { enabled: boolean }]
    Counterplay = {
        enabled = true,
        ---@field gloves: table|false [shooting in gloves (see NoGloves) leaves no fingerprint, but may leave a glove fibre - { fiberChance: number(0-1) }; false = gloves change nothing]
        gloves = { fiberChance = 0.25 },
        ---@field handPickup: table|false [non-police pick these types up by hand, without an item; with bare hands their fingerprint stays on the spot - { types: { [type]=true }, fingerprintChance: number(0-1) }]
        handPickup = {
            types = { ['bullet_casing'] = true, ['projectile'] = true, ['weapon_fragment'] = true },
            fingerprintChance = 1.0,
        },
        ---@field latentBlood: table|false [the first clean of a blood stain leaves a faint latent trace police can still swab at capped quality; cleaning again removes it - { quality: number(0-100) }]
        latentBlood = { quality = 50 },
        ---@field shoes: boolean [a shoe print is tied to the pair of shoes worn: changing shoes breaks the match with a suspect in a case]
        shoes = true,
        -- Bleach item: wipes the area around the player. Blood and fibres in `radius` are gone for good,
        -- every other trace there is spoiled (its sample quality is capped at `quality`). false = off
        bleach = { item = 'bleach', radius = 4.0, seconds = 8, remove = { blood = true, fiber = true }, quality = 35 },
        -- Shell catcher item: while it is in the inventory most casings land in it instead of on the ground.
        shellCatcher = { item = 'shell_catcher', chance = 0.85 },
        -- Latex gloves item: counts as wearing gloves (no fingerprints) while it is in the inventory.
        gloveItem = 'latex_gloves',
    },

    ---@field BloodTypes: table [cosmetic blood type labels assigned per suspect - list of strings]
    BloodTypes = { 'O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-' },

    ---@field NoGloves: table [freemode glove (arms, component 3) drawable ids that count as BARE hands - a player wearing any other drawable leaves no fingerprints. Add your server's custom bare-arm drawables here. Non-freemode peds always count as bare-handed]
    NoGloves = {
        -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10,
        11, 12, 13, 14, 15, 16,
        113, 114, 115, 199,
    },

    ---@field Vehicle: table [vehicle-linked evidence - fingerprints left on entry, plus blood/casings created while inside a vehicle; surfaced through the "Analyze vehicle" interaction and collected into the same evidence bags the lab analyses]
    Vehicle = {
        ---@field enabled: boolean [master toggle for vehicle-linked evidence + the analyze-vehicle interaction]
        enabled = true,

        ---@field fingerprintOnEnter: boolean [leave a fingerprint on a vehicle when a bare-handed player enters it]
        fingerprintOnEnter = true,

        ---@field fingerprintChance: number [percent chance (1-100) to leave a fingerprint on entry]
        fingerprintChance = 100,

        ---@field bloodInVehicle: boolean [link blood to the vehicle (instead of the ground) when the occupant is hurt while inside it]
        bloodInVehicle = true,

        ---@field casingInVehicle: boolean [link a bullet casing to the vehicle (instead of the ground) when a weapon is fired from inside it]
        casingInVehicle = true,

        ---@field checkGloves: boolean [if true, wearing gloves stops a player leaving fingerprints on entry (freemode peds only)]
        checkGloves = true,

        ---@field expire: number [seconds a vehicle evidence entry is kept before it is pruned]
        expire = 60 * 60,

        ---@field maxPerVehicle: number [max evidence entries kept per vehicle (oldest removed first)]
        maxPerVehicle = 20,
    },

    ---@field CaseBoard: string ['auto' | 'job' | 'mdt' - where the case board lives. 'job' = the job's own tablet panel (/cases), 'mdt' = a "Case board" page inside p_mdt (registered as a p_mdt custom page; /cases opens the MDT on it), 'auto' = 'mdt' while p_mdt is started, otherwise 'job']
    CaseBoard = 'auto',

    ---@field Investigation: table [the lab gives partial data and the investigation does the rest: owners are found by test-firing seized weapons, the weapon registry and the forensic records (print/DNA database)]
    Investigation = {
        ---@field InstantResults: boolean [true = the old lab: every analysis shows the weapon serial / print / DNA id straight away, nothing is queued and Ballistics/Prints/DNA/Degradation below are ignored (Custody and Warrants still apply)]
        InstantResults = false,

        ---@field Ballistics: table [casings and projectiles give caliber, weapon class, rifling and a ballistic ID - never the serial or owner]
        Ballistics = {
            ---@field readable: number [min sample quality (0-100) for the ballistic ID; below it the ID is "inconclusive"]
            readable = 45,
            ---@field rifling: number [min sample quality for the rifling signature; below it only the caliber is read]
            rifling = 25,
            ---@field stampWeapons: boolean [ox_inventory only: the first shot of a weapon writes a hidden `ballistic` key into its metadata, so the gun keeps its marks when the serial is filed off and the server reads the weapon itself instead of trusting the shooter's client]
            stampWeapons = true,
            ---@field testFireTime: number [ms the test-fire into the water tank takes]
            testFireTime = 6000,
            ---@field classes: table [weapon class shown for a caliber, keyed by the caliber labels of WeaponCalibers]
            classes = {
                ['9mm'] = 'Pistol / SMG', ['.45 ACP'] = 'Pistol / SMG', ['.50 AE'] = 'Pistol', ['.380'] = 'Pistol',
                ['12 GA'] = 'Shotgun', ['5.56'] = 'Rifle', ['7.62x39'] = 'Rifle', ['7.62x51'] = 'Rifle / MG',
                ['.338'] = 'Sniper rifle', ['.50 BMG'] = 'Sniper rifle',
            },
        },

        ---@field Prints: table [a fingerprint gives a print ID; it names somebody only when their prints are in the forensic records. Quality thresholds 0-100]
        Prints = {
            ---@field exact: number [min quality for a full print: one record (or "no record on file")]
            exact = 70,
            ---@field partial: number [min quality for a partial print: `partialCandidates` possible records]
            partial = 45,
            ---@field minimum: number [min quality for a smudged print: `poorCandidates` possible records; below it the print is inconclusive]
            minimum = 25,
            ---@field partialCandidates: number [records listed for a partial print]
            partialCandidates = 2,
            ---@field poorCandidates: number [records listed for a smudged print]
            poorCandidates = 3,
        },

        ---@field DNA: table [blood / DNA samples are queued in the lab and the result comes later (notification + case board / MDT). Quality thresholds 0-100]
        DNA = {
            ---@field minMinutes: number [shortest processing time (real minutes)]
            minMinutes = 10,
            ---@field maxMinutes: number [longest processing time (real minutes)]
            maxMinutes = 20,
            ---@field exact: number [min quality for a full profile]
            exact = 60,
            ---@field partial: number [min quality for a partial profile (`candidates` possible records); below it the result is inconclusive]
            partial = 35,
            ---@field candidates: number [records listed for a partial profile]
            candidates = 3,
        },

        ---@field Records: table [what puts a person into the forensic records (prints / DNA on file) - { scanner: fingerprint scanner scans (modules/scanner), booking: mugshot taken (modules/mugshot), bookingDna: booking also files their DNA, samples: a fingerprint / blood sample taken from a player }]
        Records = { scanner = true, booking = true, bookingDna = true, samples = true },

        ---@field Registry: table [weapon registry: a recovered weapon's serial names its registered owner. Fed by ox_inventory `registered` metadata the server sees, the export RegisterWeapon(serial, ownerIdentifier, weaponLabel, ownerName) and `lookup`]
        Registry = {
            ---@field lookup: function|nil [optional: your own registry - function(serial) returning { owner = identifier|nil, name = string|nil, weapon = string|nil } or nil when unregistered]
            lookup = nil,
            ---@field filedSerials: table [serial values that mean the serial was filed off (compared upper-case); a weapon with no serial at all counts as filed too]
            filedSerials = { '', 'SCRATCHED', 'FILED', 'REMOVED', 'NONE', 'UNKNOWN' },
            ---@field originalKeys: table [metadata keys other scripts may use to keep the original serial of a filed weapon]
            originalKeys = { 'originalSerial', 'ogSerial', 'scratchedSerial' },
            ---@field restoreChance: number [percent chance the acid restoration brings a filed serial back]
            restoreChance = 70,
            ---@field restorePenalty: number [percent lost per mistake at the restoration bench]
            restorePenalty = 20,
            ---@field restoreAttempts: number [attempts per weapon; after that the serial is unrecoverable]
            restoreAttempts = 2,
        },

        ---@field Degradation: table [evidence left lying around or rained on gives worse results (more candidates / inconclusive)]
        Degradation = {
            ---@field bagWithin: number [minutes a trace can lie before it starts degrading]
            bagWithin = 10,
            ---@field lateLoss: number [quality lost per minute after bagWithin]
            lateLoss = 2,
            ---@field lateMax: number [most quality lost to lying around]
            lateMax = 30,
            ---@field rainLoss: number [quality lost per minute outdoors in the rain]
            rainLoss = 3,
            ---@field rainMax: number [most quality lost to rain]
            rainMax = 45,
            ---@field rainTypes: table [evidence types the rain spoils]
            rainTypes = { blood = true, fingerprint = true, dna_trace = true, drug_residue = true, fiber = true, shoeprint = true, tiretrack = true },
            ---@field isRaining: function|nil [optional: function() returning true while it rains (your weather script). nil = read GlobalState (weather/currentWeather) and otherwise ask one player's game]
            isRaining = nil,
        },
    },

    ---@field Custody: table [chain of custody written on every evidence item: collected, handed over (player to player, into a locker), analysed, filed, linked - { enabled: boolean, max: number entries kept per item }]
    Custody = { enabled = true, max = 60 },

    -- "Print report" on the case board copies the whole case (people, evidence, results, custody, log) to the
    -- clipboard and gives this paper item with the report on it (nil = clipboard only).
    ReportItem = 'case_report',

    -- Evidence locker audit for bosses (/evidenceaudit or the boss menu): bags that are out of the evidence
    -- storage longer than outHours, and bags not seen (no custody line) for missingDays.
    Audit = { enabled = true, command = 'evidenceaudit', outHours = 24, missingDays = 3, lookbackDays = 30 },

    ---@field Warrants: table [a warrant from the case board needs `requiredLinks` analysed pieces of evidence linked to the suspect, or a boss's approval - { enabled, requiredLinks, approveGrade: number|{ [job]=grade } (grade that approves), mdt: also file it in p_mdt's warrants when p_mdt is started, type: p_mdt warrant type }]
    Warrants = { enabled = true, requiredLinks = 3, approveGrade = 3, mdt = true, type = 'arrest' },
}
