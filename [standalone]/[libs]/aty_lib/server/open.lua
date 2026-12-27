while not modules or not next(modules) do
    Wait(100)
end

modules.GetPlayer = function(source)
    if Utils.Framework == "es_extended" then
        return Utils.FrameworkObject.GetPlayerFromId(source)
    elseif Utils.Framework == "qb-core" then
        return Utils.FrameworkObject.Functions.GetPlayer(source)
    end
end

---@param identifier string The players identifier
modules.GetPlayerFromIdentifier = function(identifier)
    if Utils.Framework == "es_extended" then
        return Utils.FrameworkObject.GetPlayerFromIdentifier(identifier)
    elseif Utils.Framework == "qb-core" then
        return Utils.FrameworkObject.Functions.GetPlayerByCitizenId(identifier)
    end
end

---@param charId string The players character id
modules.GetPlayerFromCharacterId = function(charId)
    if Utils.Framework == "es_extended" then
        return Utils.FrameworkObject.GetPlayerFromCharacterId(charId)
    elseif Utils.Framework == "qb-core" then
        return Utils.FrameworkObject.Functions.GetPlayerByCitizenId(charId)
    end
end

---@param source number The players server id
modules.GetIdentifier = function(source)
    if Utils.Framework == "es_extended" then
        local player = modules.GetPlayer(source)
        if not player then return nil end
        return player.identifier
    elseif Utils.Framework == "qb-core" then
        local player = modules.GetPlayer(source)
        if not player then return nil end
        return player.PlayerData.citizenid
    end
end

---@param source number The players server id
modules.GetPlayerNameBySource = function(source)
    if Utils.Framework == "es_extended" then
        local player = modules.GetPlayer(source)
        if not player then return nil end
        return player.getName()
    elseif Utils.Framework == "qb-core" then
        local player = modules.GetPlayer(source)
        if not player then return nil end
        return player.PlayerData.charinfo.firstname .. " " .. player.PlayerData.charinfo.lastname
    else
        return GetPlayerName(source)
    end
end

-- Data Functions
RegisterStashData = {
    ["ox_inventory"] = function(id, label, slots, weight, owner)
        return exports.ox_inventory:RegisterStash(id, label, slots, weight, owner)
    end,
    ["qs-inventory"] = function(id, slots, weight)
        return exports['qs-inventory']:RegisterStash(id, slots, weight)
    end,
}

RegisterNetEvent("aty_lib:server:OpenStash", function(id, options)
    local src = source
    if Utils.InventoryName == "qb-inventory" or Utils.InventoryName == "ps-inventory" then
        local data = { label = id, maxweight = options.weight, slots = options.slots }
        exports[Utils.InventoryName]:OpenInventory(src, id, data)
    end
end)

AddItemData = {
    ["esx_inventoryhud"] = function(source, item, count)
        local xPlayer = Utils.FrameworkObject.GetPlayerFromId(source)
        return xPlayer.addInventoryItem(item, count)
    end,
    ["qb-inventory"] = function(source, item, count, metadata, slot)
        return exports["qb-inventory"]:AddItem(source, item, count, slot, metadata)
    end,
    ["gfx-inventory"] = function(source, item, count, metadata, slot)
        return exports["gfx-inventory"]:AddItem(source, "inventory", item, count)
    end,
    ["ox_inventory"] = function(source, item, count, metadata, slot)
        local success, response = exports["ox_inventory"]:AddItem(tonumber(source), item, count, metadata, slot)
        if not success then
            print(("^1[aty_lib] ox_inventory AddItem failed: %s^7"):format(response))
        end
        return success, response
    end,
    ["codem-inventory"] = function(source, item, count, metadata, slot)
        return exports["codem-inventory"]:AddItem(source, item, count, slot, metadata)
    end,
    ["qs-inventory"] = function(source, item, count, metadata, slot)
        return exports["qs-inventory"]:AddItem(source, item, count, slot, metadata)
    end,
    ["ps-inventory"] = function(source, item, count, metadata, slot)
        return exports["ps-inventory"]:AddItem(source, item, count, slot, metadata)
    end,
    ["tgiann-inventory"] = function(source, item, count, metadata, slot)
        return exports["tgiann-inventory"]:AddItem(source, item, count, slot, metadata)
    end,
    ["origen_inventory"] = function(source, item, count, metadata, slot)
        return exports["origen_inventory"]:addItem(source, item, count, slot, metadata)
    end,
}

GetItemCountData = {
    ["esx_inventoryhud"] = function(source, item)
        local xPlayer = Utils.FrameworkObject.GetPlayerFromId(source)
        return xPlayer.getInventoryItem(item).count
    end,
    ["qb-inventory"] = function(source, item)
        return exports["qb-inventory"]:GetItemCount(source, item)
    end,
    ["gfx-inventory"] = function(source, item)
        local item = exports["gfx-inventory"]:GetItemByName(source, "inventory", item)
        return item and item.count or 0
    end,
    ["ox_inventory"] = function(source, item)
        return exports["ox_inventory"]:GetItemCount(source, item)
    end,
    ["codem-inventory"] = function(source, item)
        return exports["codem-inventory"]:GetItemsTotalAmount(source, item)
    end,
    ["qs-inventory"] = function(source, item)
        return exports["qs-inventory"]:GetItemTotalAmount(source, item)
    end,
    ["ps-inventory"] = function(source, item)
        return exports["ps-inventory"]:GetItemByName(source, item).amount
    end,
    ["tgiann-inventory"] = function(source, item)
        return exports["tgiann-inventory"]:GetItemCount(source, item)
    end,
    ["origen_inventory"] = function(source, item)
        return exports["origen_inventory"]:getItemCount(source, item)
    end,
}

GetItemData = {
    ["esx_inventoryhud"] = function(source, item)
        local xPlayer = Utils.FrameworkObject.GetPlayerFromId(source)
        return xPlayer.getInventoryItem(item)
    end,
    ["qb-inventory"] = function(source, item)
        return exports["qb-inventory"]:GetItemByName(source, item)
    end,
    ["gfx-inventory"] = function(source, item)
        return exports["gfx-inventory"]:GetItemByName(source, "inventory", item)
    end,
    ["ox_inventory"] = function(source, item)
        return exports["ox_inventory"]:GetSlotWithItem(source, item)
    end,
    ["codem-inventory"] = function(source, item)
        return exports["codem-inventory"]:GetItemByName(source, item)
    end,
    ["tgiann-inventory"] = function(source, item)
        return exports["tgiann-inventory"]:GetItemByName(source, item)
    end,
}

RemoveItemData = {
    ["esx_inventoryhud"] = function(source, item, count)
        local xPlayer = Utils.FrameworkObject.GetPlayerFromId(source)
        return xPlayer.removeInventoryItem(item, count)
    end,
    ["qb-inventory"] = function(source, item, count, metadata, slot)
        return exports["qb-inventory"]:RemoveItem(source, item, count, slot, metadata)
    end,
    ["gfx-inventory"] = function(source, item, count, metadata, slot)
        return exports["gfx-inventory"]:RemoveItem(source, "inventory", item, count)
    end,
    ["ox_inventory"] = function(source, item, count, metadata, slot)
        return exports["ox_inventory"]:RemoveItem(source, item, count, metadata, slot)
    end,
    ["codem-inventory"] = function(source, item, count, metadata, slot)
        return exports["codem-inventory"]:RemoveItem(source, item, count, slot, metadata)
    end,
    ["qs-inventory"] = function(source, item, count, metadata, slot)
        return exports["qs-inventory"]:RemoveItem(source, item, count, slot, metadata)
    end,
    ["ps-inventory"] = function(source, item, count, metadata, slot)
        return exports["ps-inventory"]:RemoveItem(source, item, count, slot, metadata)
    end,
    ["tgiann-inventory"] = function(source, item, count, metadata, slot)
        return exports["tgiann-inventory"]:RemoveItem(source, item, count, slot, metadata)
    end,
    ["origen_inventory"] = function(source, item, count, metadata, slot)
        return exports["origen_inventory"]:removeItem(source, item, count, slot, metadata)
    end,
}

GetInventoryData = {
    ["esx_inventoryhud"] = function(source)
        local xPlayer = Utils.FrameworkObject.GetPlayerFromId(source)
        return xPlayer.getInventory()
    end,
    ["qb-inventory"] = function(source)
        local player = modules.GetPlayer(source)
        return player.PlayerData.items
    end,
    ["gfx-inventory"] = function(source)
        return exports["gfx-inventory"]:GetInventory(source, "inventory")
    end,
    ["ox_inventory"] = function(source)
        return exports["ox_inventory"]:GetInventoryItems(source)
    end,
    ["codem-inventory"] = function(source)
        local identifier = type(source) == "string" and source or nil
        return exports["codem-inventory"]:GetInventory(identifier, source)
    end,
    ["qs-inventory"] = function(source)
        return exports["qs-inventory"]:GetInventory(source)
    end,
    ["ps-inventory"] = function(source)
        local identifier = modules.GetIdentifier(source)
        return exports["ps-inventory"]:LoadInventory(source, identifier)
    end,
    ["tgiann-inventory"] = function(source)
        return exports["tgiann-inventory"]:GetPlayerItems(source)
    end,
    ["origen_inventory"] = function(source)
        return exports["origen_inventory"]:getItems(source)
    end
}

HasItemData = {
    ["esx_inventoryhud"] = function(source, item, count)
        local xPlayer = Utils.FrameworkObject.GetPlayerFromId(source)
        return xPlayer.getInventoryItem(item).count >= count
    end,
    ["qb-inventory"] = function(source, item, count)
        return exports["qb-inventory"]:HasItem(source, item, count)
    end,
    ["gfx-inventory"] = function(source, item, count)
        local item = exports["gfx-inventory"]:GetItemByName(source, "inventory", item)
        return item and item.count >= count or false
    end,
    ["ox_inventory"] = function(source, item, count)
        return exports["ox_inventory"]:GetItemCount(source, item) >= count
    end,
    ["codem-inventory"] = function(source, item, count)
        return exports["codem-inventory"]:HasItem(source, item, count)
    end,
    ["qs-inventory"] = function(source, item, count)
        return exports["qs-inventory"]:GetItemTotalAmount(source, item) >= count
    end,
    ["ps-inventory"] = function(source, item, count)
        return exports["ps-inventory"]:GetItemByName(source, item).amount >= count
    end,
    ["tgiann-inventory"] = function(source, item, count)
        return exports["tgiann-inventory"]:HasItem(source, item, count)
    end,
    ["origen_inventory"] = function(source, item, count)
        return exports["origen_inventory"]:getItemCount(source, item) >= count
    end
}

SetMetadataData = {
    ["qb-inventory"] = function(source, item, metadata, slot)
        return exports["qb-inventory"]:SetItemData(source, item, "info", metadata)
    end,
    ["ox_inventory"] = function(source, item, metadata, slot)
        if not slot then
            print("^1[aty_lib] SetItemMetadata failed: slot is nil for item " .. tostring(item) .. "^7")
            return false
        end
        return exports["ox_inventory"]:SetMetadata(tonumber(source), slot, metadata)
    end,
    ["codem-inventory"] = function(source, item, metadata, slot)
        return exports["codem-inventory"]:SetItemBySlot(source, slot, metadata)
    end,
    ["qs-inventory"] = function(source, item, metadata, slot)
        return exports["qs-inventory"]:SetMetaData(source, slot, metadata)
    end,
    ["tgiann-inventory"] = function(source, item, metadata, slot)
        return exports["tgiann-inventory"]:UpdateItemMetadata(source, item, slot, metadata)
    end,
}

GetMoneyData = {
    ["es_extended"] = function(source, moneyType)
        local xPlayer = Utils.FrameworkObject.GetPlayerFromId(source)

        if moneyType == "cash" then moneyType = "money" end
        if not moneyType then moneyType = "money" end

        return moneyType == "bank" and xPlayer.getAccount("bank").money or xPlayer.getMoney()
    end,
    ["qb-core"] = function(source, moneyType)
        local player = modules.GetPlayer(source)

        if moneyType == "money" then moneyType = "cash" end
        if not moneyType then moneyType = "cash" end

        return player.PlayerData.money[moneyType]
    end
}

AddMoneyData = {
    ["es_extended"] = function(source, amount, type)
        local xPlayer = Utils.FrameworkObject.GetPlayerFromId(source)

        if type == "cash" then type = "money" end
        if not type then type = "money" end

        if type == "money" then
            xPlayer.addMoney(amount)
        elseif type == "bank" then
            xPlayer.addAccountMoney("bank", amount)
        end
    end,
    ["qb-core"] = function(source, amount, type)
        local player = modules.GetPlayer(source)

        if type == "money" then type = "cash" end
        if not type then type = "cash" end

        player.Functions.AddMoney(type, amount)
    end
}

RemoveMoneyData = {
    ["es_extended"] = function(source, amount, type)
        local xPlayer = Utils.FrameworkObject.GetPlayerFromId(source)

        if type == "cash" then type = "money" end
        if not type then type = "money" end

        if type == "money" then
            xPlayer.removeMoney(amount)
        elseif type == "bank" then
            xPlayer.removeAccountMoney("bank", amount)
        end
    end,
    ["qb-core"] = function(source, amount, type)
        local player = modules.GetPlayer(source)

        if type == "money" then type = "cash" end
        if not type then type = "cash" end

        player.Functions.RemoveMoney(type, amount)
    end
}

HasMoneyData = {
    ["es_extended"] = function(source, amount, type)
        local xPlayer = Utils.FrameworkObject.GetPlayerFromId(source)

        if type == "cash" then type = "money" end
        if not type then type = "money" end

        if type == "money" then
            return xPlayer.getMoney() >= amount
        elseif type == "bank" then
            return xPlayer.getAccount("bank").money >= amount
        end
    end,
    ["qb-core"] = function(source, amount, type)
        local player = modules.GetPlayer(source)

        if type == "money" then type = "cash" end
        if not type then type = "cash" end

        return player.PlayerData.money[type] >= amount
    end
}

-- Both of these read Utils.InventoryName. They used to read Utils.Inventory, which is
-- not a field the bridge ever sets, so every branch was dead: GetStashItems always
-- returned {} and ClearStash silently did nothing.
exports("GetStashItems", function(stashId)
    local items = {}
    if Utils.InventoryName == "ox_inventory" then
        local inv = exports.ox_inventory:GetInventoryItems(stashId)
        if inv then
            for k, v in pairs(inv) do
                table.insert(items, v)
            end
        end
    elseif Utils.InventoryName == "qs-inventory" then
        items = exports['qs-inventory']:GetStashItems(stashId) or {}
    elseif Utils.InventoryName == "codem-inventory" then
        items = exports['codem-inventory']:GetStashItems(stashId) or {}
    elseif Utils.InventoryName == "qb-inventory" then
        -- This usually requires DB fetch or qb-inventory get stash
        -- As a fallback we return empty
    end
    return items
end)

exports("ClearStash", function(stashId)
    if Utils.InventoryName == "ox_inventory" then
        exports.ox_inventory:ClearInventory('stash', stashId)
    elseif Utils.InventoryName == "qs-inventory" then
        exports['qs-inventory']:ClearStash(stashId)
    elseif Utils.InventoryName == "codem-inventory" or Utils.InventoryName == "qb-inventory" then
        -- No clear export on either, so go through the DB. Routed via ExecuteSqlAsync
        -- because the MySQL global only exists on mysql-async servers.
        modules.ExecuteSqlAsync('DELETE FROM stashitems WHERE stash = ?', { stashId })
    end
end)
