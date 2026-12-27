---@alias EscMapMode "day" | "night"

---@class EscMapTexture
---@field day string streamed texture dictionary used while the day map is active
---@field dayTexture? string texture name inside the day dictionary when it differs from the dictionary name
---@field night string streamed texture dictionary that replaces it while the night map is active

---@class EscMapZoomLevel
---@field zoomScale number
---@field zoomSpeed number
---@field scrollSpeed number
---@field tilesX number
---@field tilesY number

---@class EscMapConfig
---@field dayStartHour number
---@field nightStartHour number
---@field checkInterval number
---@field keepNightTexturesLoaded boolean
---@field textureLoadTimeout number
---@field debug boolean
---@field debugCommandPermission string | false
---@field textures EscMapTexture[]
---@field cayoTextures EscMapTexture[]
---@field cayoPerico boolean
---@field radarZoom number | false
---@field radarZoomInterval number
---@field zoomLevels EscMapZoomLevel[]
---@field legend EscMapLegendConfig
---@field postals EscMapPostalsConfig

---@class EscMapLegendCategory
---@field key string
---@field label string language key of the header
---@field match string[] legend names that belong to this category

---@class EscMapLegendConfig
---@field enabled boolean
---@field refreshInterval number
---@field highlightInterval number
---@field playerIcon string
---@field categories EscMapLegendCategory[]

---@class EscMapPostalsConfig
---@field enabled boolean
---@field showOnMap boolean default for players who have not chosen yet
---@field showOnRadar boolean default for players who have not chosen yet
---@field alpha number 0..100
---@field maxMapWidth number | false world meters across the pause map above which postals fade out, false = always shown
---@field fadeTime number fade duration in milliseconds
---@field search boolean

---@class EscMapPostal
---@field code string
---@field x number
---@field y number

---@class EscMapPostalTile
---@field dict string texture dictionary, the texture inside has the same name
---@field x number world X of the tile's top-left corner
---@field y number world Y of the tile's top-left corner

---@class LegendEntry
---@field index number
---@field uniqueId number id the game gave the legend row legend row index inside the pause map scaleform
---@field label string
---@field icon string | false blip texture name, false when the row has no icon
---@field color string
---@field count number
---@field value number
---@field hidden boolean

---@class LegendLocation : LegendEntry
---@field key string row identity for the panel ("category:<index>" for a category row, the label otherwise)
---@field isPlayer boolean
---@field category string
