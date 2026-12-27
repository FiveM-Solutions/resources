---@diagnostic disable: duplicate-set-field
Clothing = Clothing or {}
Clothing.Players = {}

--- Load and cache the full appearance record for a player from your database.
--- Should populate Clothing.Players[citizenId] with a table containing
--- at minimum: { model = <number>, skin = <raw>, converted = <bridge format> }.
---@param src number Server ID of the player
---@return table|nil
function Clothing.LoadPlayerAppearance(src)
    src = src and tonumber(src)
    assert(src, "src is nil")
    local citId = Bridge.Framework.GetPlayerIdentifier(src)
    if not citId then return end

    if Clothing.Players[citId] then return Clothing.Players[citId] end

    -- Query your database here for the player's appearance row.
    -- The shape of the result depends on your clothing resource's schema.
    -- local result = MySQL.query.await('SELECT ...', { citId })
    -- if not result or not result[1] then return end

    -- local model = <extract model from result or ped>
    -- local skinData = <decode the raw appearance JSON>
    -- local converted = <transform to bridge format if needed>

    -- Clothing.Players[citId] = {
    --     model = model,
    --     skin = skinData,
    --     converted = converted,
    -- }

    return Clothing.Players[citId]
end

--- Name of the clothing resource being bridged.
---@return string
Clothing.GetResourceName = function()
    return 'custom'
end

--- Retrieve the bridge-formatted appearance for a player.
---@param src number Server ID
---@param fullData boolean When true, returns the raw cache object instead of just the converted table
---@return table|nil
function Clothing.GetAppearance(src, fullData)
    if fullData then
        return Clothing.LoadPlayerAppearance(src)
    end
    local completeData = Clothing.LoadPlayerAppearance(src)
    if not completeData then return nil end
    return completeData.converted
end

--- Persist the player's current appearance to your database.
---@param src number|string Server ID
function Clothing.Save(src)
    src = src and tonumber(src)
    assert(src, "src is nil")
    local citId = Bridge.Framework.GetPlayerIdentifier(src)
    if not citId then return end
    local record = Clothing.LoadPlayerAppearance(src)
    if not record then return end

    -- Write record.skin (or record.converted) back to your table.
    -- MySQL.update.await('UPDATE ... SET skin = ? WHERE ...', { json.encode(record.skin), citId })
end

--- Apply a set of appearance values to a player and optionally persist them.
---@param src number Server ID
---@param data table Appearance data in bridge format
---@param updateBackup boolean Overwrite the stored backup with the current look before applying
---@param save boolean Write the change to the database immediately
---@return table|nil Updated cache entry, or nil on failure
function Clothing.SetAppearance(src, data, updateBackup, save)
    src = src and tonumber(src)
    assert(src, "src is nil")
    local citId = Bridge.Framework.GetPlayerIdentifier(src)
    if not citId then return end
    local model = GetEntityModel(GetPlayerPed(src))
    if not model then return end

    local currentClothing = Clothing.LoadPlayerAppearance(src)
    if not currentClothing then return end

    local currentSkin = currentClothing.skin
    for k, v in pairs(data) do
        currentSkin[k] = v
    end

    if not Clothing.Players[citId].backup or updateBackup then
        Clothing.Players[citId].backup = currentClothing.converted
    end

    Clothing.Players[citId] = Clothing.Players[citId] or {}
    Clothing.Players[citId].skin = currentSkin
    Clothing.Players[citId].model = model
    Clothing.Players[citId].converted = currentSkin

    if save then
        -- Persist to your database here.
        -- MySQL.update.await('UPDATE ... SET skin = ? WHERE ...', { json.encode(currentSkin), citId })
    end

    TriggerClientEvent('aura_bridge:client:SetAppearance', src, Clothing.Players[citId].converted)
    return Clothing.Players[citId]
end

--- Convenience wrapper: pick the male or female variant based on the player's ped model.
---@param src number Server ID
---@param data table Must contain `.male` and `.female` keys, each a valid appearance table
---@return table|nil
function Clothing.SetAppearanceByGender(src, data)
    local tbl = Clothing.IsMale(src) and data.male or data.female
    return Clothing.SetAppearance(src, tbl)
end

--- Restore a player to their last backed-up appearance (set when updateBackup was true).
---@param src number Server ID
---@return boolean|nil
function Clothing.Revert(src)
    src = src and tonumber(src)
    assert(src, "src is nil")
    local record = Clothing.LoadPlayerAppearance(src)
    if not record then return end
    local backup = record.backup
    if not backup then return end
    return Clothing.SetAppearance(src, backup)
end

--- Open the clothing menu for a specific player (server-side trigger).
---@param src number Server ID
function Clothing.OpenMenu(src)
    src = src and tonumber(src)
    assert(src, "src is nil")
    -- Trigger your resource's menu open event for this player.
    -- TriggerClientEvent('your_resource:client:openMenu', src)
end

Callback.Register('aura_bridge:cb:GetAppearance', function(source)
    return Clothing.GetAppearance(source)
end)

AddEventHandler('aura_bridge:Server:OnPlayerLoaded', function(src)
    src = src and tonumber(src)
    assert(src, "src is nil")
    Clothing.LoadPlayerAppearance(src)
end)

AddEventHandler('aura_bridge:Server:OnPlayerUnload', function(src)
    src = src and tonumber(src)
    assert(src, "src is nil")
    local strSrc = tostring(src)
    Clothing.Players[strSrc] = nil
end)

AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for _, playerId in ipairs(GetPlayers()) do
        local src = tonumber(playerId)
        local strSrc = tostring(src)
        if not Clothing.Players[strSrc] then
            Clothing.Players[strSrc] = Clothing.GetAppearance(src)
        end
    end
end)

Bridge.RegisterModule("Clothing", Clothing)
