if GetResourceState('codem-inventory') ~= "started" then return end

local QBCore = exports['qb-core']:GetCoreObject()

function Additem(source, item, count, metadata)
    return  exports['codem-inventory']:AddItem(source, item, count, false, metadata)
end

function Removeitem(source, item, count, metadata, slot)
    if slot then
        return exports['codem-inventory']:RemoveItem(source, item, count, slot)
    end
    return exports['codem-inventory']:RemoveItem(source, item, count, false, metadata)
end

function GetItemSlots(source, item)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return {} end
    local slots = {}
    for _, itemData in pairs(Player.PlayerData.items) do
        if itemData and itemData.name == item then
            slots[#slots+1] = {
                slot = itemData.slot,
                metadata = itemData.info or itemData.metadata
            }
        end
    end
    return slots
end

QBCore.Functions.CreateUseableItem('rental_receipt', function(source, item)
    OpenDocument(source, item)
end)

QBCore.Functions.CreateUseableItem('rental_agreement', function(source, item)
    OpenDocument(source, item)
end)
