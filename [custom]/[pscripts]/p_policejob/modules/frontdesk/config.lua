while not Config do Citizen.Wait(1) end

Config.FrontDesk = {
    ---@field Enabled: boolean [master toggle: a "Front desk" target for everybody at every `frontdesk` point of the department maps + a "Front desk queue" target for officers]
    Enabled = true,

    ---@field Label: string [department name at the top of the kiosk; a map point can override it with `label`]
    Label = 'Los Santos Police Department',

    ---@field Reports: table [citizens file reports that officers handle in the front desk queue]
    Reports = {
        ---@field Enabled: boolean [show the "File a report" tile]
        Enabled = true,
        ---@field Types: table [report categories - the label of each is the locale key `frontdesk_type_<name>`]
        Types = { 'theft', 'vehicle', 'lost', 'assault', 'noise', 'other' },
    },

    ---@field Licences: table [citizens apply (and pay) for a licence; an officer approves or denies it in the front desk queue and the licence is given through p_bridge (addPlayerLicense)]
    Licences = {
        ---@field Enabled: boolean [show the "Weapon licence" tile]
        Enabled = true,
        ---@field Types: table [licences that can be applied for - { name = licence name in your framework, label, price }]
        Types = {
            { name = 'weapon', label = 'Handgun', price = 2500 },
        },
        ---@field Account: string [account the fee is paid from: 'bank' or 'money' (cash)]
        Account = 'bank',
        ---@field RequireLicense: string|false [licence the applicant must already hold (checked when applying), e.g. 'drive' - false = no requirement]
        RequireLicense = false,
        ---@field NoWarrants: boolean [refuse applicants with an open warrant (p_mdt or the evidence case board)]
        NoWarrants = true,
        ---@field ReviewGrade: table [minimum grade per job that may approve / deny applications - { [job] = grade }; jobs not listed use Config.Jobs]
        ReviewGrade = { ['police'] = 2, ['sheriff'] = 2 },
    },

    ---@field Impound: boolean [show the "Impounded vehicle" tile (needs Config.Impound.Enabled and Config.Impound.Hold.FrontDesk)]
    Impound = true,

    ---@field Status: boolean [show the "Check status" tile (track a report or application by its reference number)]
    Status = true,

    -- Waiting numbers: a citizen takes a number at the desk, officers on duty are told, and "Call next number"
    -- at the desk calls the next one (the citizen gets a notification with their number).
    Queue = { enabled = true, prefix = 'A' },

    -- Receptionist mode: while fewer than `minReviewers` officers who may review licences are on duty, licence
    -- applications that pass every check are approved by the receptionist straight away.
    Receptionist = { enabled = true, minReviewers = 1 },
}
