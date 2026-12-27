-- Day textures are streamed under their original names, the night ones replace them after dark
-- day = texture dictionary of the day tile, dayTexture = texture name inside it (only when it differs)
-- Only change these if you rename the files inside the stream folder
---@type EscMapTexture[]
config.escMap.textures = {
    { day = "minimap_0_0",     dayTexture = "minimap_sea_0_0",       night = "tgiann_escmap_night_0_0" },
    { day = "minimap_0_1",     dayTexture = "minimap_sea_0_1",       night = "tgiann_escmap_night_0_1" },
    { day = "minimap_1_0",     dayTexture = "minimap_sea_1_0",       night = "tgiann_escmap_night_1_0" },
    { day = "minimap_1_1",     dayTexture = "minimap_sea_1_1",       night = "tgiann_escmap_night_1_1" },
    { day = "minimap_2_0",     dayTexture = "minimap_sea_2_0",       night = "tgiann_escmap_night_2_0" },
    { day = "minimap_2_1",     dayTexture = "minimap_sea_2_1",       night = "tgiann_escmap_night_2_1" },
    { day = "minimap_lod_128", night = "tgiann_escmap_night_lod_128" },
    { day = "minimap_sea_0_0", night = "tgiann_escmap_night_sea_0_0" },
    { day = "minimap_sea_0_1", night = "tgiann_escmap_night_sea_0_1" },
    { day = "minimap_sea_1_0", night = "tgiann_escmap_night_sea_1_0" },
    { day = "minimap_sea_1_1", night = "tgiann_escmap_night_sea_1_1" },
    { day = "minimap_sea_2_0", night = "tgiann_escmap_night_sea_2_0" },
    { day = "minimap_sea_2_1", night = "tgiann_escmap_night_sea_2_1" },
}

-- Cayo Perico island texture drawn over the map, only loaded when cayoPerico is true
---@type EscMapTexture[]
config.escMap.cayoTextures = {
    { day = "tgiann_cayo", night = "tgiann_cayo_night" },
}

-- Draws Cayo Perico on the pause map and the radar with the same day/night switch as the mainland
config.escMap.cayoPerico = true

-- Radar zoom applied while the player is inside a vehicle, set to false to leave the game zoom alone
config.escMap.radarZoom = 1100

-- How often the radar zoom is reapplied while driving, in milliseconds
config.escMap.radarZoomInterval = 250

-- Zoom steps of the pause menu map, listed from the closest to the widest
-- These match the tile layout of the map inside the stream folder, changing them moves or scales the map
---@type EscMapZoomLevel[]
config.escMap.zoomLevels = {
    { zoomScale = 2.75,  zoomSpeed = 0.9, scrollSpeed = 0.08, tilesX = 0.0, tilesY = 0.0 },
    { zoomScale = 2.8,   zoomSpeed = 0.9, scrollSpeed = 0.08, tilesX = 0.0, tilesY = 0.0 },
    { zoomScale = 8.0,   zoomSpeed = 0.9, scrollSpeed = 0.08, tilesX = 0.0, tilesY = 0.0 },
    { zoomScale = 20.0,  zoomSpeed = 0.9, scrollSpeed = 0.08, tilesX = 0.0, tilesY = 0.0 },
    { zoomScale = 35.0,  zoomSpeed = 0.9, scrollSpeed = 0.08, tilesX = 0.0, tilesY = 0.0 },
    { zoomScale = 55.0,  zoomSpeed = 0.0, scrollSpeed = 0.1,  tilesX = 2.0, tilesY = 1.0 },
    { zoomScale = 450.0, zoomSpeed = 0.0, scrollSpeed = 0.1,  tilesX = 1.0, tilesY = 1.0 },
    { zoomScale = 6.0,   zoomSpeed = 0.0, scrollSpeed = 0.0,  tilesX = 0.0, tilesY = 0.0 },
    { zoomScale = 11.0,  zoomSpeed = 0.0, scrollSpeed = 0.0,  tilesX = 2.0, tilesY = 3.0 },
}
