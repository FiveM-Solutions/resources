local inventoryName = nil
if (GetResourceState('qb-inventory') == "started") then inventoryName = 'qb-inventory' end
if (GetResourceState('ps-inventory') == "started") then inventoryName = 'ps-inventory' end
if (GetResourceState('lj-inventory') == "started") then inventoryName = 'lj-inventory' end
if not inventoryName then return end

local QBCore = exports['qb-core']:GetCoreObject()


function Additem(source, item, count, metadata)
    return exports[inventoryName]:AddItem(source, item, count, false, metadata)
end

function Removeitem(source, item, count, metadata, slot)
    if slot then
        return exports[inventoryName]:RemoveItem(source, item, count, slot)
    end
    return exports[inventoryName]:RemoveItem(source, item, count, false, metadata)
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

-- Rental Agreement
QBCore.Functions.CreateUseableItem('rental_agreement', function(source, item)
    OpenDocument(source, item)
end)