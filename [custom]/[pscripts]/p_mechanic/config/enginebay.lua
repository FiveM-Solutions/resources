-- Where the oil refill's filler neck and dipstick, the ECU (its bracket), the battery (its tray),
-- the fuse box and the electrical test box sit in each car's engine bay, and the nitrous kit (its
-- bracket) in its boot. GTA has no engine
-- shape the script could find them on, so a car that is not set up gets a guess (just under the
-- bonnet line) that can float over or sink into its engine.
--
-- Set a car up in game: stand next to it and run /mdev fill.place, drag each one into place with
-- the mouse (SHIFT + drag lifts it), turn and tip it with Q / E, R / F and Z / X (the panel on the
-- left lists every key; TAB goes to the next one) and press ENTER - it is saved to data/enginebay.json and used straight away by everyone. /mdev fill.reset forgets a car again. Or list it here by its spawn name, in
-- the car's own space (metres; x = right, y = forward, z = up from the car's centre): the
-- dipstick spot is the top of its tube, the ECU's 4th number is the heading (degrees) its plug
-- end faces, the battery's the heading its front (the label side, away from the posts) faces, the
-- nitrous kit's the heading its outlet side faces (towards the boot opening); the fuse box (`fuses`),
-- the test box (`diag`) and the coolant expansion tank (`coolant`, its MIN / MAX side) are turned like
-- the battery, their front towards the mechanic. Any
-- of the ones with a heading can also be tipped to sit on a sloping spot: give it as a list with
-- the pitch and the roll (degrees) after the heading, e.g. ecu = { 0.40, 1.58, 0.41, 90.0, 8.0, 0.0 }.
-- A spot placed in game wins over the one here.
Config.EngineBay = {
    -- The service insert (stream/prop_bay_*): a tidy engine top with shelves laid over the real
    -- engine for every job under the bonnet, stretched to each car's bay. While it is on, the jobs' parts
    -- stand on it and the spots below (and the ones placed with /mdev fill.place) are not used.
    insert = true,

    spots = {
        -- elegy = { neck = vec3(0.16, 1.397, 0.46), dipstick = vec3(-0.12, 1.477, 0.49), ecu = vec4(0.40, 1.58, 0.41, 90.0), battery = vec4(-0.45, 1.55, 0.30, 0.0), nitro = vec4(0.0, -1.70, 0.05, 270.0), fuses = vec4(0.36, 1.80, 0.40, 180.0), diag = vec4(0.0, 1.50, 0.45, 180.0) },
    },

    -- The oil the refill pours, by vehicle class; it comes in the bottle prop_oilbottle_<grade>
    -- (stream/). `models` gives a single car its own oil by its spawn name.
    oils = {
        default = '5w30',
        classes = {
            [0] = '0w20',   -- compacts: small modern engines, thin oil
            [1] = '5w30',   -- sedans
            [2] = '5w30',   -- SUVs
            [3] = '5w30',   -- coupes
            [4] = '10w40',  -- muscle
            [5] = '10w40',  -- sports classics
            [6] = '5w40',   -- sports
            [7] = '0w30',   -- super
            [8] = '10w40',  -- motorcycles
            [9] = '5w40',   -- off-road
            [10] = '15w40', -- industrial: heavy diesels
            [11] = '15w40', -- utility
            [12] = '5w40',  -- vans
            [17] = '15w40', -- service
            [18] = '5w30',  -- emergency
            [19] = '15w40', -- military
            [20] = '15w40', -- commercial
            [22] = '0w30'   -- open wheel
        },
        models = {
            -- elegy = '0w30',
        }
    }
}
