Config = {}

---@type boolean
Config.Debug = false

---@type boolean When true, checks GitHub for bridge updates on resource start (server console only).
Config.VersionCheck = true

---@type "auto" | "qbx_core" | "qb-core" | "es_extended"
Config.Framework = "qbx_core"

---@type "auto" | "ox_inventory" | "m-Inventory" | "one_inventory" | "jaksam_inventory" | "origen_inventory" | "tgiann-inventory" | "codem-inventory" | "core_inventory" | "qs-inventory" | "qb-inventory" | "qb-framework" | "esx-framework"
Config.Inventory = "ox_inventory"

---@type "auto" | "ox_target" | "tgiann-target" | "core_focus" | "qb-target" | "sleepless_interact"
Config.Target = "ox_target"

---@type "auto" | "MrNewbVehicleKeys" | "qbx_vehiclekeys" | "cd_garage" | "mVehicle" | "okokGarage" | "qb-vehiclekeys" | "vehicles_keys" | "wasabi_carlock" | "Renewed-Vehiclekeys" | "mk_vehiclekeys" | "ak47_vehiclekeys" | "0r-vehiclekeys"
Config.VehicleKeys = "MrNewbVehicleKeys"

---@type "auto" | "ox_fuel" | "rcore_fuel" | "okokGasStation" | "LegacyFuel" | "cdn-fuel" | "lc_fuel" | "qb-fuel" | "Renewed-Fuel" | "ps-fuel" | "qs-fuelstations" | "ti_fuel" | "internal"
Config.VehicleFuel = "cdn-fuel"

---@type "auto" | "ox_lib" | "lation_ui" | "qb-menu"
Config.Menu = "ox_lib"

---@type "auto" | "internal" | "ox_lib" | "vms_notifyv2" | "codem-notification" | "brutal_notify" | "fl-notify" | "mythic_notify" | "okokNotify" | "pnotify" | "solaire_notify" | "t-notify" | "lation_ui" | "wasabi_notify" | "zsx_uiv2"
Config.Notifications = "ox_lib"

---@type "auto" | "ox_lib" | "lation_ui"
Config.Inputs = "ox_lib"

---@type "auto" | "ox_lib" | "lation_ui" | "okokTextUI" | "cd_drawtextui" | "jg-textui" | "lab-TextUI" | "zsx_uiv2"
Config.TextUI = "ox_lib"

---@type "auto" | "ox_lib" | "lation_ui" | "wasabi_uikit" | "progressbar" | "zsx_uiv2"
Config.ProgressBar = "ox_lib"

---@type "auto" | "qbx_management" | "qb-management" | "esx_society" | "vms_bossmenu" | "tk_bosstablet" | "okokBossMenu" | "codem-bossmenu" | "zat-bossmenu" | "m-BossMenu"
Config.BossMenu = "auto"

---@type "auto" | "ps-dispatch" | "cd_dispatch" | "tk_dispatch" | "rcore_dispatch" | "lb-tablet" | "origen_police" | "core_dispatch" | "kartik-mdt" | "codem-dispatch" | "wasabi_mdt" | "redutzu-mdt" | "internal"
Config.Dispatch = "auto"

---Task group menu limits, shared by the client menu and the server callbacks.
Config.TaskGroups = {
    DefaultMaxPlayers = 8,
    MaxMaxPlayers = 8,
    MinMaxPlayers = 2,
    DefaultImage = '',
    InviteRadius = 10.0,
    JoinCodeLength = 6,
    MaxNameLength = 32,
}
