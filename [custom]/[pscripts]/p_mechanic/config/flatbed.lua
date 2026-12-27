-- Company flatbeds: bought in the tablet's Fleet app, owned by the workshop job, taken out and
-- stored at the fleet garage NPC (maps/*.lua -> fleetGarage). Every flatbed carries a movable
-- bed worked with the remote item: slide it out and tilt it down, winch a car on, raise it.
Config.Flatbed = {
    enabled = true,

    -- what the Fleet app sells; `model` is the spawn name of the truck. `image` is shown in the
    -- Fleet app and the garage: a file under web/public (e.g. 'vehicles/flatbed3.webp') or a
    -- full https URL. Without one, FiveM's own vehicle picture for the model is used
    -- (https://docs.fivem.net/vehicles/<model>.webp - vanilla models only)
    catalog = {
        { model = 'flatbed3', label = 'MTL Rollback', price = 45000, image = 'vehicles/flatbed3.webp' }
    },
    platePrefix = 'TOW',     -- fleet plates: prefix + digits, 8 characters in total
    autosaveSeconds = 60,    -- the driver's game saves the truck's condition this often

    -- the remote: usable item in any inventory supported by p_bridge (see INSTALL/ITEMS)
    remoteItem = 'flatbed_remote',
    giveRemote = true,       -- taking a truck out hands the mechanic a remote if they carry none
    remoteRange = 12.0,      -- how close the flatbed has to be to work it

    -- The bed is a prop attached to the truck, moved like a real rollback: it first tilts up
    -- around the rear end of the chassis, then slides back down that incline until its rear
    -- edge rests on the ground. Poses are offsets and rotations relative to the truck's origin.
    -- Rotation x is the pitch: positive lifts the front of the bed and drops its rear end.
    -- Measured from the addon models: flatbed3's misc_a bone (0, -3.578, 0.343) is where
    -- inm_flatbed_base sits (its rear edge then lines up with the truck's rear, y -5.985),
    -- the frame ends at y -5.7, the tyres touch the ground at z -0.84 and the bed's deck is
    -- 0.12 above the prop's origin. Tilting 13 degrees about the frame end and sliding back
    -- until the rear edge reaches the ground gives the two poses below.
    bed = {
        model = 'inm_flatbed_base',
        deckHeight = 0.12,   -- deck surface above the prop's origin (the front wall is taller)
        stowed = { pos = vec3(0.0, -3.578, 0.343), rot = vec3(0.0, 0.0, 0.0) },
        -- tilted 13 degrees with its underside resting on the pivot below
        tilted = { pos = vec3(0.0, -3.6, 0.482), rot = vec3(13.0, 0.0, 0.0) },
        lowered = { pos = vec3(0.0, -8.479, -0.299), rot = vec3(13.0, 0.0, 0.0) },
        -- the rear end of the truck's real chassis rails (top at z 0.0 - the stowed bed sits
        -- 0.34 higher on its subframe), which a tilted bed rests on. When lowering, every truck
        -- measures the ground behind it and tilts the bed about this point until its rear edge
        -- touches down; `lowered` then only sets how far the bed slides out (false: use it as is)
        pivot = vec3(0.0, -5.6, 0.02),
        groundClearance = 0.02,
        collision = true,    -- solid bed: cars can be driven up it (false = winch only)
        tiltMs = 2500,
        slideMs = 4500,
        -- vehicle extras switched off on the truck: flatbed3 carries a fixed copy of the bed
        -- as extra 1, which would sit under the moving one
        hideExtras = { 1 }
    },

    -- "Winch a vehicle on": a car already standing on the lowered bed is just strapped down
    -- where it is; one behind the bed gets a rope from the winch and is reeled up onto it
    winch = {
        range = 7.0,         -- how far behind the lowered bed a car may stand to be winched on
        speed = 0.8,         -- how fast the winch winds the cable in (m/s)
        minLength = 1.0,     -- the cable stops winding at this length (car short of the winch)
        ms = 4500,           -- how long letting a car back down takes
        ropeType = 4         -- GTA rope style for the winch cable (1-6)
    },

    -- garage clerk at the fleet garage
    garagePed = 'cs_floyd',
    storeRange = 30.0,       -- a truck has to be this close to the garage to be stored
    -- a missing truck can be recovered this long after it was taken out at the earliest
    -- (seconds). Recovering removes any copy of it still in the world, so take / recover can
    -- never put more than one of a truck on the road
    recoverCooldown = 60
}
