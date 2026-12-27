local function addItem(src, item, amount, metadata)
    if GetResourceState('qb-inventory') == 'started' then
        exports['qb-inventory']:AddItem(src, item, amount, false, metadata, 'GiveStarterItems')
    end

    if GetResourceState('ps-inventory') == 'started' then
        exports['ps-inventory']:AddItem(src, item, amount, false, metadata, 'GiveStarterItems')
    end

    if GetResourceState('lj-inventory') == 'started' then
        exports['lj-inventory']:AddItem(src, item, amount, false, metadata, 'GiveStarterItems')
    end

    if GetResourceState('ox_inventory') == 'started' then
        exports.ox_inventory:AddItem(src, item, amount, metadata)
    end

    if GetResourceState('one_inventory') == 'started' then
        exports.one_inventory:AddItem(src, item, amount, metadata)
    end
end

RegisterNetEvent('cad-characters:server:initialised', function(src, isNew)
	if not isNew then return end
	for _, v in pairs(Config.StarterItems) do
        addItem(src, v.item, v.amount, v.metadata or v.info)
	end
end)