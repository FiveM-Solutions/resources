while not Config do Citizen.Wait(1) end

Config.Tickets = {
    enabled = true,

    ---@field command: string [chat command used to open the traffic tickets menu]
    command = 'issueTicket',

    ---@field maxDistance: number [max distance (metres) between officer and target for the send-for-signing action]
    maxDistance = 5.0,

    ---@field nearbyDistance: number [radius (metres) for the nearby players list in the ticket menu]
    nearbyDistance = 15.0,

    ---@field maxFine: number [max fine which officer can issue]
    maxFine = 50000,

    ---@field signTimeout: number [seconds shown to the citizen as the signing window (informational; the sign request stays valid until the citizen accepts/refuses or disconnects)]
    signTimeout = 30,

    ---@field points: table [license penalty point system - points are added to the citizen once a ticket is signed or marked as paid]
    points = {
        enabled = true,

        ---@field suspendThreshold: number [citizen's driver license gets suspended when reaching this many points]
        suspendThreshold = 12,

        ---@field resetOnSuspension: boolean [reset the citizen's points back to 0 after the license is suspended]
        resetOnSuspension = true,
    },

    -- Unpaid tickets (pending or contested): reminder when the citizen joins, and after
    -- `escalateAfterDays` a BOLO (needs the bolo module) and/or a late fee.
    unpaid = {
        remindOnJoin = true,
        escalateAfterDays = 7,     -- 0 = never
        bolo = true,               -- post a person BOLO "unpaid fines"
        lateFeePercent = 25,       -- added once to the fine when it escalates (0 = none)
    },

    -- Citizens can pay their own tickets at the front desk (Pay fines option) or through
    -- exports.p_policejob:payTicket(source, ticketId) from a phone app. Account the money comes from:
    selfPay = {
        enabled = true,
        account = 'bank',
    },

    ---@field violations: table [list of violations with fine and points]
    violations = {
        { id = 'speeding_minor',   name = 'Speeding (1-15 over)',       fine = 150,  points = 1, category = 'speeding' },
        { id = 'speeding_moderate', name = 'Speeding (16-30 over)',     fine = 350,  points = 2, category = 'speeding' },
        { id = 'speeding_major',   name = 'Speeding (31+ over)',        fine = 750,  points = 4, category = 'speeding' },
        { id = 'red_light',        name = 'Running Red Light',          fine = 500,  points = 3, category = 'traffic' },
        { id = 'stop_sign',        name = 'Failure to Stop',            fine = 250,  points = 2, category = 'traffic' },
        { id = 'illegal_turn',     name = 'Illegal Turn',               fine = 200,  points = 1, category = 'traffic' },
        { id = 'reckless',         name = 'Reckless Driving',           fine = 1000, points = 5, category = 'dangerous' },
        { id = 'wrong_way',        name = 'Wrong Way Driving',          fine = 600,  points = 3, category = 'dangerous' },
        { id = 'no_license',       name = 'Driving Without License',    fine = 500,  points = 0, category = 'documents' },
        { id = 'no_insurance',     name = 'No Insurance',               fine = 750,  points = 0, category = 'documents' },
        { id = 'expired_reg',      name = 'Expired Registration',       fine = 200,  points = 0, category = 'documents' },
        { id = 'illegal_parking',  name = 'Illegal Parking',            fine = 100,  points = 0, category = 'parking' },
        { id = 'tinted_windows',   name = 'Illegal Window Tint',        fine = 300,  points = 0, category = 'vehicle' },
        { id = 'no_seatbelt',      name = 'No Seatbelt',                fine = 150,  points = 1, category = 'safety' },
        { id = 'phone_driving',    name = 'Using Phone While Driving',  fine = 400,  points = 2, category = 'safety' },
    },

    ---@field categories: table [violation categories for filtering]
    categories = {
        { value = 'all',       label = 'All Violations' },
        { value = 'speeding',  label = 'Speeding' },
        { value = 'traffic',   label = 'Traffic' },
        { value = 'dangerous', label = 'Dangerous Driving' },
        { value = 'documents', label = 'Documents' },
        { value = 'parking',   label = 'Parking' },
        { value = 'vehicle',   label = 'Vehicle' },
        { value = 'safety',    label = 'Safety' },
    },

    ---@field OnPlayerFined: function [called when a player is fined - customize payment logic here]
    ---@param officerId number [the server ID of the officer who issued the ticket]
    ---@param targetId number [the server ID of the player who received the ticket]
    ---@param fineAmount number [the amount of the fine]
    OnPlayerFined = function(officerId, targetId, fineAmount)
        Bridge.Framework.removeMoney(targetId, 'bank', fineAmount)

        -- The fine goes to the issuing officer's job society account. Falls
        -- back to 'police' when the officer is offline by the time it's paid.
        if Bridge.Society and Bridge.Society.addMoney then
            local officerJob = officerId and Bridge.Framework.getPlayerJob(officerId)
            local jobName = (officerJob and Config.Jobs[officerJob.name] ~= nil and officerJob.name) or 'police'
            Bridge.Society.addMoney(officerId, jobName, fineAmount)
        end
    end,

    ---@field OnTicketStatusChanged: function [SERVER - authoritative ticket lifecycle hook for external integrations (MDT/analytics/economy). Called only AFTER the state change is committed to the database; the same payload is also broadcast as the 'p_policejob:ticketStatusChanged' server event, so third-party resources can AddEventHandler it without editing this file. Deduplicate across restarts/reconnects via payload.ticketId (the stable DB id).]
    ---@param data table {
    ---  ticketId: string          [stable DB id - survives restarts],
    ---  ticketNumber: string      [display number, e.g. 'TK-2026-0001'],
    ---  status: string            ['issued'|'signed'|'paid'|'contested'|'dismissed'|'cancelled'],
    ---  previousStatus: string|nil [status before this change ('signed' and 'paid' fire back-to-back on citizen signing); nil for 'issued'],
    ---  officerSource: number|nil [issuing officer's server id, nil when offline],
    ---  officerCitizenId: string  [always set; 'system' for programmatic tickets],
    ---  officerName: string,
    ---  issuedJob: string         [issuing officer's job at creation, '' for programmatic/legacy tickets],
    ---  targetSource: number|nil  [cited citizen's server id, nil when offline],
    ---  targetCitizenId: string, targetName: string,
    ---  totalFine: number, totalPoints: number,
    ---  violations: table         [{ id, name, fine, points, category }, ...],
    ---  violationIds: table       [just the ids],
    ---  signed: boolean,
    ---  createdAt: string, updatedAt: string, paidAt: string|nil [epoch ms for tickets created at runtime; DB timestamp string for rows restored from before a restart]
    ---}
    OnTicketStatusChanged = function(data) end,

    ---@field OnLicenseSuspended: function [called when a citizen reaches the points threshold - customize license removal logic here]
    ---@param targetId number|nil [the server ID of the citizen, nil if they are offline]
    ---@param citizenId string [the unique/citizen ID of the citizen]
    ---@param totalPoints number [the total points the citizen reached]
    OnLicenseSuspended = function(targetId, citizenId, totalPoints)
        local player = Bridge.Framework.getOfflinePlayerByCitizenId(citizenId)
        if not player or not player.identifier then return end

        MySQL.query('DELETE FROM user_licenses WHERE owner = ? AND type IN (?, ?)', { player.identifier, 'drive', 'driver' })
    end,
}
