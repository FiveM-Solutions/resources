local function doActionsOnInit()
    local coords = Config.PedHiddenCoords
    if GetResourceState('spawnmanager') == 'started' then
        exports.spawnmanager:spawnPlayer({
            x = coords.x,
            y = coords.y,
            z = coords.z,
            model = 'mp_m_freemode_01',
        })
    end
    CreateThread(function()
        while LocalPlayer.state.characters_menu do
            Wait(4)
            DisplayRadar(false)
        end
    end)
    -- Add your code here to do whatever you want when characters menu is initialised
end

local function doActionsOnDestroyed()
    -- Add your code here to do whatever you want when characters menu is closed
end

AddStateBagChangeHandler("characters_menu", ("player:%d"):format(GetPlayerServerId(cache.playerId)), function(_, _, value)
    if value then doActionsOnInit() else doActionsOnDestroyed() end
end)

--- On Spawn Trigger Functionality
--- @param data table { id: string, coords: vector4, isNew: boolean }
function OnSpawnTriggered(data)
    if GetResourceState('snipe-motel') == 'started' then
        if Config.StartingMotels and (data.id == 'motels') then
            Wait(1000)
            exports["snipe-motel"]:SpawnInsideApartment()
            Wait(1500)
        end
    end
end