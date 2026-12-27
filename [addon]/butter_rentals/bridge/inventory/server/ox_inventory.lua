if (GetResourceState('ox_inventory') ~= "started") then return end

function Additem(source, item, count, metadata)
    return exports.ox_inventory:AddItem(source, item, count, metadata)
end

function Removeitem(source, item, count, metadata, slot)
    return exports.ox_inventory:RemoveItem(source, item, count, metadata, slot)
end

function GetItemSlots(source, item)
    return exports.ox_inventory:Search(source, 'slots', item)
end

exports('openDocument', function(event, item, inventory, slot)
    if event ~= 'usingItem' then return end
    local slotData = exports.ox_inventory:GetSlot(inventory.id, slot)
    local metadata = slotData.metadata
    if not metadata or next(metadata) == nil then
        return
    end
    local playerSource = inventory.id
    if item.name ==  Config.item.receipt then
        TriggerClientEvent('butter-rentals:client:openReceipt', playerSource, metadata)
    elseif item.name == Config.item.agreement then
        TriggerClientEvent('butter-rentals:client:openAgreement', playerSource, metadata)
    end
    return false
end)