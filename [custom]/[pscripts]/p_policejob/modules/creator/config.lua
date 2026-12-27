while not Config do Citizen.Wait(1) end

Config.Creator = {
    ---@field enabled: boolean [master toggle for the in-game creators (department + prison)]
    enabled = true,

    ---@field access: table [jobs allowed to open the creators - { jobName = minGrade }]
    access = {
        ['police']  = 4,
        ['sheriff'] = 4,
    },

    ---@field allowAdmins: boolean [allow server admins to open the creators regardless of job/grade]
    allowAdmins = true,

    ---@field adminPermission: string [ace permission checked server-side when allowAdmins is true]
    adminPermission = 'group.admin',

    ---@field storage: string ['sql': "Save to server" keeps the map in the database (p_policejob_maps) and its points show up at once for everyone, no restart and nothing to set in config/shared.lua. 'file': writes maps/<type>/<id>.lua as before; name it in config/shared.lua and restart]
    -- sql: a department map is used on top of Config.DepartmentMap (same ID = replaces that one), of the
    -- prison maps the one saved last replaces Config.PrisonMap. A job that no other map had yet gets the
    -- player interactions (third eye on players / vehicles) after a restart of the script
    storage = 'sql',

    ---@field commands: table [creator chat commands - { department: string, prison: string, remove: string }]
    commands = {
        department = 'departmentcreator',
        prison = 'prisoncreator',
        remove = 'creatorremove', -- /creatorremove [departments|prisons] [id]: takes a saved (sql) map out again
    },

    ---@field previewPed: string [ped model used as the preview in the placement overlay]
    previewPed = 's_m_y_cop_01',
}
