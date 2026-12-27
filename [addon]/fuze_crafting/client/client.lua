local QBCore, ESX, QBX = nil, nil, nil
local PlayerData = {}
local craftingProps = {}

-- Initialize Framework
CreateThread(function()
    if Config.Framework == 'qb-core' then
        QBCore = exports['qb-core']:GetCoreObject()
        PlayerData = QBCore.Functions.GetPlayerData()
    elseif Config.Framework == 'esx' then
        ESX = exports['es_extended']:getSharedObject()
        while not ESX.IsPlayerLoaded() do Wait(100) end
        PlayerData = ESX.GetPlayerData()
    elseif Config.Framework == 'qbx_core' then
        QBX = exports.qbx_core:GetCoreObject()
        PlayerData = QBX.Functions.GetPlayerData()
    end
end)

-- Update Player Data on Job Change
if Config.Framework == 'qb-core' then
    RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
        PlayerData = QBCore.Functions.GetPlayerData()
    end)
    RegisterNetEvent('QBCore:Client:OnJobUpdate', function(job)
        PlayerData.job = job
    end)
elseif Config.Framework == 'esx' then
    RegisterNetEvent('esx:playerLoaded', function(xPlayer)
        PlayerData = xPlayer
    end)
    RegisterNetEvent('esx:setJob', function(job)
        PlayerData.job = job
    end)
elseif Config.Framework == 'qbx_core' then
    RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
        PlayerData = QBX.Functions.GetPlayerData()
    end)
    RegisterNetEvent('QBCore:Client:OnJobUpdate', function(job)
        PlayerData.job = job
    end)
end

-- Spawn Crafting Props
CreateThread(function()
    for i, table in ipairs(Config.CraftingTables) do
        local modelHash = GetHashKey(table.prop)
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do
            Wait(100)
        end
        
        local prop = CreateObject(modelHash, table.coords.x, table.coords.y, table.coords.z, false, false, false)
        SetEntityHeading(prop, table.heading)
        FreezeEntityPosition(prop, true)
        SetEntityAsMissionEntity(prop, true, true)
        craftingProps[i] = prop
    end
end)

-- Check if Player Has Required Job
function HasRequiredJob(jobLock)
    if not Config.EnableJobLock or #jobLock == 0 then
        return true
    end
    
    local playerJob = nil
    if Config.Framework == 'qb-core' or Config.Framework == 'qbx_core' then
        playerJob = PlayerData.job.name
    elseif Config.Framework == 'esx' then
        playerJob = PlayerData.job.name
    end
    
    for _, job in ipairs(jobLock) do
        if playerJob == job then
            return true
        end
    end
    
    return false
end

-- Send Notification
function SendNotification(message, type)
    if Config.NotificationStyle == 'advanced' then
        lib.notify({
            title = 'Crafting System',
            description = message,
            type = type or 'info',
            duration = Config.NotificationDuration,
            position = 'top'
        })
    else
        if Config.Framework == 'qb-core' or Config.Framework == 'qbx_core' then
            QBCore.Functions.Notify(message, type or 'primary', Config.NotificationDuration)
        elseif Config.Framework == 'esx' then
            ESX.ShowNotification(message)
        end
    end
end

-- Open Crafting Menu
function OpenCraftingMenu(tableIndex)
    local craftingTable = Config.CraftingTables[tableIndex]
    
    -- Check Job Lock
    if not HasRequiredJob(craftingTable.jobLock) then
        SendNotification(Config.Lang['no_job'], 'error')
        return
    end
    
    local options = {}
    
    for _, recipe in ipairs(craftingTable.recipes) do
        local ingredientsText = ''
        for i, ingredient in ipairs(recipe.ingredients) do
            ingredientsText = ingredientsText .. ingredient.amount .. 'x ' .. ingredient.item
            if i < #recipe.ingredients then
                ingredientsText = ingredientsText .. ', '
            end
        end
        
        table.insert(options, {
            title = recipe.label,
            description = 'Required: ' .. ingredientsText,
            icon = 'hammer',
            onSelect = function()
                StartCrafting(recipe, tableIndex)
            end
        })
    end
    
    lib.registerContext({
        id = 'crafting_menu_' .. tableIndex,
        title = craftingTable.name,
        options = options
    })
    
    lib.showContext('crafting_menu_' .. tableIndex)
end

-- Start Crafting Process
function StartCrafting(recipe, tableIndex)
    local craftingTable = Config.CraftingTables[tableIndex]
    
    SendNotification(Config.Lang['crafting_started'], 'info')
    
    if lib.progressCircle({
        duration = recipe.craftTime,
        position = 'bottom',
        label = 'Crafting ' .. recipe.label,
        useWhileDead = false,
        canCancel = true,
        disable = {
            move = true,
            car = true,
            combat = true
        },
        anim = {
            dict = 'mini@repair',
            clip = 'fixing_a_player'
        }
    }) then
        TriggerServerEvent('crafting:server:craftItem', recipe, tableIndex)
    else
        SendNotification(Config.Lang['crafting_cancelled'], 'error')
    end
end

-- Setup Targeting for Crafting Tables
CreateThread(function()
    Wait(2000) -- Wait for props to spawn
    
    for i, table in ipairs(Config.CraftingTables) do
        exports.ox_target:addSphereZone({
            coords = table.coords,
            radius = table.targetDistance,
            options = {
                {
                    name = 'crafting_table_' .. i,
                    icon = 'fas fa-hammer',
                    label = Config.Lang['open_crafting'],
                    onSelect = function()
                        OpenCraftingMenu(i)
                    end
                }
            }
        })
    end
end)

-- Cleanup props on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        for _, prop in pairs(craftingProps) do
            if DoesEntityExist(prop) then
                DeleteEntity(prop)
            end
        end
    end
end)
