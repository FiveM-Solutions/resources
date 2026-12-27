local QBCore = exports['qb-core']:GetCoreObject()

-- ============================================================
--  PERMISSION
--  Admin/god ACE, OR a job in Config.ManagementJobs. This is
--  the single source of truth for the app: sd-phone's `requires
--  check` gate calls the export below to decide whether the icon
--  is even drawn, and every callback further down re-checks the
--  same thing before touching anything - a modified client that
--  fires the callbacks directly still gets nothing.
-- ============================================================

local function isAdmin(src)
    return QBCore.Functions.HasPermission(src, 'admin') or QBCore.Functions.HasPermission(src, 'god')
end

local function hasManagementPermission(src)
    if isAdmin(src) then return true end
    local xPlayer = QBCore.Functions.GetPlayer(src)
    if not xPlayer or not xPlayer.PlayerData.job then return false end
    return Config.ManagementJobs[xPlayer.PlayerData.job.name] == true
end

-- Called by sd-phone itself (server/gates.lua) for the `requires = { check = ... }` on this app's
-- registration - see client.lua. Must be an export named exactly `resource.fn` as registered there.
exports('CanManageLicenses', function(source, _appId)
    return hasManagementPermission(source)
end)

-- ============================================================
--  METADATA HELPERS
--  Licenses live in QBCore character metadata under the key
--  `licences` (metadata.licences.driver = true, etc.) - the same
--  place sd-phone's own ID app (configs/id.lua) reads them from,
--  so a license granted here shows up as a card immediately.
-- ============================================================

-- Live licences table for an ONLINE player, straight off PlayerData (always current, even if the
-- player hasn't been saved to the DB yet this session).
local function onlineLicences(xPlayer)
    return (xPlayer.PlayerData.metadata and xPlayer.PlayerData.metadata.licences) or {}
end

-- Licences table for an OFFLINE citizen, read straight off their DB row's metadata JSON column.
local function offlineLicences(citizenid)
    local row = MySQL.single.await('SELECT metadata FROM players WHERE citizenid = ?', { citizenid })
    if not row then return nil end
    local ok, metadata = pcall(json.decode, row.metadata or '{}')
    if not ok or type(metadata) ~= 'table' then metadata = {} end
    return metadata.licences or {}
end

-- Writes an updated licences table back for a citizen, online or offline.
local function saveLicences(citizenid, licences)
    local xPlayer = QBCore.Functions.GetPlayerByCitizenId(citizenid)
    if xPlayer then
        xPlayer.Functions.SetMetaData('licences', licences)
        return true
    end

    local row = MySQL.single.await('SELECT metadata FROM players WHERE citizenid = ?', { citizenid })
    if not row then return false end

    local ok, metadata = pcall(json.decode, row.metadata or '{}')
    if not ok or type(metadata) ~= 'table' then metadata = {} end
    metadata.licences = licences

    MySQL.update('UPDATE players SET metadata = ? WHERE citizenid = ?', { json.encode(metadata), citizenid })
    return true
end

-- Best-effort audit trail. Table is created lazily on first write so this app still works
-- even if you haven't run install.sql yet (you just won't get history until you do).
local auditTableReady = false
local function ensureAuditTable()
    if auditTableReady then return end
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `sd_license_manager_logs` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `citizenid` VARCHAR(50) NOT NULL,
            `type` VARCHAR(30) NOT NULL,
            `action` VARCHAR(10) NOT NULL,
            `actor` VARCHAR(100) NOT NULL,
            `created_at` BIGINT NOT NULL,
            PRIMARY KEY (`id`),
            KEY `citizenid` (`citizenid`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
    auditTableReady = true
end

local function logAction(citizenid, licenseType, action, actor)
    ensureAuditTable()
    MySQL.insert('INSERT INTO sd_license_manager_logs (citizenid, type, action, actor, created_at) VALUES (?, ?, ?, ?, ?)',
        { citizenid, licenseType, action, actor or 'System', os.time() })
end

-- ============================================================
--  CORE GIVE / REVOKE
--  Shared by the app's own callback below AND the two exports
--  further down, so another resource (a DMV script, an admin
--  panel, a console command you write yourself) can grant or
--  revoke a license without going through the phone UI at all.
--  No permission check here - the caller IS the trusted party;
--  the callback below is what checks the requesting PLAYER.
-- ============================================================

local function grantLicense(citizenid, licenseType, actor)
    local cfg = Config.Licenses[licenseType]
    if not cfg then return false, 'Unknown license type.' end

    local xPlayer = QBCore.Functions.GetPlayerByCitizenId(citizenid)
    local licences = xPlayer and onlineLicences(xPlayer) or offlineLicences(citizenid)
    if licences == nil then return false, 'Citizen not found.' end

    local updated = {}
    for k, v in pairs(licences) do updated[k] = v end
    updated[licenseType] = true
    saveLicences(citizenid, updated)
    logAction(citizenid, licenseType, 'give', actor)

    if xPlayer then
        TriggerClientEvent('QBCore:Notify', xPlayer.PlayerData.source,
            ('You were issued a %s.'):format(cfg.label), 'success')
    end
    return true
end

local function revokeLicense(citizenid, licenseType, actor)
    local cfg = Config.Licenses[licenseType]
    if not cfg then return false, 'Unknown license type.' end

    local xPlayer = QBCore.Functions.GetPlayerByCitizenId(citizenid)
    local licences = xPlayer and onlineLicences(xPlayer) or offlineLicences(citizenid)
    if licences == nil then return false, 'Citizen not found.' end

    local updated = {}
    for k, v in pairs(licences) do updated[k] = v end
    updated[licenseType] = nil
    saveLicences(citizenid, updated)
    logAction(citizenid, licenseType, 'remove', actor)

    if xPlayer then
        TriggerClientEvent('QBCore:Notify', xPlayer.PlayerData.source,
            ('Your %s was revoked.'):format(cfg.label), 'error')
    end
    return true
end

-- Callable from ANY other resource: exports['sd_license_manager']:GiveLicense(citizenid, 'driver')
-- citizenid works whether the player is online or offline. `actor` is just a label for the audit
-- log ("DMV School", "Console", etc) - defaults to 'System' if you don't pass one.
exports('GiveLicense', function(citizenid, licenseType, actor)
    return grantLicense(citizenid, licenseType, actor or 'System')
end)

-- exports['sd_license_manager']:RemoveLicense(citizenid, 'driver')
exports('RemoveLicense', function(citizenid, licenseType, actor)
    return revokeLicense(citizenid, licenseType, actor or 'System')
end)

-- Whether a citizen currently holds a given license - exports['sd_license_manager']:HasLicense(cid, 'driver')
exports('HasLicense', function(citizenid, licenseType)
    local xPlayer = QBCore.Functions.GetPlayerByCitizenId(citizenid)
    local licences = xPlayer and onlineLicences(xPlayer) or offlineLicences(citizenid)
    return licences ~= nil and licences[licenseType] == true
end)

-- ============================================================
--  CALLBACKS (client.lua relays fetchNui straight into these)
-- ============================================================

-- Citizens list: empty term = browse EVERYONE (paged, alphabetical by name). Any term filters by
-- citizenid or name instead. Either way each row says whether that citizen is online right now and
-- how many of the configured license types they currently hold, so the list is scannable at a glance.
local PAGE_SIZE = 25

lib.callback.register('sd_license_manager:searchCitizens', function(source, payload)
    if not hasManagementPermission(source) then return { results = {}, hasMore = false } end

    payload = type(payload) == 'table' and payload or {}
    local term = tostring(payload.term or '')
    local offset = math.max(0, math.floor(tonumber(payload.offset) or 0))

    local rows, where, args
    if #term == 0 then
        where, args = '', {}
    else
        local like = '%' .. term .. '%'
        where, args = 'WHERE citizenid LIKE ? OR charinfo LIKE ?', { like, like }
    end

    -- Ask for one extra row so we know whether a "Load more" is worth showing, without a second
    -- COUNT(*) query.
    local fetchArgs = {}
    for _, a in ipairs(args) do fetchArgs[#fetchArgs + 1] = a end
    fetchArgs[#fetchArgs + 1] = PAGE_SIZE + 1
    fetchArgs[#fetchArgs + 1] = offset

    rows = MySQL.query.await(
        ('SELECT citizenid, charinfo, metadata FROM players %s ORDER BY charinfo ASC LIMIT ? OFFSET ?'):format(where),
        fetchArgs) or {}

    local hasMore = #rows > PAGE_SIZE
    if hasMore then rows[#rows] = nil end -- drop the lookahead row

    local results = {}
    for _, row in ipairs(rows) do
        local ok1, charinfo = pcall(json.decode, row.charinfo or '{}')
        local name = (ok1 and charinfo and charinfo.firstname)
            and ('%s %s'):format(charinfo.firstname, charinfo.lastname)
            or row.citizenid

        local ok2, metadata = pcall(json.decode, row.metadata or '{}')
        local licences = (ok2 and type(metadata) == 'table' and metadata.licences) or {}
        local licenseCount = 0
        for key in pairs(Config.Licenses) do
            if licences[key] == true then licenseCount = licenseCount + 1 end
        end

        results[#results + 1] = {
            citizenid = row.citizenid,
            name = name,
            online = QBCore.Functions.GetPlayerByCitizenId(row.citizenid) ~= nil,
            licenseCount = licenseCount,
        }
    end

    return { results = results, hasMore = hasMore, offset = offset + #results }
end)

-- Every configured license type + whether this citizen currently holds it.
lib.callback.register('sd_license_manager:getCitizenLicenses', function(source, citizenid)
    if not hasManagementPermission(source) then return { ok = false, message = 'Not authorized.' } end
    if type(citizenid) ~= 'string' or citizenid == '' then
        return { ok = false, message = 'Missing citizen id.' }
    end

    local xPlayer = QBCore.Functions.GetPlayerByCitizenId(citizenid)
    local licences = xPlayer and onlineLicences(xPlayer) or offlineLicences(citizenid)
    if licences == nil then
        return { ok = false, message = 'Citizen not found.' }
    end

    local list = {}
    for key, def in pairs(Config.Licenses) do
        list[#list + 1] = { type = key, label = def.label, active = licences[key] == true }
    end
    table.sort(list, function(a, b) return a.label < b.label end)

    return { ok = true, licenses = list, online = xPlayer ~= nil }
end)

-- Give or revoke one license for a citizen. Bypasses no queue - this IS the direct staff action.
lib.callback.register('sd_license_manager:setLicense', function(source, payload)
    if not hasManagementPermission(source) then return { ok = false, message = 'Not authorized.' } end

    payload = type(payload) == 'table' and payload or {}
    local citizenid = payload.citizenid
    local licenseType = payload.type
    local action = payload.action

    if type(citizenid) ~= 'string' or citizenid == '' then
        return { ok = false, message = 'Missing citizen id.' }
    end
    local cfg = Config.Licenses[licenseType]
    if not cfg then
        return { ok = false, message = 'Unknown license type.' }
    end
    if action ~= 'give' and action ~= 'remove' then
        return { ok = false, message = 'Unknown action.' }
    end

    local adminPlayer = QBCore.Functions.GetPlayer(source)
    local actor = 'Unknown staff'
    if adminPlayer then
        local ci = adminPlayer.PlayerData.charinfo
        local jobLabel = adminPlayer.PlayerData.job and adminPlayer.PlayerData.job.label or 'Staff'
        actor = (ci and ('%s %s'):format(ci.firstname, ci.lastname) or ('ID ' .. source)) .. ' (' .. jobLabel .. ')'
    end

    local success, err = (action == 'give')
        and grantLicense(citizenid, licenseType, actor)
        or revokeLicense(citizenid, licenseType, actor)

    if not success then
        return { ok = false, message = err or 'That failed.' }
    end

    local verb = action == 'give' and 'Gave' or 'Removed'
    local prep = action == 'give' and 'to' or 'from'
    return { ok = true, message = ('%s %s %s %s.'):format(verb, cfg.label, prep, citizenid), active = action == 'give' }
end)

-- Recent give/revoke history for one citizen, most recent first.
lib.callback.register('sd_license_manager:getAuditLog', function(source, citizenid)
    if not hasManagementPermission(source) then return {} end
    if type(citizenid) ~= 'string' or citizenid == '' then return {} end

    ensureAuditTable()
    local rows = MySQL.query.await(
        'SELECT type, action, actor, created_at FROM sd_license_manager_logs WHERE citizenid = ? ORDER BY id DESC LIMIT 15',
        { citizenid }) or {}

    local out = {}
    for _, row in ipairs(rows) do
        local cfg = Config.Licenses[row.type]
        out[#out + 1] = {
            label = cfg and cfg.label or row.type,
            action = row.action,
            actor = row.actor,
            createdAt = row.created_at * 1000, -- ms, for JS Date()
        }
    end
    return out
end)
