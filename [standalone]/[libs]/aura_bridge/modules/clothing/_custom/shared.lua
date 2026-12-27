---@diagnostic disable: duplicate-set-field
Clothing = Clothing or {}

-- Bridge canonical format (used across all modules):
--
-- components = {
--     { component_id = 0,  drawable = <int>, texture = <int> },  -- Head
--     { component_id = 1,  drawable = <int>, texture = <int> },  -- Mask
--     { component_id = 2,  drawable = <int>, texture = <int> },  -- Hair
--     { component_id = 3,  drawable = <int>, texture = <int> },  -- Arms
--     { component_id = 4,  drawable = <int>, texture = <int> },  -- Pants
--     { component_id = 5,  drawable = <int>, texture = <int> },  -- Bag
--     { component_id = 6,  drawable = <int>, texture = <int> },  -- Shoes
--     { component_id = 7,  drawable = <int>, texture = <int> },  -- Chain
--     { component_id = 8,  drawable = <int>, texture = <int> },  -- Shirt
--     { component_id = 9,  drawable = <int>, texture = <int> },  -- Body Armour
--     { component_id = 10, drawable = <int>, texture = <int> },  -- Decals
--     { component_id = 11, drawable = <int>, texture = <int> },  -- Torso
-- }
-- props = {
--     { prop_id = 0, drawable = <int>, texture = <int> },  -- Hat
--     { prop_id = 1, drawable = <int>, texture = <int> },  -- Glasses
--     { prop_id = 2, drawable = <int>, texture = <int> },  -- Ear
--     { prop_id = 6, drawable = <int>, texture = <int> },  -- Watch
--     { prop_id = 7, drawable = <int>, texture = <int> },  -- Bracelet
-- }

--- Convert from your resource's native format into the bridge canonical format.
--- Called before data reaches SetAppearance / GetAppearance.
---@param rawData table Appearance blob straight from your database or export
---@return table Bridge-format appearance
function Clothing.ConvertFromCustom(rawData)
    -- Transform rawData into the canonical { components = {...}, props = {...} } shape.
    -- The exact mapping depends entirely on how your resource stores appearance data.
    return rawData
end

--- Convert from bridge canonical format back into your resource's native format.
--- Called when saving or passing data back to your resource's exports.
---@param bridgeData table Appearance in bridge canonical format
---@return table Your resource's native appearance format
function Clothing.ConvertToCustom(bridgeData)
    -- Transform the canonical format into whatever your resource expects.
    return bridgeData
end
