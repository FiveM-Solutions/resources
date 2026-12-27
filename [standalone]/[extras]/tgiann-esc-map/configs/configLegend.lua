config.escMap.legend = {}

-- Shows the location list next to the pause menu map
config.escMap.legend.enabled = true

-- How often the legend is re-read while the map is open, in milliseconds
-- Blips that appear or disappear show up in the list after this delay
config.escMap.legend.refreshInterval = 500

-- How often the highlighted row is synced from the game to the list, in milliseconds
config.escMap.legend.highlightInterval = 100

-- Blip texture of the player marker, that row is pinned to the top of the list
config.escMap.legend.playerIcon = "radar_centre"

-- Categories shown as headers in the list, in this order
-- label = key from the language file, match = legend names that belong to the category (not case sensitive)
-- Names that match nothing go to the last category
---@type EscMapLegendCategory[]
config.escMap.legend.categories = {
    {
        key = "government",
        label = "CATEGORY_GOVERNMENT",
        match = { "City Hall", "Courthouse", "DMV", "Hospital", "Jail", "Prison", "Park Ranger", "Police", "Police Department", "Police Station", "Sheriff", "Fire Station", "Fire Department", "Town Hall" },
    },
    {
        key = "jobs",
        label = "CATEGORY_JOBS",
        match = { "Job Center", "Taxi", "Taxi Depot", "Garbage Depot", "Garbage Dropoff", "Trucker", "Truck Depot", "Mechanic", "Farm", "Farm Contact", "Fishing", "Mining", "Lumberjack", "Bus Depot", "Delivery", "Golf Course", "Butcher" },
    },
    {
        key = "shops",
        label = "CATEGORY_SHOPS",
        match = { "24/7", "24/7 Store", "Store", "Ammu-Nation", "Ammunation", "Barber", "Clothing", "Clothing Store", "Clothes Store", "Gas Station", "Los Santos Customs", "Tattoo", "Tattoo Parlor", "Bar", "Restaurant", "Burger Shot", "Cluckin Bell", "Pawn Shop", "Hardware Store", "Vehicle Shop", "Dealership" },
    },
    {
        key = "housing",
        label = "CATEGORY_HOUSING",
        match = { "Apartment", "House", "Motel", "Garage", "Safehouse", "Real Estate", "Property" },
    },
    {
        key = "other",
        label = "CATEGORY_OTHER",
        match = {},
    },
}
