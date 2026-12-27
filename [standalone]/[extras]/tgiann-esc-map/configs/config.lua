tgiCoreExports = exports["tgiann-core"]
config = tgiCoreExports:getConfig()

config.langs = {}

---@type EscMapConfig
---@diagnostic disable-next-line: missing-fields
config.escMap = {}

-- In game hour the day map starts (0-23)
config.escMap.dayStartHour = 6

-- In game hour the night map starts (0-23)
config.escMap.nightStartHour = 20

-- How often the in game clock is checked, in milliseconds
config.escMap.checkInterval = 2000

-- Keeps the night textures in memory while the day map is active
-- true = no loading delay when night starts, but uses more video memory all day
config.escMap.keepNightTexturesLoaded = false

-- How long to wait for a night texture to stream in, in milliseconds
config.escMap.textureLoadTimeout = 10000

-- Prints what the script does to the console and enables the /escmapmode command
-- That command locks the map to day or night so you can check both without waiting for the clock
config.escMap.debug = false

-- Who can use the /escmapmode command, set to false to let everyone use it
config.escMap.debugCommandPermission = "group.admin"
