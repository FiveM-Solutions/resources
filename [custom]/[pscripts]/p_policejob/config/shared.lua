lib.locale(Bridge?.Config?.Language or 'en')

Config = {}

-- You can add your map in maps/departments/ and maps/prison/ folders, then add the name of the map in the Config below. You can also add multiple maps by using a table instead of a string, for example: {'fm-mrpd', 'other-map'}
-- Maps saved in the in-game creators (/departmentcreator, /prisoncreator) are kept in the database and
-- used on top of these, live, without touching this file (Config.Creator.storage in modules/creator/config.lua)
---@field Config.DepartmentMap: string | table [name of map which you want to use]
Config.DepartmentMap = 'fm-mrpd'

---@field Config.PrisonMap: string | table [name of map which you want to use]
Config.PrisonMap = 'prompts-prison'

---@field Config.RequireDuty: boolean [when true, police features (job-gated target options, police menu, radial entry) require being ON DUTY. Duty state is read from the framework through p_bridge (CheckJobDuty)]
Config.RequireDuty = false

---@field Config.Blips: table [show map blips per group - set a group to false to hide all of its blips for everyone. Single blips are still configured in the map files]
Config.Blips = {
    departments = true,   -- department blips (maps/departments > blips)
    laboratories = true,  -- crime labs
    garages = true,       -- police garages
    vehicleShops = true,  -- police vehicle shops
    prison = true,        -- prison (maps/prisons > blips)
    speedcams = true,     -- speed cameras
}

Config.MDT = {
    ---@field enabled: boolean [show the MDT option in the police radial menu]
    enabled = true,

    ---@field system: string [which MDT to open from the radial menu]
    -- 'auto'        - picks the first started resource from the list in editable/client.lua (Editable.mdtSystems)
    -- 'p_mdt'       - https://pscripts-store.com
    -- 'lb-tablet'   - LB Tablet (opens the tablet)
    -- 'tk_mdt'      - TK Scripts MDT (opens the police UI)
    -- 'ps-mdt'      - Project Sloth MDT (runs the /mdt command)
    -- 'redutzu-mdt' - Redutzu MDT
    -- 'custom'      - always use customOpen below
    system = 'auto',

    ---@field customOpen: function [open logic used when system = 'custom' (or when 'auto' finds no known MDT). Put your own export/event/command here]
    customOpen = function()
        ExecuteCommand('mdt')
    end,
}

---@field Config.Jobs: table [jobs that can access police features - aggregated from the `jobs` field of every loaded department map]
-- Define the allowed jobs per map via the top-level `jobs = { [jobName] = minGrade }`
-- table inside each maps/departments/*.lua file. They are merged (keeping
-- the lowest required grade when a job appears in more than one map).
Config.Jobs = {}

-- do not touch it at all!
Config.DepartmentData = {
    extras = {},
    laboratories = {},
    vehicleShops = {},
    mugshots = {},
    garages = {},
    bodycams = {},
    bells = {},
    bossmenus = {},
}
-- filled from the maps in modules/utils/maps.lua
