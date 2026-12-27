-- Kitchen sounds. No GTA audio banks: the files are web/public/sounds/*.ogg (synthesized by
-- web/scripts/sounds.py) and play in the overlay page, positioned by volume and stereo pan.
Config.Audio = {
    enabled = true,
    master = 0.6,           -- 0.0-1.0, for everyone
    -- every player sets their own volume (0-100, kept on their PC): /<command> 40. false = no command
    command = 'rsvolume',
    range = 14.0,           -- metres a sound carries
    full = 1.5,             -- closer than this it is at full volume
    interval = 250,         -- ms between two updates of the mix while a player is near a kitchen
    pan = 0.8,              -- how far a sound moves to one ear (0 = mono, 1 = all the way)
    -- behind a wall nothing is muffled (no occlusion): keep the range small for kitchens next to quiet rooms

    -- [name] = file in web/public/sounds (without .ogg), loop = plays as long as its cause lasts, volume = its own level
    sounds = {
        sizzle = { loop = true, volume = 0.8 },
        fryer = { loop = true, volume = 0.8 },
        soda_pour = { loop = true, volume = 0.7 },
        espresso = { loop = true, volume = 0.7 },
        oven_hum = { loop = true, volume = 0.6 },
        fire = { loop = true, volume = 1.0 },
        knife_chop = { volume = 0.9 },
        wok_toss = { volume = 0.9 },
        order_bell = { volume = 0.9 },
        level_up = { volume = 0.8 },
        register_beep = { volume = 0.7 },
        sponge_squish = { volume = 0.8 },   -- wiping a station (Config.Hygiene.wipe.sounds)
        sponge_scrub = { volume = 0.7 },
        ice_clatter = { volume = 0.8 },     -- ice cubes dropping into a cup (drinks, Config.Stations.drinks.ice)
        egg_crack = { volume = 0.9 },       -- an egg cracked onto the griddle
        squeeze = { volume = 0.8 },         -- a squeeze bottle drawing sauce on a hot dog
        blender = { loop = true, volume = 0.7 },  -- a blender running
        shaker = { volume = 0.7 },          -- one shake of sprinkles / a topping
        kebab_slice = { volume = 0.8 },     -- the long knife down a kebab cone
    },

    -- What a station type sounds like, from its synced state (so everyone nearby hears the same):
    --   cooking = loop while something lies on it      pouring = loop while a nozzle is open
    --   toss / cut = one-shot when it is tossed / cut  ice = one-shot when ice drops into a cup
    --   heated = true: the cooking loop only while something on it has its clock running (a press with its lid down)
    --   A type that is not listed is silent.
    stations = {
        grill = { cooking = 'sizzle' },
        fryer = { cooking = 'fryer' },
        wok = { cooking = 'sizzle', toss = 'wok_toss' },
        pizza_oven = { cooking = 'oven_hum' },
        drinks = { pouring = 'soda_pour', ice = 'ice_clatter' },
        shake = { pouring = 'soda_pour' },
        coffee = { pouring = 'espresso' },
        cutting = { cut = 'knife_chop' },
        griddle = { cooking = 'sizzle' },
        hotdog = { cooking = 'sizzle', heated = true },
        press = { cooking = 'sizzle', heated = true },
        taco = { cooking = 'sizzle', heated = true },
        kebab = { cooking = 'oven_hum', heated = true },
        donut = { cooking = 'fryer', heated = true },
        blender = { pouring = 'blender' },  -- only the motor (the jug); pouring the smoothie is quiet
    },
    fire = 'fire',              -- loop on a burning station (false = silent)
    -- one-shots of the restaurant (false = silent)
    events = {
        orderNew = 'register_beep',     -- a new order: at the kitchen screens
        orderReady = 'order_bell',      -- an order is ready: at the pass (else the pickup point)
        levelUp = 'level_up',           -- your own level-up (not positioned)
    },
}
