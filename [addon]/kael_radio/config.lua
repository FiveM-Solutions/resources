Config = {}

-- Prints extra diagnostics to the F8 / server console and draws jammer zones.
Config.Debug = false

---------------------------------------------------------------------------
-- Framework Bridge
-- 'auto' dynamically checks for running framework resources (qbx_core, qb-core, es_extended)
-- or fallback to 'standalone'. You can force a specific framework here.
---------------------------------------------------------------------------
Config.Framework = 'qbox' -- 'auto' | 'qbox' | 'qbcore' | 'esx' | 'standalone'

---------------------------------------------------------------------------
-- Inventory
-- 'auto' checks for ox_inventory, qs-inventory, codem-inventory, qb-inventory, or fallback to framework.
-- Set system = 'none' to run without an inventory (standalone item-less radio).
---------------------------------------------------------------------------
Config.Inventory = {
    system = 'ox',              -- 'auto' | 'ox' | 'qb' | 'qs' | 'codem' | 'none'
    radioItems = { 'radio' },   -- items that act as a radio
    requireItem = true,         -- /radio and keybind require one of radioItems (false = standalone radio)
    batteryItem = 'radiocell',
}

---------------------------------------------------------------------------
-- Voice Systems
-- 'auto' checks for pma-voice, saltychat, or mumble-voip.
---------------------------------------------------------------------------
Config.Voice = {
    system = 'pma-voice',        -- 'auto' | 'pma-voice' | 'saltychat' | 'mumble-voip'
    resource = 'pma-voice',      -- fallback resource name if auto
    defaultVolume = 80,
    minVolume = 0,
    maxVolume = 100,
    micClicks = true,            -- default for players who never changed it
    leaveOnDeath = true,         -- disconnect when the player dies / goes down
    enforceChannelChecks = true, -- server-side voice channel checks (pma-voice)
}

---------------------------------------------------------------------------
-- Commands (set a name to false to disable that command)
---------------------------------------------------------------------------
Config.Commands = {
    radio = 'radio',            -- open the radio
    recharge = 'rechargeradio', -- use a battery cell on the active radio
    reset = 'remradiodata',     -- wipe this player's saved radio settings
}

---------------------------------------------------------------------------
-- Keybinds (players can rebind these in Settings > Key Bindings > FiveM)
---------------------------------------------------------------------------
Config.Keybinds = {
    open = 'EQUALS',
    nextChannel = 'PERIOD',
    prevChannel = 'COMMA',
    channelStep = 1.0,          -- MHz per next/prev press
}

---------------------------------------------------------------------------
-- Frequencies
---------------------------------------------------------------------------
Config.Frequency = {
    min = 1.0,
    max = 500.0,
    decimals = 2,               -- frequency precision (2 = 123.45 MHz)
}

---------------------------------------------------------------------------
-- Channels & Server-Side Permissions
-- Key: frequency. An integer key also covers its sub-frequencies
-- (e.g. [1] applies to 1.00 - 1.99) unless a more specific key exists.
--   label        display name on the radio and HUD
--   jobs         list of jobs allowed to join (omit for public)
--   minGrade     minimum job grade required (number or table by job)
--   gangs        list of gangs allowed to join
--   requireDuty  job members must be on duty (default true)
--   emergency    marks channel as emergency dispatch / priority
---------------------------------------------------------------------------
Config.Channels = {
    [1]   = { label = 'LSPD TAC #1',  jobs = { 'police', 'bcso', 'sasp', 'ambulance' }, minGrade = 0, requireDuty = true, emergency = true },
    [2]   = { label = 'LSPD TAC #2',  jobs = { 'police', 'bcso', 'sasp', 'ambulance' }, minGrade = 1, requireDuty = true, emergency = true },
    [3]   = { label = 'LSPD Command', jobs = { 'police', 'bcso', 'sasp', 'ambulance' }, minGrade = 3, requireDuty = true, emergency = true },
    [4]   = { label = 'EMS Primary',  jobs = { 'police', 'bcso', 'sasp', 'ambulance' }, minGrade = 0, requireDuty = true, emergency = true },
    [5]   = { label = 'EMS TAC #2',   jobs = { 'police', 'bcso', 'sasp', 'ambulance' }, minGrade = 1, requireDuty = true, emergency = true },
    [6]   = { label = 'Fire Dispatch',jobs = { 'police', 'bcso', 'sasp', 'ambulance' }, minGrade = 0, requireDuty = true, emergency = true },
    [7]   = { label = 'State Police', jobs = { 'police', 'bcso', 'sasp', 'ambulance' }, minGrade = 2, requireDuty = true, emergency = true },
    [8]   = { label = 'LSPD Air #1',  jobs = { 'police', 'bcso', 'sasp', 'ambulance' }, minGrade = 2, requireDuty = true, emergency = true },
    [9]   = { label = 'LSPD Air #2',  jobs = { 'police', 'bcso', 'sasp', 'ambulance' }, minGrade = 2, requireDuty = true, emergency = true },
    [10]  = { label = 'High Command', jobs = { 'police', 'bcso', 'sasp', 'ambulance' }, minGrade = 4, requireDuty = true, emergency = true },
    [155.10] = { label = 'Police Dispatch', jobs = { 'police', 'bcso', 'sasp', 'ambulance' }, minGrade = 0, requireDuty = true, emergency = true },
    [420] = { label = 'Ballas CH#1', gangs = { 'ballas' } },
    [421] = { label = 'LostMC CH#1', gangs = { 'lostmc' } },
    [422] = { label = 'Vagos CH#1',  gangs = { 'vagos' } },
}

---------------------------------------------------------------------------
-- Handheld prop + animation while the radio UI is open
---------------------------------------------------------------------------
Config.Prop = {
    enabled = true,
    model = 'prop_cs_hand_radio',   -- handheld two-way radio
    bone = 57005,                   -- SKEL_R_Hand
    offset = vec3(0.14, 0.01, -0.02),
    rotation = vec3(110.0, 120.0, -15.0),
    rotationOrder = 2,
    networked = true,               -- visible to other players
    anim = {
        dict = 'cellphone@',
        clip = 'cellphone_text_read_base',
        flag = 49,                  -- upper body, looped, player can move
        blendIn = 3.0,
        blendOut = 3.0,
    },
}

---------------------------------------------------------------------------
-- Interface
---------------------------------------------------------------------------
Config.UI = {
    closeOnConnect = true,      -- close the UI after a successful connect (stays connected)
    closeDelay = 650,           -- ms to show the "connected" confirmation before closing
    allowWalking = true,        -- players may enable "walk while radio open"
    bootAnimation = 'first',    -- 'first' (once per session) | 'always' | 'never'
    bootDuration = 1100,        -- ms
    defaultTheme = 'cyan',      -- cyan | emerald | amber | violet | crimson
    clock = 'game',             -- 'game' (in-game time) | 'local' (player's PC time)
    hud = 'default',            -- channel member HUD: 'default' (player toggle) | 'always' | 'never'
    presets = {                 -- quick buttons on the keypad screen
        { label = 'DISP', frequency = 155.10, icon = 'shield' },
        { label = 'TAC1', frequency = 1.0, icon = 'shield' },
        { label = 'EMS',  frequency = 4.0, icon = 'medic' },
        { label = 'FIRE', frequency = 6.0, icon = 'fire' },
    },
}

---------------------------------------------------------------------------
-- Notifications
--   'auto'    on the radio screen while it is open, ox_lib otherwise
--   'nui'     radio screen only (silent while closed)
--   'ox_lib'  always ox_lib
---------------------------------------------------------------------------
Config.Notify = {
    mode = 'auto',
    duration = 4000,
    position = 'top-right',
}

---------------------------------------------------------------------------
-- Battery (requires an inventory; each radio item gets a serial number)
---------------------------------------------------------------------------
Config.Battery = {
    enabled = false,
    drain = 1,                   -- percent per interval
    interval = 1,                -- minutes
    drainWhileDisconnected = false,
    saveInterval = 5,            -- minutes between battery.json autosaves
}

