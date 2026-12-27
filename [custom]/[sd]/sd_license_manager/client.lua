-- sd-phone custom app: Licenses (staff tool).
--
-- What it does:
--   1. Registers itself with sd-phone, hidden from anyone who doesn't pass
--      Config.ManagementJobs / admin (server.lua's hasManagementPermission,
--      exposed as the `CanManageLicenses` export the `requires.check` gate calls).
--   2. Answers the UI's fetchNui calls by relaying them to server.lua over
--      ox_lib callbacks: search citizens, read a citizen's licenses, give/revoke one.
--   3. Because this is registered as a normal sd-phone app (no `devices` restriction),
--      it renders on both the phone AND the tablet - sd-tablet just mirrors sd-phone's
--      screen, custom apps included, so nothing extra is needed for that.

-- Builds the value handed to addCustomApp as the `ui` field. A full http(s) URL
-- (a live dev server) passes through untouched; anything else becomes the
-- resource-relative form sd-phone rewrites into https://cfx-nui-<resource>/...
---@return string|nil
local function resolveUi()
    local resource = GetCurrentResourceName()
    local uiPage = GetResourceMetadata(resource, 'ui_page', 0)
    if not uiPage or uiPage == '' then return nil end
    if uiPage:find('^https?://') then
        return uiPage
    end
    return resource .. '/' .. uiPage
end

-- Registers (or re-registers) this resource's app with sd-phone. Safe to call more than once;
-- re-registering the same identifier just replaces it.
local function register()
    local resource = GetCurrentResourceName()
    local ok, err = exports['sd-phone']:addCustomApp({
        identifier  = Config.Identifier,
        name        = Config.Name,
        description = Config.Description,
        developer   = Config.Developer,
        defaultApp  = Config.DefaultApp,
        ui          = resolveUi(),
        icon        = ('https://cfx-nui-%s/ui/icon.svg'):format(resource),
        -- Only decides whether the ICON is drawn. server.lua re-checks the same permission on
        -- every single callback below, so a modified client asking anyway still gets nothing.
        requires = {
            check = resource .. '.CanManageLicenses',
        },
    })
    if ok then
        print(('[%s] registered with sd-phone'):format(Config.Identifier))
    else
        print(('[%s] registration failed: %s'):format(Config.Identifier, err or 'unknown error'))
    end
end

-- Initial registration once sd-phone is up.
CreateThread(function()
    while GetResourceState('sd-phone') ~= 'started' do
        Wait(500)
    end
    -- The export can land a moment after sd-phone reports "started".
    Wait(1000)
    register()
end)

-- Re-register after a phone restart so the app comes back without a reboot of this resource.
AddEventHandler('onResourceStart', function(startedResource)
    if startedResource ~= 'sd-phone' then return end
    Wait(1000)
    register()
end)

-- ============================================================
--  UI -> Lua -> server.lua
--  Every callback below just relays to a server-side ox_lib
--  callback and hands the answer straight back to the UI.
--  Permission is enforced server-side; this is only plumbing.
-- ============================================================

RegisterNUICallback('getLicenseCatalog', function(_, cb)
    local catalog = {}
    for key, def in pairs(Config.Licenses) do
        catalog[#catalog + 1] = { type = key, label = def.label }
    end
    table.sort(catalog, function(a, b) return a.label < b.label end)
    cb(catalog)
end)

RegisterNUICallback('searchCitizens', function(data, cb)
    data = data or {}
    local result = lib.callback.await('sd_license_manager:searchCitizens', false, {
        term = data.term or '',
        offset = data.offset or 0,
    })
    cb(result or { results = {}, hasMore = false })
end)

RegisterNUICallback('getCitizenLicenses', function(data, cb)
    local citizenid = data and data.citizenid
    local result = lib.callback.await('sd_license_manager:getCitizenLicenses', false, citizenid)
    cb(result or { ok = false })
end)

RegisterNUICallback('setLicense', function(data, cb)
    data = data or {}
    local result = lib.callback.await('sd_license_manager:setLicense', false, {
        citizenid = data.citizenid,
        type = data.type,
        action = data.action, -- 'give' | 'remove'
    })
    cb(result or { ok = false, message = 'No response from server.' })
end)

RegisterNUICallback('getAuditLog', function(data, cb)
    local citizenid = data and data.citizenid
    local result = lib.callback.await('sd_license_manager:getAuditLog', false, citizenid)
    cb(result or {})
end)

-- ============================================================
--  FIX: don't let the ped walk/act while typing in this app
--  sd-phone only releases movement/combat controls while ITS OWN
--  input fields are focused (a private flag inside sd-phone's own
--  client.lua that a separate app resource has no way to reach).
--  Our app has its own <input>, so we track its focus state
--  ourselves via the 'setTyping' callback below, and disable the
--  same kind of controls every frame while it's true - the exact
--  technique sd-phone itself uses, just scoped to this app.
-- ============================================================

local typingInApp = false

---@type integer[] Controls a stray keystroke could otherwise still trigger while typing:
---movement, sprint, jump, enter-vehicle, attack/aim, weapon wheel, and the number-row
---weapon-slot binds (so typing "1", "2"... in the search box doesn't swap weapons).
local BLOCKED_CONTROLS = {
    30, 31,                                             -- move left/right, move up/down
    21, 22, 23,                                         -- sprint, jump, enter vehicle
    24, 25, 37,                                         -- attack, aim, weapon wheel
    157, 158, 159, 160, 161, 162, 163, 164, 165, 166,   -- number row (weapon slots)
}

CreateThread(function()
    while true do
        if typingInApp then
            for _, control in ipairs(BLOCKED_CONTROLS) do
                DisableControlAction(0, control, true)
            end
            Wait(0)
        else
            Wait(250)
        end
    end
end)

RegisterNUICallback('setTyping', function(data, cb)
    typingInApp = data and data.typing and true or false
    cb({ ok = true })
end)

-- Safety net: if the app/phone gets closed or the resource restarts while the box still
-- had focus, don't leave movement blocked forever.
AddEventHandler('onResourceStop', function(stopped)
    if stopped == GetCurrentResourceName() then typingInApp = false end
end)
