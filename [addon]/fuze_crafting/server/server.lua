local QBCore, ESX, QBX = nil, nil, nil

-- Initialize Framework
if Config.Framework == 'qb-core' then
    QBCore = exports['qb-core']:GetCoreObject()
elseif Config.Framework == 'esx' then
    ESX = exports['es_extended']:getSharedObject()
elseif Config.Framework == 'qbx_core' then
    QBX = exports.qbx_core:GetCoreObject()
end

-- Get Player Function
function GetPlayer(source)
    if Config.Framework == 'qb-core' then
        return QBCore.Functions.GetPlayer(source)
    elseif Config.Framework == 'esx' then
        return ESX.GetPlayerFromId(source)
    elseif Config.Framework == 'qbx_core' then
        return QBX.Functions.GetPlayer(source)
    end
end

-- Get Player Identifier
function GetPlayerIdentifier(source)
    if Config.Framework == 'qb-core' or Config.Framework == 'qbx_core' then
        local Player = GetPlayer(source)
        return Player.PlayerData.citizenid
    elseif Config.Framework == 'esx' then
        local Player = GetPlayer(source)
        return Player.identifier
    end
end

-- Check if Player Has Item
function HasItem(source, item, amount)
    local Player = GetPlayer(source)
    
    if Config.Inventory == 'qb-inventory' then
        if Config.Framework == 'qb-core' or Config.Framework == 'qbx_core' then
            local playerItem = Player.Functions.GetItemByName(item)
            if playerItem and playerItem.amount >= amount then
                return true
            end
        elseif Config.Framework == 'esx' then
            local playerItem = Player.getInventoryItem(item)
            if playerItem and playerItem.count >= amount then
                return true
            end
        end
    elseif Config.Inventory == 'ox_inventory' then
        local count = exports.ox_inventory:GetItemCount(source, item)
        if count >= amount then
            return true
        end
    end
    
    return false
end

-- Remove Item from Player
function RemoveItem(source, item, amount)
    local Player = GetPlayer(source)
    
    if Config.Inventory == 'qb-inventory' then
        if Config.Framework == 'qb-core' or Config.Framework == 'qbx_core' then
            Player.Functions.RemoveItem(item, amount)
            TriggerClientEvent('inventory:client:ItemBox', source, QBCore.Shared.Items[item], 'remove', amount)
        elseif Config.Framework == 'esx' then
            Player.removeInventoryItem(item, amount)
        end
    elseif Config.Inventory == 'ox_inventory' then
        exports.ox_inventory:RemoveItem(source, item, amount)
    end
end

-- Add Item to Player
function AddItem(source, item, amount)
    local Player = GetPlayer(source)
    
    if Config.Inventory == 'qb-inventory' then
        if Config.Framework == 'qb-core' or Config.Framework == 'qbx_core' then
            Player.Functions.AddItem(item, amount)
            TriggerClientEvent('inventory:client:ItemBox', source, QBCore.Shared.Items[item], 'add', amount)
        elseif Config.Framework == 'esx' then
            Player.addInventoryItem(item, amount)
        end
    elseif Config.Inventory == 'ox_inventory' then
        exports.ox_inventory:AddItem(source, item, amount)
    end
end

-- Send Discord Log
function SendDiscordLog(source, recipe, tableIndex)
    if not Config.EnableDiscordLogs then return end
    
    local Player = GetPlayer(source)
    local playerName = GetPlayerName(source)
    local identifier = GetPlayerIdentifier(source)
    local craftingTable = Config.CraftingTables[tableIndex]
    
    local ingredientsText = ''
    for i, ingredient in ipairs(recipe.ingredients) do
        ingredientsText = ingredientsText .. ingredient.amount .. 'x ' .. ingredient.item
        if i < #recipe.ingredients then
            ingredientsText = ingredientsText .. ', '
        end
    end
    
    local embed = {
        {
            ['title'] = '**Crafting System Log**',
            ['color'] = 3447003,
            ['fields'] = {
                {
                    ['name'] = 'Player',
                    ['value'] = playerName .. ' (' .. identifier .. ')',
                    ['inline'] = true
                },
                {
                    ['name'] = 'Crafting Table',
                    ['value'] = craftingTable.name,
                    ['inline'] = true
                },
                {
                    ['name'] = 'Item Crafted',
                    ['value'] = recipe.label .. ' (' .. recipe.item .. ')',
                    ['inline'] = false
                },
                {
                    ['name'] = 'Ingredients Used',
                    ['value'] = ingredientsText,
                    ['inline'] = false
                },
                {
                    ['name'] = 'Amount Crafted',
                    ['value'] = recipe.amount,
                    ['inline'] = true
                }
            },
            ['footer'] = {
                ['text'] = os.date('%Y-%m-%d %H:%M:%S'),
            },
        }
    }
    
    PerformHttpRequest(Config.DiscordWebhook, function(err, text, headers) end, 'POST', json.encode({
        username = Config.DiscordBotName,
        avatar_url = Config.DiscordAvatar,
        embeds = embed
    }), { ['Content-Type'] = 'application/json' })
end

-- Craft Item Event
RegisterNetEvent('crafting:server:craftItem', function(recipe, tableIndex)
    local source = source
    local Player = GetPlayer(source)
    
    if not Player then return end
    
    -- Check if player has all ingredients
    local hasAllIngredients = true
    for _, ingredient in ipairs(recipe.ingredients) do
        if not HasItem(source, ingredient.item, ingredient.amount) then
            hasAllIngredients = false
            break
        end
    end
    
    if not hasAllIngredients then
        TriggerClientEvent('ox_lib:notify', source, {
            title = 'Crafting System',
            description = Config.Lang['missing_ingredients'],
            type = 'error',
            duration = Config.NotificationDuration
        })
        return
    end
    
    -- Remove ingredients
    for _, ingredient in ipairs(recipe.ingredients) do
        RemoveItem(source, ingredient.item, ingredient.amount)
    end
    
    -- Add crafted item
    AddItem(source, recipe.item, recipe.amount)
    
    -- Send success notification
    TriggerClientEvent('ox_lib:notify', source, {
        title = 'Crafting System',
        description = string.format(Config.Lang['crafting_success'], recipe.label),
        type = 'success',
        duration = Config.NotificationDuration
    })
    
    -- Send Discord Log
    SendDiscordLog(source, recipe, tableIndex)
end)
