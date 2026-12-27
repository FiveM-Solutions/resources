-- In-game restaurant creator (/restaurantcreator): makes and edits the map files in maps/. Every point is placed in
-- the world (aim, turn, confirm), the menu and the stations are filled in a form, and the finished file is saved
-- straight to maps/<id>.lua or copied to the clipboard. A new map still has to be listed in Config.Maps
-- (config/restaurants.lua), and the resource restarted, before it is live.
Config.Creator = {
    enabled = true,
    command = 'restaurantcreator',

    -- who may open it: framework groups (p_bridge's permission check) or this ace
    -- (add_ace group.admin p_restaurants.creator allow). A saved file changes a restaurant for everyone after a restart.
    groups = { admin = true, superadmin = true, owner = true, god = true },
    ace = 'p_restaurants.creator',

    -- false = the creator only shows the code to copy and never writes a file (hosts where the server may not write)
    save = true,

    -- what stands in for a point while it is placed, when the point has no prop of its own
    preview = {
        ped = 's_m_y_busboy_01',     -- the supply courier
        vehicle = 'asea',            -- a car on the drive-thru lane
    },
}
