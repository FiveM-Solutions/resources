config.escMap.postals = {}

-- Turns the postal code layer on or off for everyone
-- false = nothing is loaded and players don't see the postal button on the map
config.escMap.postals.enabled = true

-- Shows postal codes on the pause menu map for players who haven't picked a setting yet
config.escMap.postals.showOnMap = true

-- Shows postal codes on the radar for players who haven't picked a setting yet
-- Keeps the postal textures in memory the whole time it's on
config.escMap.postals.showOnRadar = false

-- How see-through the postal codes are, 0 = invisible, 100 = fully visible
config.escMap.postals.alpha = 100

-- Postal codes only show on the pause map once you zoom in close enough, so they don't cover the whole map
-- The number is how many meters of map fit across the screen from left to right, postals show while less than this is visible
-- Higher = they show while zoomed out further, lower = you have to zoom in more, false = always show
-- For scale: the whole map is about 9000 meters wide, Los Santos city about 3000
config.escMap.postals.maxMapWidth = 4500

-- How long postal codes take to fade in and out while zooming the pause map, in milliseconds
config.escMap.postals.fadeTime = 200

-- Adds a postal code search to the postal menu of the map panel, picking a result sets a waypoint there
config.escMap.postals.search = true
