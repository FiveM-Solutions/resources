-- In-game workshop creator: builds a complete maps/<id>.lua file with point-and-click placement,
-- loads existing map files to edit them, copies the code or saves the file straight to maps/.
-- A saved map still has to be listed in Config.EnabledMaps (config/main.lua) and the resource
-- restarted before it is live.
Config.Creator = {
    enabled = true,
    command = 'mechaniccreator',

    -- who may open it: players in these framework groups (checked through p_bridge) and/or the
    -- boss grades of any mechanic job. Saved maps change workshops for everyone after a restart
    -- (any map, any business), so leave bosses off unless you trust every boss with that
    adminGroups = { admin = true, superadmin = true },
    allowBosses = false,

    -- preview models shown while placing points
    preview = {
        ped = 's_m_m_autoshop_01',
        vehicle = 'sultan',
        fleetVehicle = 'flatbed3'
    }
}
