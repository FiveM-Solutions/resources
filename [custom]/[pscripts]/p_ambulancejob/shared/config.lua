Config = {}

while not locale do Citizen.Wait(0) end

-- IMPORTANT INFORMATION !!!
-- Read our documentation to understand how to setup script properly: https://piotreq-scripts.gitbook.io/piotreq-scripts/assets-and-guides/ambulance-job-v2
-- For easily setup, you can use command /setup [type] from our p_bridge :) it will copy coords into your clipboard
-- Remember to configure p_bridge first!

---@param Config.Hospital string [default hospital, must be the same as in Config.Hospitals below]
--- You can also set it to false to use all or table {'gabz_hospital', 'prompts_hospital'} to use multiple hospitals
--- Supported maps: kiiya_hospital, kiiya_emt_hospital, fm_hospital, wxmaps_hospital, prompts_hospital, nteam_hospital, gabz_hospital, hane_hospital, fiv3devs_hospital, diables_hospital, ajaxon_hospital
Config.Hospital = 'kiiya_hospital'

Citizen.CreateThread(function()
    if type(Config.Hospital) == 'string' then
        local hospitalFile = lib.load(('hospitals.%s'):format(Config.Hospital))
        if not hospitalFile then return end

        Config.Hospitals = hospitalFile.Hospital
        Config.TV.points = hospitalFile.TV
        Config.CheckIn.points = hospitalFile.CheckIn
        Config.CheckIn.beds = hospitalFile.CheckInBeds
        Config.Insurance.points = hospitalFile.Insurances
        Config.Shops = hospitalFile.Shops
        Config.Garages = hospitalFile.Garages
        Config.Elevators.points = hospitalFile.Elevators
    elseif type(Config.Hospital) == 'table' then
        for k, v in pairs(Config.Hospital) do
            local hospitalFile = lib.load(('hospitals.%s'):format(v))
            if hospitalFile then
                lib.table.merge(Config.Hospitals, hospitalFile.Hospital)
                lib.table.merge(Config.TV.points, hospitalFile.TV)
                lib.table.merge(Config.CheckIn.points, hospitalFile.CheckIn)
                lib.table.merge(Config.CheckIn.beds, hospitalFile.CheckInBeds)
                lib.table.merge(Config.Insurance.points, hospitalFile.Insurances)
                lib.table.merge(Config.Shops, hospitalFile.Shops)
                lib.table.merge(Config.Garages, hospitalFile.Garages)
                lib.table.merge(Config.Elevators.points, hospitalFile.Elevators)
            end
        end
    else
        for k, v in pairs({'kiiya_hospital', 'fm_hospital', 'wxmaps_hospital', 'prompts_hospital', 'nteam_hospital', 'gabz_hospital', 'hane_hospital', 'fiv3devs_hospital', 'diables_hospital', 'ajaxon_hospital'}) do
            local hospitalFile = lib.load(('hospitals.%s'):format(v))
            if hospitalFile then
                lib.table.merge(Config.Hospitals, hospitalFile.Hospital)
                lib.table.merge(Config.TV.points, hospitalFile.TV)
                lib.table.merge(Config.CheckIn.points, hospitalFile.CheckIn)
                lib.table.merge(Config.CheckIn.beds, hospitalFile.CheckInBeds)
                lib.table.merge(Config.Insurance.points, hospitalFile.Insurances)
                lib.table.merge(Config.Shops, hospitalFile.Shops)
                lib.table.merge(Config.Garages, hospitalFile.Garages)
                lib.table.merge(Config.Elevators.points, hospitalFile.Elevators)
            end
        end
    end
end)

---@class Config.Hospitals: table<string, Hospital>
---@class Hospital
---@field jobs table<string> [which jobs are allowed to use this hospital]
---@field blip table {enabled: boolean, sprite: number, scale?: number, color: number, name: string} [blip settings]
---@field duty table {coords: vec4 [coords of duty point], ped?: string [ped model, remove to disable ped], anim?: table {dict: string [animation dictionary], clip: string [animation clip], flag?: number [animation flag, default 1]}, prop?: table {model: string [prop model], bone: number [bone index], coords: vec3 [prop position], rot: vec3 [prop rotation]}} [duty point settings]
-- Blip Reference: https://docs.fivem.net/docs/game-references/blips/
Config.Hospitals = {} -- will be filled in thread above

Config.Shops = {} -- will be filled in thread above
Config.Garages = {} -- will be filled in thread above

---@class Config.Alerts
---@field enabled boolean [enable alerts feature?]
---@field jobs table<string> [which jobs are allowed to see alerts]
---@field menuKey string | false [key to open alerts menu, false = none key]
---@field menuCommand string | false [command to open alerts menu, false = none command]
---@field autoResolveAlert boolean [should alerts auto resolve when player get medical assistance?]
Config.Alerts = {
    enabled = true,
    jobs = {'ambulance'},
    menuKey = 'F5',
    menuCommand = 'emsDispatch',
    autoResolveAlert = true
}

---@class Config.ShopSociety
---@field enabled boolean [second option on job restricted shops: order supplies on the account of your job]
---@field minGrade number [lowest job grade that can spend the account's money]
---@field maxAmount number [highest amount of one item in one order]
Config.ShopSociety = {
    enabled = true,
    minGrade = 2,
    maxAmount = 50,
}

---@class Config.Callouts
---@field enabled boolean [NPC patients when there was no real call for a while]
---@field idleMinutes number [minutes without a real call before one appears]
---@field expireMinutes number [the patient is gone after that]
---@field minMedics number [at least that many medics on duty]
---@field maxMedics number | false [no NPC calls when more medics are on duty, false = no limit]
---@field reward table {account: string, player: {min, max} | false, society: {min, max} | false}
---@field onStart function(data) | nil [server side, data = {coords, message, code}: send the call to your own dispatch / MDT here]
---@field models table<string> [ped models]
---@field scenarios table [message = text of the call, anim, duration in ms, item = needed item or nil, removeItem = false keeps it, skill = ox_lib skill check or nil]
---@field locations table<vec4>
-- /callout [location number] starts one right away (ace: command.callout)
Config.Callouts = {
    enabled = true,
    idleMinutes = 15,
    expireMinutes = 15,
    minMedics = 1,
    maxMedics = false,
    reward = {account = 'bank', player = {150, 300}, society = {200, 400}},
    onStart = nil,
    models = {'a_m_y_business_01', 'a_f_y_tourist_01', 'a_m_m_skater_01', 'a_f_m_bevhills_01', 'a_m_o_genstreet_01', 'a_f_y_fitness_01'},
    scenarios = {
        {
            message = 'Person collapsed on the street, not responding',
            anim = {dict = 'dead', clip = 'dead_e'},
            duration = 12000,
            skill = {'easy', 'easy', 'medium'},
        },
        {
            message = 'Someone fell and is bleeding from the arm',
            anim = {dict = 'dead', clip = 'dead_a'},
            duration = 9000,
            item = 'bandage',
            skill = {'easy', 'easy'},
        },
        {
            message = 'Person hit by a car, the leg looks broken',
            anim = {dict = 'dead', clip = 'dead_d'},
            duration = 14000,
            item = 'splint',
            skill = {'easy', 'medium'},
        },
    },
    locations = {
        vec4(195.2, -933.8, 30.7, 140.0), -- Legion Square
        vec4(-1223.6, -1491.3, 4.4, 30.0), -- Vespucci Beach
        vec4(-1850.1, -1231.5, 13.0, 320.0), -- Del Perro Pier
        vec4(107.0, -1942.1, 20.8, 50.0), -- Grove Street
        vec4(300.2, 200.4, 104.4, 160.0), -- Vinewood
        vec4(-1037.7, -2738.0, 20.2, 330.0), -- airport
        vec4(1961.3, 3749.5, 32.3, 300.0), -- Sandy Shores
        vec4(-116.0, 6455.0, 31.5, 135.0), -- Paleto Bay
    },
}

---@class Config.TV
---@field enabled boolean [enable tv feature?]
---@field points table<string, table<string, TVPoint>> [list of tv points, string is unique name of hospital!]

---@class TVPoint
---@field coords vec3 [coords of tv, they should be at least 20.0 units away from other tv points in same hospital to avoid texture issues]
---@field rot vec3 [rotation of tv]
Config.TV = {
    enabled = true,
    points = {} -- will be filled in thread above
}

---@class Config.CheckIn
---@field enabled boolean [enable check-in feature?]
---@field canPayForOther boolean [can player pay for another players check-in? as option on target if close to checkin and dead]
---@field moneyIntoSociety boolean [should money from check-in go into society account?]
---@field recoverStatus table {enabled: boolean, hunger: number, thirst: number, getStatus: function, setStatus: function} [recover hunger/thirst up to a minimum value on check-in]
---@field points table<string, CheckInPoint> [list of check-in points, string is unique name!]
---@field beds table<string, vec4[]> [list of beds for each check-in point, string must be the same as in points!]

---@class CheckInPoint
---@field label string [display name of check-in point]
---@field coords vec4 [coords of point]
---@field ped string [ped model at point]
---@field duration number [time in ms for check-in progress]
---@field maxDutyMedics number | false [maximum medics on duty to enable check-in, false = can always use]
---@field price table<string, number> | false [price for check-in in different accounts, false = no payment]
Config.CheckIn = {
    enabled = true,
    canPayForOther = true,
    useTextUI = false, -- use textui instead of target for check-in?
    useClosestHospital = false, -- skip hospital selection menu and auto-pick the closest hospital?
    moneyIntoSociety = true, -- should money from check-in go into society account?
    recoverStatus = {
        enabled = false, -- recover hunger/thirst on check-in? [only raises them up to the values below, never lowers if player already has more]
        hunger = 35, -- 0-100, hunger will be raised to at least this value
        thirst = 35, -- 0-100, thirst will be raised to at least this value
        getStatus = function() -- client-side | must return current hunger and thirst as numbers between 0 and 100
            local hunger, thirst = 100.0, 100.0
            if GetResourceState('esx_status') == 'started' then
                TriggerEvent('esx_status:getStatus', 'hunger', function(status) hunger = status.val / 10000 end)
                TriggerEvent('esx_status:getStatus', 'thirst', function(status) thirst = status.val / 10000 end)
            elseif GetResourceState('qbx_core') == 'started' then
                local metadata = exports.qbx_core:GetPlayerData()?.metadata
                if metadata then
                    hunger = metadata.hunger or hunger
                    thirst = metadata.thirst or thirst
                end
            elseif GetResourceState('qb-core') == 'started' then
                local metadata = exports['qb-core']:GetPlayerData()?.metadata
                if metadata then
                    hunger = metadata.hunger or hunger
                    thirst = metadata.thirst or thirst
                end
            end
            return hunger, thirst
        end,
        setStatus = function(hunger, thirst) -- client-side | hunger and thirst are numbers between 0 and 100
            if GetResourceState('esx_status') == 'started' then
                TriggerEvent('esx_status:set', 'hunger', math.floor(hunger * 10000))
                TriggerEvent('esx_status:set', 'thirst', math.floor(thirst * 10000))
            else
                TriggerServerEvent('p_ambulancejob/server/checkIn/recoverStatus', hunger, thirst)
            end
        end,
    },
    camera = {
        enabled = true, -- enable script camera when checking in?
        offset = vec3(-1.5, 1.25, -0.65), -- offset from player coords [left/right, forward/back, up/down]
    },
    AiMedic = {
        enabled = false, -- enable AI medic? [will use ai medic instead of respawn menu]
        model = 's_m_m_paramedic_01', -- ped model of AI medic
        vehModel = 'ambulance', -- vehicle model of AI medic
        maxMedics = 2, -- if there is more than 2 real medics on duty, ai medic will doesnt work
    },
    onStart = function(hospitalName, spawnType) -- spawnType can be 'respawn' or 'check-in' [respawn means player used E on death]
        -- this code inside will execute when player start check-in
        return true
    end,
    onFinish = function(hospitalName, isRespawn) -- isRespawn = true/false
        -- this code inside will execute when player finish check-in
        local offset = GetOffsetFromEntityInWorldCoords(cache.ped, 0.1, 1.5, 0.0)
        if hospitalName == 'fm_hospital' then
            offset = GetOffsetFromEntityInWorldCoords(cache.ped, 0.35, 0.0, 0.1)
        end
        SetEntityCoordsNoOffset(cache.ped, offset.x, offset.y, offset.z, true, true, true)
    end,
    points = {}, -- will be filled in thread above
    beds = {} -- will be filled in thread above
}

Citizen.CreateThread(function()
    -- fix for fm hospital camera issue
    if (type(Config.Hospital) == 'string' and Config.Hospital == 'fm_hospital') or (type(Config.Hospital) == 'table' and lib.table.contains(Config.Hospital, 'fm_hospital')) then
        Config.CheckIn.camera.offset = vec3(1.5, 1.25, -0.65) -- you can change offset
    end
end)

---@class Config.Insurance
---@field enabled boolean [enable insurance feature?]
---@field moneyIntoSociety boolean [should money from insurance go into society account?]
Config.Insurance = {
    enabled = true,
    moneyIntoSociety = true,
    options = {
        -- list of insurance policies
        -- each policy must have unique name!
        ['basic'] = {
            label = 'Basic Insurance',
            price = 1000, -- price to buy this insurance
            duration = 7 * 24 * 60 * 60, -- duration of insurance in seconds [7 days]
        },
        ['premium'] = {
            label = 'Premium Insurance',
            price = 4000,
            duration = 30 * 24 * 60 * 60, -- 30 days
        }
    },
    points = {} -- will be filled in thread above
}

---@class Config.MedicBag
---@field enabled boolean [enable medic bag feature?]
---@field prop table {model: string [prop model], coords: vector3 [prop position], rot: vector3 [prop rotation]}
---@field anims table {putdown: table {dict: string [animation dictionary], clip: string [animation clip], flag?: number [animation flag, default 1]}, pickup: table {dict: string [animation dictionary], clip: string [animation clip], flag?: number [animation flag, default 1]}} [animations for putting down and picking up medic bag]
---@field items table<string, boolean> [list of items that can be used from medic bag]
Config.MedicBag = {
    enabled = true,
    prop = {
        model = 'xm_prop_x17_bag_med_01a',
        coords = vector3(0.35, 0.0, 0.01),
        rot = vector3(0.0, 270.0, -120.0)
    },
    anims = {
        putdown = {dict = 'pickup_object', clip = 'pickup_low', flag = 1},
        pickup = {dict = 'pickup_object', clip = 'pickup_low', flag = 1}
    },
    items = {
        ['medicbag'] = { -- THIS MUST BE ITEM NAME
            ['bandage'] = true,
            ['icepack'] = true,
            ['defibrilator'] = true,
            ['ointment'] = true,
            ['disinfectant'] = true,
            ['splint'] = true,
            ['suture_kit'] = true,
            ['morphine'] = true,
            ['medical_kit'] = true,
            ['advanced_medical_kit'] = true,
            ['blood_bag_250'] = true,
            ['blood_bag_500'] = true,
            ['painkillers'] = true,
            ['gauze'] = true,
            ['adrenaline'] = true,
            ['cyclonamine'] = true,
            ['tourniquet'] = true,
            ['antipyretics'] = true,
        },
        ['medicbag_small'] = { -- THIS MUST BE ITEM NAME, THIS ITEM DOESNT EXIST BY DEFAULT, ITS EXAMPLE OF USAGE!
            ['bandage'] = true,
            ['icepack'] = true,
            ['ointment'] = true,
            ['disinfectant'] = true,
            ['splint'] = true,
            ['morphine'] = true,
            ['medical_kit'] = true,
        }
    }
}

---@class Config.Death
---@field forceDeathAfterHeadshot boolean [should player automatically go to death state after headshot instead of bleeding stage?]
---@field forceDeathAfterFall boolean [should player automatically go to death state after fall damage die instead of bleeding stage?]
---@field downedHealth number|false [a player still alive at or under this health is put into the bleeding stage, false = disable]
---@field spawnDeadAboveGround boolean [should player spawn above ground when dead/bleeding, good for avoiding bugs with underground spawns]
---@field spawnFullHealthIfAlive boolean [should player spawn when join with full health if is alive?, good for avoiding bugs with low health on join]
---@field targetRevive table {enabled: boolean [enable target revive feature?], onStart: function [function that will be executed when player starts reviving someone]}
---@field preventDeath function [function that will be executed before executing death logic, if it returns true, death logic will be skipped]
---@field useEnviMedic boolean [use envi-medic integration?]
---@field animals table {enabled: boolean [enable animal death animations?], anims: table<string, {dict: string [animation dictionary], clip: string [animation clip], flag?: number [animation flag, default 1]}>} [list of animal models with their death animations]
---@field commands table<string, {enabled: boolean [enable/disable this command?], names: string[] [command names], restricted: string[] [who can use this command]}[]> [list of kill commands]
---@field enabledKeys table<number> [enabled keys while player is dead/bleeding/recovering]
---@field stages table<string, any>
---@field onInit function [will be executed when this status is initialized]
---@field time number [time in seconds for death screen]
---@field anim table [animation data]
---@field enabled boolean [is stage enabled?]
---@field movement boolean [is player movement enabled? crawling on bleeding state]
---@field anims table[] [list of animations for this stage, script will choose one random]
---@field weapons table<string, {label: string [display name of weapon], bleedOutTime: number [different death screen time for each weapon]]}>
Config.Death = {
    forceDeathAfterHeadshot = true,
    forceDeathAfterFall = false,
    -- the HUD shows an empty health bar at 100, but a ped can stay alive below it; a player
    -- still alive at or under this value is put into the bleeding stage [false = disable]
    downedHealth = 100,
    spawnDeadAboveGround = false, 
    spawnFullHealthIfAlive = false,
    targetRevive = {
        enabled = false,
        allowedDeathStage = {
            ['bleeding'] = true,
            -- ['death'] = true,
        },
        reviveHealth = 200,
        onStart = function(targetId)
            local animDict = lib.requestAnimDict('amb@medic@standing@tendtodead@idle_a')
            TaskPlayAnim(cache.ped, animDict, 'idle_a', 8.0, -8.0, -1, 1, 0, false, false, false)
            local result = lib.skillCheck({'easy', 'easy', {areaSize = 60, speedMultiplier = 2}, 'hard'}, {'w', 'a', 's', 'd'})
            if result then
                if Bridge.Progress.StartCircle({
                    duration = 25000,
                    label = locale('reviving_player'),
                    position = 'center',
                    useWhileDead = true,
                    canCancel = true
                }) then
                    TriggerServerEvent('p_ambulancejob/server/death/targetRevive', targetId)
                end
            end
            RemoveAnimDict(animDict)
            ClearPedTasks(cache.ped)
        end
    },
    preventDeath = function() -- script will not execute death function if this function returns true
        if GetResourceState('ws_ffa_v2') == 'started' then
            return exports["ws_ffa-v2"]:isInZone()
        end

        if LocalPlayer.state.inPvpArena then
            return true
        end

        return false
    end,
    useEnviMedic = false,
    -- support animal death animations? [if is enabled and player is using animal model, script will play death animation for that animal and skip bleeding/recovering]
    animals = {
        enabled = true,
        anims = {
            [`A_C_Rottweiler`] = {dict = 'creatures@rottweiler@move', clip = 'dead_left', flag = 1},
            [`A_C_Cat_01`] = {dict = 'creatures@cat@move', clip = 'dead_left', flag = 1},
            [`A_C_Pug`] = {dict = 'creatures@pug@move', clip = 'dead_left', flag = 1},
            [`A_C_Chop`] = {dict = 'creatures@rottweiler@move', clip = 'dead_left', flag = 1},
            [`A_C_Husky`] = {dict = 'creatures@rottweiler@move', clip = 'dead_left', flag = 1},
            [`A_C_Boar`] = {dict = 'creatures@boar@move', clip = 'dead_right', flag = 1},
            [`A_C_Cow`] = {dict = 'creatures@cow@move', clip = 'dead_left', flag = 1},
            [`A_C_Deer`] = {dict = 'creatures@deer@move', clip = 'dead_left', flag = 1},
            [`A_C_MtLion`] = {dict = 'creatures@coyote@move', clip = 'dead_left', flag = 1},
            [`A_C_Rabbit_01`] = {dict = 'creatures@rabbit@move', clip = 'dead_left', flag = 1},
            [`A_C_Shepherd`] = {dict = 'creatures@rottweiler@move', clip = 'dead_left', flag = 1},
            [`A_C_Westy`] = {dict = 'creatures@pug@move', clip = 'dead_left', flag = 1},
        }
    },
    commands = {
        ['kill'] = {
            enabled = true, -- enable/disable this command
            names = {'kill', 'slay'}, -- command names
            restricted = {'group.best', 'group.owner', 'group.admin'}, -- who can use this command
            canUse = function(playerId, targetId)
                -- custom logic to check if player can use this command on target
                return true
            end
        },
        ['killall'] = {
            enabled = false, -- enable/disable this command
            names = {'killall'}, -- command names
            restricted = {'group.god', 'group.best', 'group.owner', 'group.admin'}, -- who can use this command
            canUse = function(playerId, targetId)
                -- custom logic to check if player can use this command on target
                return true
            end
        },
        ['killradius'] = {
            enabled = false,
            names = {'killradius', 'slayradius'}, -- command names
            restricted = {'group.god', 'group.best', 'group.owner', 'group.admin'}, -- who can use
            canUse = function(playerId, targetId)
                -- custom logic to check if player can use this command on target
                return true
            end
        },
        ['revive'] = {
            enabled = true, -- enable/disable this command
            names = {'revive', 'rev'}, -- command names
            restricted = {'group.best', 'group.owner', 'group.admin'}, -- who can use this command
            canUse = function(playerId, targetId)
                -- custom logic to check if player can use this command on target
                return true
            end,
            canUseEvent = function(invokingResource)
                return true
            end,
            serverFunction = function(playerId, targetId)
                if GetResourceState('qbx_smallresources') == 'started' then
                    exports['qbx_smallresources']:SetHunger(targetId, 100)
                    exports['qbx_smallresources']:SetThirst(targetId, 100)
                    Player(targetId).state:set("stress", 0, true)
                end

                if GetResourceState('jg-stress-addon') == 'started' then
                    Player(targetId).state:set('stress', 0, true) -- jg-stress-addon
                end

                if GetResourceState('jim-consumables') == 'started' then
                    local player = Bridge.Framework.getPlayerById(targetId)
                    player.Functions.SetMetaData('hunger', 100.0)
                    player.Functions.SetMetaData('thirst', 100.0)
                    player.Functions.SetMetaData('stress', 0.0)
                    TriggerClientEvent("hud:client:UpdateNeeds", targetId, 100.0, 100.0)
                    TriggerClientEvent('hud:client:UpdateStress', targetId, 0.0)
                end

                if GetResourceState('pickle_consumables') == 'started' and GetResourceState('qb-core') == 'started' then
                    local player = Bridge.Framework.getPlayerById(targetId)
                    player.Functions.SetMetaData('hunger', 100.0)
                    player.Functions.SetMetaData('thirst', 100.0)
                    player.Functions.SetMetaData('stress', 0.0)
                    TriggerClientEvent('hud:client:UpdateNeeds', source, 100.0, 100.0)
                    TriggerClientEvent('hud:client:UpdateStress', source, 0.0)
                end
            end,
            clientFunction = function()
                if GetResourceState('qb-smallresources') == 'started' then
                    TriggerServerEvent('consumables:server:addHunger', 100)
                    TriggerServerEvent('consumables:server:addThirst', 100)
                    TriggerServerEvent('hud:server:RelieveStress', 100)
                end

                if GetResourceState('esx_status') == 'started' then
                    TriggerEvent('esx_status:set', 'hunger', 1000000)
                    TriggerEvent('esx_status:set', 'thirst', 1000000)
                    TriggerEvent('esx_status:set', 'stress', 0) -- for stress system in esx status :)
                end

                if GetResourceState('rcore_drunk') == 'started' then
                    exports['rcore_drunk']:SetPlayerDrunkPercentage(0.0)
                end

                if GetResourceState('es_extended') == 'started' then
                    local ESX = exports['es_extended']:getSharedObject()
                    ESX.SetPlayerData('dead', false)
                    TriggerEvent('esx:onPlayerSpawn')
                    LocalPlayer.state:set('canUseWeapons', true, false)
                end
            end
        },
        ['reviveall'] = {
            enabled = true, -- enable/disable this command
            names = {'reviveall', 'revall'}, -- command names
            restricted = {'group.best', 'group.owner', 'group.admin'}, -- who can use this command
            canUse = function(playerId, targetId)
                -- custom logic to check if player can use this command on target
                return true
            end,
        },
        ['reviveradius'] = {
            enabled = true,
            names = {'reviveradius', 'revradius'}, -- command names
            restricted = {'group.best', 'group.owner', 'group.admin'}, -- who can use
            canUse = function(playerId, targetId)
                -- custom logic to check if player can use this command on target
                return true
            end,
        },
        ['heal'] = {
            enabled = true, -- enable/disable this command
            names = {'heal'}, -- command names
            restricted = {'group.best', 'group.owner', 'group.admin'}, -- who can use this command
            canUse = function(playerId, targetId)
                -- custom logic to check if player can use this command on target
                return true
            end,
            canUseEvent = function(invokingResource)
                return true
            end,
            serverFunction = function(playerId, targetId)
                if GetResourceState('qbx_smallresources') == 'started' then
                    exports['qbx_smallresources']:SetHunger(targetId, 100)
                    exports['qbx_smallresources']:SetThirst(targetId, 100)
                    Player(targetId).state:set("stress", 0, true)
                end

                if GetResourceState('jg-stress-addon') == 'started' then
                    Player(targetId).state:set('stress', 0, true) -- jg-stress-addon
                end

                if GetResourceState('jim-consumables') == 'started' then
                    local player = Bridge.Framework.getPlayerById(targetId)
                    player.Functions.SetMetaData('hunger', 100.0)
                    player.Functions.SetMetaData('thirst', 100.0)
                    player.Functions.SetMetaData('stress', 0.0)
                    TriggerClientEvent("hud:client:UpdateNeeds", targetId, 100.0, 100.0)
                    TriggerClientEvent('hud:client:UpdateStress', targetId, 0.0)
                end

                if GetResourceState('pickle_consumables') == 'started' and GetResourceState('qb-core') == 'started' then
                    local player = Bridge.Framework.getPlayerById(targetId)
                    player.Functions.SetMetaData('hunger', 100.0)
                    player.Functions.SetMetaData('thirst', 100.0)
                    player.Functions.SetMetaData('stress', 0.0)
                    TriggerClientEvent('hud:client:UpdateNeeds', source, 100.0, 100.0)
                    TriggerClientEvent('hud:client:UpdateStress', source, 0.0)
                end
            end,
            clientFunction = function()
                if GetResourceState('qb-smallresources') == 'started' then
                    TriggerServerEvent('consumables:server:addHunger', 100)
                    TriggerServerEvent('consumables:server:addThirst', 100)
                    TriggerServerEvent('hud:server:RelieveStress', 100)
                end

                if GetResourceState('esx_status') == 'started' then
                    TriggerEvent('esx_status:set', 'hunger', 1000000)
                    TriggerEvent('esx_status:set', 'thirst', 1000000)
                    TriggerEvent('esx_status:set', 'stress', 0) -- for stress system in esx status :)
                end

                if GetResourceState('rcore_drunk') == 'started' then
                    exports['rcore_drunk']:SetPlayerDrunkPercentage(0.0)
                end

                if GetResourceState('es_extended') == 'started' then
                    local ESX = exports['es_extended']:getSharedObject()
                    ESX.SetPlayerData('dead', false)
                    TriggerEvent('esx:onPlayerSpawn')
                end
            end
        }
    },

    -- script disable all control actions, add here controls which you want to enable while player is dead/bleeding/recovering
    -- https://docs.fivem.net/docs/game-references/controls/
    enabledKeys = {0, 1, 2, 3, 5, 245, 249},
    stages = {
        ['alive'] = {
            enableFadeOut = true, -- enable screen fade out when player is revived?
            onInit = function()
                -- this will execute when player revives
                if GetResourceState('lb-phone') == 'started' then
                    if not LocalPlayer.state.isCuffed then
                        exports["lb-phone"]:ToggleDisabled(false)
                    end
                end

                if GetResourceState('qs-smartphone-pro') == 'started' then
                    if not LocalPlayer.state.isCuffed then
                        exports['qs-smartphone-pro']:SetCanOpenPhone(true)
                    end
                end

                if GetResourceState('pma-voice') == 'started' then
                    exports['pma-voice']:resetProximityCheck()
                end
            end
        },
        ['vehicle'] = {
            anim = {dict = 'missprologuedead_guard', clip = 'dead_guard', flag = 49},
            onInit = function()
                -- this will execute when player enters vehicle while is death
            end
        },
        ['death'] = {
            time = 300,
            anim = {dict = 'dead', clip = 'dead_a', flag = 1},
            fallOutFromVehicle = false, -- should player fall out from vehicle when dies in vehicle?
            dropItems = {
                enabled = true, -- drop items when player dies?
                type = 'chance', -- chance / medics [chance = drop items is based on chance, medics = drop items only when medics are on duty]
                chance = 50, -- chance in % to drop items [only for chance type]
                minMedics = 0, -- minimum medics on duty to drop items [only for medics type]
                dropType = 'stash', -- stash / remove [stash = script will create temporary stash on player death, remove = script will just remove items]
                useInsurance = false, -- use insurance to prevent item loss?
                whitelistItems = {
                    ['phone'] = true,
                    ['simcard'] = true,
                },
                -- set blacklistItems to false to disable it, if is enabled, player will drop all items from this table only
                blacklistItems = {
                    ['weed'] = true,
                    ['coke'] = true,
                    ['meth'] = true,
                }
            },
            alert = function()
                -- p_emsmdt goes first (dispatch call in the EMS MDT), then the built-in dispatch;
                -- external dispatch systems below are only used when both are unavailable/disabled
                if GetResourceState('p_emsmdt') == 'started' then
                    local coords = GetEntityCoords(cache.ped)
                    exports['p_emsmdt']:CreateEMSCall({
                        code = '10-52',
                        location = GetStreetNameFromHashKey(GetStreetNameAtCoord(coords.x, coords.y, coords.z)),
                        description = 'Unconscious person - distress signal',
                        priority = 1 -- 1 life threatening, 2 urgent, 3 minor
                    })
                    return
                end

                if Config.Alerts.enabled then
                    TriggerServerEvent('p_ambulancejob/server/alerts/new', {
                        code = '911',
                        title = 'Alert',
                        message = 'I need help!',
                        expire = 60, -- 60 seconds
                        blip = {
                            sprite = 153,
                            color = 1,
                            scale = 1.1,
                            pulse = true
                        }
                    })
                    return
                end

                if GetResourceState('emergencydispatch') == 'started' then
                    TriggerEvent('emergencydispatch:emergencycall:new', "ambulance", "bewusstlose Person (automatischer Notruf)", false)
                    return
                end

                if GetResourceState('piotreq_gmt') == 'started' or GetResourceState('pp-ems-mdt') == 'started' then
                    TriggerServerEvent('p_ambulancejob/server/editable/alert')
                    return
                end

                local coords = lib.callback.await('p_ambulancejob/server/editable/getPlyCoords', false)
                if GetResourceState('redutzu-ems') == 'started' then
                    TriggerEvent('redutzu-ems:client:addDispatchToEMS', {
                        code = '911',
                        title = 'Alert 911',
                        street = GetStreetNameFromHashKey(GetStreetNameAtCoord(coords.x, coords.y, coords.z)),
                        gender = GetEntityModel(cache.ped) == `mp_f_freemode_01` and 'female' or 'male',
                        duration = (5 * 60 * 60),
                        coords = {x = coords.x, y = coords.y, z = coords.z}
                    })
                end

                if Bridge.Dispatch and Bridge.Dispatch.SendAlert then
                    Bridge.Dispatch.SendAlert({
                        job = {'ambulance'},
                        code = '911',
                        title = 'Alert',
                        coords = coords,
                        time = 60,
                        priority = 'normal',
                        icon = 'fa solid fa-skull',
                        blip = {
                            sprite = 153,
                            color = 1,
                            length = 1,
                            scale = 1.1,
                            name = 'Medical Emergency',
                        }
                    })
                else
                    TriggerServerEvent('p_ambulancejob/server/alerts/new', {
                        code = '911',
                        title = 'Alert',
                        message = 'I need help!',
                        coords = coords,
                        expire = 60, -- 60 seconds
                        blip = {
                            sprite = 153,
                            color = 1,
                            scale = 1.1,
                            pulse = true
                        }
                    })
                end
            end,
            onInit = function()
                -- this will execute when player enters death state
                if GetResourceState('lb-phone') == 'started' then
                    exports["lb-phone"]:ToggleDisabled(true)
                end
                if GetResourceState('qs-smartphone-pro') == 'started' then
                    exports['qs-smartphone-pro']:SetCanOpenPhone(false)
                end
                local disableVoice = false -- set true if you want to disable voice chat when player is dead
                if disableVoice then
                    exports['pma-voice']:overrideProximityCheck(function()
                        return false
                    end)
                end
            end
        },
        ['bleeding'] = {
            enabled = true, -- enable bleeding as death stage? [true = when someone kill you, first will be bleeding then death]
            movement = true,
            enableAlert = false, -- enable alert in bleeding stage?
            -- script will choose one random anim from this table
            anims = {
                {dict = 'move_injured_ground', clip = 'front_loop'},
                {dict = 'move_injured_ground', clip = 'back_loop'}
            },
            time = 120,
            animWhilePrevented = {dict = 'dead', clip = 'dead_a', flag = 1},
            preventAnimation = function()
                -- you can implement here code which will prevent doing crawling animation [for example when player is dragged/carried]
                if LocalPlayer.state.isCarried then
                    return 'disabled' -- completely disabled anim
                end

                if LocalPlayer.state.draggedBy then
                    return true -- prevent anim
                end

                return false -- do not prevent anim
            end,
            onInit = function()
                -- this will execute when player enters bleeding state
                if GetResourceState('lb-phone') == 'started' then
                    exports["lb-phone"]:ToggleDisabled(true)
                end
                if GetResourceState('qs-smartphone-pro') == 'started' then
                    exports['qs-smartphone-pro']:SetCanOpenPhone(false)
                end
                local disableVoice = false -- set true if you want to disable voice chat when player is in bleeding stage
                if disableVoice then
                    exports['pma-voice']:overrideProximityCheck(function()
                        return false
                    end)
                end
            end
        },
        ['recovering'] = {
            enabled = true, -- enable recovering as death stage? [true = when someone beat you with melee, you will recover up]
            anim = {dict = 'missfinale_c1@', clip = 'lying_dead_player0', flag = 1},
            maxKnockoutsToDeath = 2, -- how many knockouts with melee weapons until player goes to death state
            weapons = {
                [`WEAPON_UNARMED`] = { label = locale('fist'), recoveryTime = 20, healthAfterRecover = 150 },
                [`WEAPON_BAT`] = { label = locale('bat'), recoveryTime = 25, healthAfterRecover = 150 },
                [`WEAPON_FLASHLIGHT`] = { label = locale('flashlight'), recoveryTime = 20, healthAfterRecover = 150 },
                [`WEAPON_STUNGUN`] = { label = locale('stungun'), recoveryTime = 30, healthAfterRecover = 150 },
                [`WEAPON_STUNGUN_MP`] = { label = locale('stungun'), recoveryTime = 30, healthAfterRecover = 150 },
                [`WEAPON_NIGHTSTICK`] = { label = locale('nightstick'), recoveryTime = 25, healthAfterRecover = 150 },
                [`WEAPON_CANDYCANE`] = { label = locale('candycane'), recoveryTime = 25, healthAfterRecover = 150 },
                [`WEAPON_KNUCKLE`] = { label = locale('knuckle'), recoveryTime = 20, healthAfterRecover = 150 },

            },
            onInit = function()
                -- this will execute when player enters recovering state
                local disableVoice = false -- set true if you want to disable voice chat when player is recovering
                if disableVoice then
                    exports['pma-voice']:overrideProximityCheck(function()
                        return false
                    end)
                end
            end
        }
    }
}

---@class Config.Bleeding
---@field enabled boolean [enabled bleeding feature?]
---@field chance number [chance in % to start bleeding when player get hit by weapon that cause bleeding]
---@field screenEffect table {enabled: boolean [enable screen effect bleeding?], requiredValue: number [required minimum value to show it up]}
---@field loopInterval number [time in ms for bleeding loop, how often player will get damage from bleeding]
---@field fixedDamage number|false [% of the health bar lost every loopInterval whatever the weapon or number of hits, false = damage grows with the bleeding value]
---@field maxValue number [maximum bleeding value]
---@field items table<string, {value: number [how much this item will reduce bleeding value], duration: number [time in ms for using item], anim: table {dict: string [animation dictionary], clip: string [animation clip], flag?: number [animation flag, default 1]}}> [list of items which can reduce bleeding value]
---@field disabledControlsWhileUsing table {move: boolean [disable movement controls while using bleeding item?], combat: boolean [disable combat controls while using bleeding item?], mouse: boolean [disable mouse controls while using bleeding item?], car: boolean [disable car controls while using bleeding item?]}
---@field weapons table<string, number [when u got hit by this weapon, it will add this value to overall bleeding value]>
---@field armourPreventsBleeding boolean [true = players with armour won't start bleeding from new hits]
---@field onInit function [this will execute when player enters bleeding state]
Config.Bleeding = {
    enabled = true, -- enabled bleeding feature? [you will bleed when u get stabbed / shot]
    chance = 100,
    armourPreventsBleeding = true, -- true = players with real armour (kevlar value > 0) won't start bleeding from new hits
    screenEffect = {
        enabled = true, -- enable screen effect bleeding?
        requiredValue = 5, -- required minimum value to show it up
    },
    walkType = 'move_injured_generic', -- set player walk type when bleeding [set false to disable it]
    loopInterval = 10000,
    fixedDamage = false, -- e.g. 5 with loopInterval = 30000: lose 5% of the health bar every 30 s, whatever the weapon or hits [false = scales with the bleeding value]
    maxValue = 25,
    items = {
        ['gauze'] = {
            value = 1,
            health = 5, -- health restored by gauze [SCRIPT WILL ADD HEALTH IF PLAYER IS NOT BLEEDING, OTHERWISE WILL STOP BLEEDING]
            duration = 3000,
            anim = {dict = 'mp_suicide', clip = 'pill', flag = 49},
        },
        ['adrenaline'] = {
            value = 5,
            health = 10, -- health restored by adrenaline [SCRIPT WILL ADD HEALTH IF PLAYER IS NOT BLEEDING, OTHERWISE WILL STOP BLEEDING]
            duration = 3000,
            anim = {dict = 'mp_suicide', clip = 'pill', flag = 49},
        },
        ['bandage'] = {
            value = 10,
            health = 20, -- health restored by bandage [SCRIPT WILL ADD HEALTH IF PLAYER IS NOT BLEEDING, OTHERWISE WILL STOP BLEEDING]
            duration = 5000,
            anim = {dict = 'missheistdockssetup1clipboard@idle_a', clip = 'idle_a', flag = 49},
        },
        ['cyclonamine'] = {
            value = 10,
            duration = 3000,
            anim = {dict = 'mp_suicide', clip = 'pill', flag = 49},
        },
        ['tourniquet'] = {
            value = 15,
            duration = 3000,
            anim = {dict = 'mp_suicide', clip = 'pill', flag = 49},
        }
    },
    disabledControlsWhileUsing = {move = false, combat = true, mouse = false, car = true},
    weapons = {
        [`WEAPON_KNIFE`] = 1, -- when u got hit by WEAPON_KNIFE, it will add 1 to overall bleeding value [higher value = faster bleeding and more effects] max value is 100
        [`WEAPON_DAGGER`] = 1,
        [`WEAPON_STONE_HATCHET`] = 1,
        [`WEAPON_BATTLEAXE`] = 1,
        [`WEAPON_STUNROD`] = 1,
        [`WEAPON_MACHETE`] = 1,
        [`WEAPON_SWITCHBLADE`] = 1,
        [`WEAPON_HATCHET`] = 1,
        [`WEAPON_PISTOL`] = 2, -- when u got hit by WEAPON_PISTOL, it will add 2 to overall bleeding value
        [`WEAPON_VINTAGEPISTOL`] = 2,
        [`WEAPON_PISTOLXM3`] = 2,
        [`WEAPON_CERAMICPISTOL`] = 2,
        [`WEAPON_COMBATPISTOL`] = 2,
        [`WEAPON_SNSPISTOL_MK2`] = 2,
        [`WEAPON_PISTOL50`] = 2,
        [`WEAPON_SNSPISTOL`] = 2,
        [`WEAPON_PISTOL_MK2`] = 2,
        [`WEAPON_HEAVYPISTOL`] = 2,
        [`WEAPON_SMG`] = 3, -- when u got hit by WEAPON_SMG, it will add 3 to overall bleeding value
        [`WEAPON_COMBATPDW`] = 3,
        [`WEAPON_MICROSMG`] = 3,
        [`WEAPON_MINISMG`] = 3,
        [`WEAPON_RIFLE`] = 4, -- when u got hit by WEAPON_RIFLE, it will add 4 to overall bleeding value
        [`WEAPON_SNIPERRIFLE`] = 5, -- when u got hit by WEAPON_SNIPER, it will add 5 to overall bleeding value
        [`WEAPON_PUMPSHOTGUN`] = 5,
        [`WEAPON_HEAVYSHOTGUN`] = 5,
        [`WEAPON_PUMPSHOTGUN_MK2`] = 5,
        [`WEAPON_SAWNOFFSHOTGUN`] = 4,
        [`WEAPON_BULLPUPSHOTGUN`] = 4,
        [`WEAPON_ASSAULTSHOTGUN`] = 4,
    },
    onInit = function()
        -- this will execute when player enters bleeding state
    end,
    onClear = function()
        -- this will execute when player bleeding is cleared
    end
}

---@class Config.Crutch
---@field enabled boolean [enable crutch feature?]
---@field allowedJobs table<string, number> [which jobs are allowed to force crutch on some player]
---@field disableSprint boolean [disable sprint when using crutch?]
---@field prop table {model: string [crutch prop model], coords: vec3 [coords of prop], rot: vec3 [rotation of prop]}
Config.Crutch = {
    enabled = true,
    allowedJobs = {['ambulance'] = 0},
    disabledControls = {22, 21, 24, 25},
    prop = {
        model = 'prop_mads_crutch01', -- Author of Prop [https://mads.tebex.io/]
        coords = vec3(1.18, -0.36, -0.20), -- coords of prop
        rot = vec3(-20.0, -87.0, -20.0), -- rotation of prop
    },
    -- crutches for a player who was down and wakes up in the hospital
    afterRespawn = {
        enabled = false,
        minutes = 5,
        onlyWhenInjured = true, -- true = only when one of the limbs below was injured, false = always
        limbs = {'leftLeg', 'rightLeg'},
    }
}

---@class Config.Recovery
---@field enabled boolean [after being brought back from bleeding/death the player cannot fight for a while]
---@field minutes number [how long, in real minutes; leaving the server does not end it]
---@field stages table<string, boolean> [which death stages start it]
---@field blockWeapons boolean [no weapons and no fighting]
---@field disabledControls table<number> [other controls blocked for that time, 21 = sprint, 22 = jump]
-- Client exports: startRecovery(minutes), stopRecovery(), getRecoveryTime() [seconds left]; statebag: emsRecovery
Config.Recovery = {
    enabled = false,
    minutes = 10,
    stages = {bleeding = true, death = true},
    blockWeapons = true,
    disabledControls = {},
}

---@class Config.Wheelchair
---@field enabled boolean [enable wheelchair feature?]
---@field allowedJobs table<string, number> [which jobs are allowed to force wheelchair on some player]
---@field model string [wheelchair model as vehicle]
---@field disableExitWhenForced boolean [disable exit when forced into wheelchair]
Config.Wheelchair = {
    enabled = true,
    allowedJobs = {['ambulance'] = 0},
    model = 'iak_wheelchair',
    disableExitWhenForced = true
}

---@class Config.DeathScreen
---@field enabled boolean [show the built-in death screen UI?, false = only the UI is hidden: stages, timers, bleeding and respawn keep working, show your own screen in setVisibility]
---@field stages table<string, boolean> [built-in UI per stage, false = that stage uses setVisibility instead; ignored when enabled = false]
---@field variant string ['default' | 'minimal' | 'cinematic'] [which death screen variant to use]
---@field setVisibility function(state: boolean, data: table) [function to set visibility of death screen, state = true/false, data = table with additional data (data.type = stage)]
Config.DeathScreen = {
    enabled = true,
    stages = {
        recovering = true, -- knocked out
        bleeding = true,
        death = true,
    },
    variant = 'default', -- 'default' = classic bottom timer boxes | 'minimal' = clean center-screen single line | 'cinematic' = top-center with progress bar and vignette
    setVisibility = function(state, data)
        -- implement your death screen visibility here
        -- state = true/false
        -- data = table with additional data
    end,
}

---@class Config.Damages
---@field enabled boolean [enable damages feature?]
---@field reviveAnimation boolean [play revive animation? when medic heal all injuries]
---@field healReviveConfirmation boolean [medic need to confirm revive when there is no injuries left?]
---@field moneyIntoSociety boolean [should money from healing injuries go into society account?]
---@field moneyforHealing table {perInjury: boolean [add money for each injury?], amount: number [base amount of money for healing], medicPercent: number [how much % from base amount will get medic]} [money settings for healing injuries]
---@field effects table {enabled: boolean [enable damage effects?], chance: number [chance in % to get effect when get hit in some body part below], bones: table<string, string> [list of bones with their effects]} [effects settings]
---@field bones table<string, table<string, boolean>> [list of bones which will be tracked for damages]
---@field weapons table<string, {injuries: table<number, {label: string [display name of injury], color: string [color from p_notify], items: table<string, number> [items needed to heal this injury]}[]>}> [list of weapons with their injuries]
-- Bones Reference: https://wiki.rage.mp/wiki/Bones
-- Treatment procedures: instead of dragging an item onto a body part, the
-- medic presses Treat on an injury and treats it step by step (web/src/procedures).
-- Items in advanced mode: an injury needs its required items from
-- Config.Damages.weapons (the `items` of the injury) to start, and they are
-- taken only when the treatment succeeds. Wound procedure tools are
-- instruments and are never consumed. Patient-level procedures (transfusion,
-- resuscitation) have no injury, so each step takes `uses` of its tool's item.
-- Injuries whose weapon is not listed in byWeapon are healed directly by the
-- Treat button, also taking their required items.
Config.Procedures = {
    enabled = true,
    -- healing system for the whole server:
    --   'advanced' = Treat button on each injury (3D procedure or instant treatment), no drag and drop
    --   'classic'  = drag an item onto the body part, with progress bar and animation
    mode = 'advanced',
    maxBloodLoss = 500, -- mL lost during a procedure before it fails and the patient goes critical

    -- Instruments the procedures use: the label is the name on the tool bar
    -- and the id picks the 3D model and icon.
    -- Injury procedures (wound closure, bullet removal, fracture, burn) do not
    -- take items per tool: they need the injury's own required items from
    -- Config.Damages.weapons (which depend on the weapon and number of hits),
    -- checked before the procedure starts and taken when it succeeds.
    -- Only patient procedures (transfusion) use the `item` below, one per step.
    tools = {
        -- tool id        label              item taken per step (patient procedures only)
        ['saline']        = { label = 'Saline' },
        ['lidocaine']     = { label = 'Lidocaine' },
        ['gauze']         = { label = 'Gauze' },
        ['needle_driver'] = { label = 'Needle holder' },
        ['dressing']      = { label = 'Dressing' },
        ['probe']         = { label = 'Probe' },
        ['iodine']        = { label = 'Antiseptic' },
        ['scalpel']       = { label = 'Scalpel' },
        ['suction']       = { label = 'Suction' },
        ['forceps']       = { label = 'Forceps' },
        ['hands']         = { label = 'Hands' },
        ['splint']        = { label = 'Splint' },
        ['ointment']      = { label = 'Burn ointment' },
        ['tourniquet']    = { label = 'Tourniquet',    item = 'tourniquet' },
        ['cannula']       = { label = 'IV cannula',    item = 'iv_cannula' },
        ['blood_bag']     = { label = 'Blood bag',     item = 'blood_bag_250', bloodType = true }, -- bloodType: the bag must be compatible with the patient's type (Config.BloodTypes.compatibility)
        ['pads']          = { label = 'Defib pads' },
    },

    -- Patient-level procedures are not tied to a wound. They show as buttons
    -- in the healing view; `requires` gates them on the patient being alive
    -- or dead, `site` picks the camera, `effect` is what success does.
    reviveProcedure = 'resuscitation', -- the Revive button runs this instead of the plain revive (nil = old behaviour)

    procedures = {
        ['laceration'] = {
            label = 'Wound closure',
            layout = 'field', -- compact HUD, wound fills the screen
            steps = {
                { id = 'irrigate',    mechanic = 'irrigate',    tool = 'saline' },
                { id = 'anesthetize', mechanic = 'anesthetize', tool = 'lidocaine', optional = true }, -- skipping it makes every later step less forgiving
                { id = 'suture',      mechanic = 'suture',      tool = 'needle_driver' },
                { id = 'dress',       mechanic = 'dress',       tool = 'dressing' },
            },
        },
        ['gsw'] = {
            label = 'Bullet removal',
            layout = 'bay', -- monitor strip, checklist and surgical drape
            steps = {
                { id = 'locate',    mechanic = 'locate',    tool = 'probe' },
                { id = 'disinfect', mechanic = 'disinfect', tool = 'iodine' },
                { id = 'incise',    mechanic = 'incise',    tool = 'scalpel' },
                { id = 'expose',    mechanic = 'expose',    tool = 'suction' },
                { id = 'extract',   mechanic = 'extract',   tool = 'forceps' },
                { id = 'control',   mechanic = 'control',   tool = 'gauze' },
                { id = 'suture',    mechanic = 'suture',    tool = 'needle_driver' },
                { id = 'dress',     mechanic = 'dress',     tool = 'dressing' },
            },
        },
        ['fracture'] = {
            label = 'Fracture care',
            layout = 'field',
            steps = {
                { id = 'palpate',     mechanic = 'palpate',     tool = 'hands' },
                { id = 'anesthetize', mechanic = 'anesthetize', tool = 'lidocaine', optional = true }, -- without it the patient flinches while the bone is set
                { id = 'reduce',      mechanic = 'reduce',      tool = 'hands' },
                { id = 'splint',      mechanic = 'splint',      tool = 'splint' },
            },
        },
        ['burn'] = {
            label = 'Burn care',
            layout = 'field',
            steps = {
                { id = 'cool',     mechanic = 'cool',     tool = 'saline' },
                { id = 'debride',  mechanic = 'debride',  tool = 'gauze' },
                { id = 'ointment', mechanic = 'ointment', tool = 'ointment' },
                { id = 'dress',    mechanic = 'dress',    tool = 'dressing' },
            },
        },
        ['transfusion'] = {
            label = 'Blood transfusion',
            layout = 'field',
            patient = true,
            requires = 'alive',
            site = 'leftArm',
            effect = { health = 0.35, stabilizePulse = true }, -- restores 35% of missing health and clears a critical pulse
            steps = {
                { id = 'tourniquet', mechanic = 'tourniquet', tool = 'tourniquet' },
                { id = 'cannulate',  mechanic = 'cannulate',  tool = 'cannula' },
                { id = 'transfuse',  mechanic = 'transfuse',  tool = 'blood_bag' },
            },
        },
        ['resuscitation'] = {
            label = 'Resuscitation',
            layout = 'field',
            patient = true,
            requires = 'dead',
            site = 'torso',
            effect = { revive = true },
            steps = {
                { id = 'pads',        mechanic = 'pads',        tool = 'pads' },
                { id = 'resuscitate', mechanic = 'resuscitate', tool = 'hands' },
            },
        },
    },

    -- weapon -> procedure. Fists are the only configured source left on the
    -- classic drag-and-drop healing (a bruise does not need a procedure).
    byWeapon = {
        [`WEAPON_FALL`] = 'fracture', [`WEAPON_BAT`] = 'fracture', [`WEAPON_HAMMER`] = 'fracture', [`WEAPON_WRENCH`] = 'fracture',
        [`WEAPON_GOLFCLUB`] = 'fracture', [`WEAPON_POOLCUE`] = 'fracture', [`WEAPON_NIGHTSTICK`] = 'fracture', [-1553120962] = 'fracture', -- vehicle

        [`WEAPON_FIRE`] = 'burn', [`WEAPON_MOLOTOV`] = 'burn', [`WEAPON_PETROLCAN`] = 'burn',
        [`WEAPON_EXPLOSION`] = 'gsw', -- shrapnel comes out the same way a bullet does
        [`WEAPON_KNIFE`] = 'laceration', [`WEAPON_DAGGER`] = 'laceration', [`WEAPON_MACHETE`] = 'laceration',
        [`WEAPON_BATTLEAXE`] = 'laceration', [`WEAPON_SWITCHBLADE`] = 'laceration', [`WEAPON_BOTTLE`] = 'laceration',
        [`WEAPON_HATCHET`] = 'laceration', [`WEAPON_KNUCKLE`] = 'laceration', [`WEAPON_CROWBAR`] = 'laceration',

        [`WEAPON_PISTOL`] = 'gsw', [`WEAPON_COMBATPISTOL`] = 'gsw', [`WEAPON_VINTAGEPISTOL`] = 'gsw', [`WEAPON_SNSPISTOL_MK2`] = 'gsw',
        [`WEAPON_PISTOL50`] = 'gsw', [`WEAPON_SNSPISTOL`] = 'gsw', [`WEAPON_PISTOL_MK2`] = 'gsw', [`WEAPON_HEAVYPISTOL`] = 'gsw',
        [`WEAPON_APPISTOL`] = 'gsw', [`WEAPON_SMG`] = 'gsw', [`WEAPON_COMBATPDW`] = 'gsw', [`WEAPON_MICROSMG`] = 'gsw',
        [`WEAPON_TECPISTOL`] = 'gsw', [`WEAPON_MINISMG`] = 'gsw', [`WEAPON_MACHINEPISTOL`] = 'gsw', [`WEAPON_CARBINERIFLE`] = 'gsw',
        [`WEAPON_ASSAULTRIFLE_MK2`] = 'gsw', [`WEAPON_ADVANCEDRIFLE`] = 'gsw', [`WEAPON_ASSAULTRIFLE`] = 'gsw', [`WEAPON_TACTICALRIFLE`] = 'gsw',
        [`WEAPON_CARBINERIFLE_MK2`] = 'gsw', [`WEAPON_SHOTGUN`] = 'gsw', [`WEAPON_SNIPER`] = 'gsw', [`WEAPON_PUMPSHOTGUN`] = 'gsw',
        [`WEAPON_SAWNOFFSHOTGUN`] = 'gsw', [`WEAPON_BULLPUPRIFLE`] = 'gsw', [`WEAPON_SPECIALCARBINE`] = 'gsw', [`WEAPON_HEAVYSNIPER`] = 'gsw',
        [`WEAPON_MARKSMANRIFLE`] = 'gsw', [`WEAPON_REVOLVER`] = 'gsw', [`WEAPON_ASSAULTSMG`] = 'gsw', [`WEAPON_GUSENBERG`] = 'gsw',
    },
}

-- Dev mode for testing the healing system. An admin turns it on for
-- themselves with /devmode: they can then treat their own injuries and
-- procedures take no items. Helpers:
--   /devinjure [knife|gun|rifle|shotgun|fall|fire|bat|fist|explosion|random] [part|random] [hits]
--   /devtreat   open the healing menu on yourself
--   /devclear   remove all your injuries
--   /devproc [procedure|step] [step] [severity]   play any procedure or single step, no patient or items
-- Set enabled = false on a live server.
Config.DevMode = {
    enabled = true,
    restricted = {'group.best', 'group.owner', 'group.admin'},
}

Config.Damages = {
    enabled = true,
    refreshRate = 500, -- time in ms for refreshing healing menu [lower = more smooth but more performance impact]
    reviveAnimation = true,
    healReviveConfirmation = true,
    advancedHealing = true, -- [true = progress bar and animation per used item to heal, false = no progress / animation]
    -- Some damage sources are not discrete hits: a burning or ragdolling ped
    -- takes damage every single frame, and every frame used to register an
    -- injury, inflate its hit count and write two replicated state bags. That
    -- overran the server's state bag rate limiter and dropped the client with
    -- "Reliable state bag packet overflow". These hashes register at most once
    -- per interval instead; bullets, melee and vehicle hits stay unthrottled.
    continuousDamage = {
        interval = 1500, -- ms between two registrations of the same source
        weapons = {
            [`WEAPON_FALL`] = true, -- also every frame of a burning ped's ragdoll
            [`WEAPON_FIRE`] = true,
            [`WEAPON_DROWNING`] = true,
            [`WEAPON_DROWNING_IN_VEHICLE`] = true,
        },
    },
    moneyIntoSociety = true,
    damagesUI = false,
    damagesUIKey = 'TAB',
    informAndFreeze = false, -- [true = script will show notify and freeze player when medic is healing injuries]
    preventRegister = function(weaponHash)
        -- return true to prevent registering damage for this weapon [you can use deathmatch/paintball etc exports]
        if GetResourceState('nass_paintball') == 'started' then
            if exports['nass_paintball']:inGame() then return true end
        end

        if GetResourceState('pug-paintball') == 'started' then
            if exports["pug-paintball"]:IsInPaintball() then return true end
        end
        
        if GetResourceState('brutal_paintball') == 'started' then
            if exports.brutal_paintball:isInPaintball() then return true end
        end

        if GetResourceState('0r-paintball-v2') == 'started' then
            if exports['0r-paintball-v2']:inGame() then return true end
        end

        if GetResourceState('qs-deathmatch') == 'started' then
            if exports['qs-deathmatch']:IsPlayerInDM() then return true end
        end

        return false
    end,
    moneyforHealing = {
        perInjury = true,
        amount = 100,
        medicPercent = 20, -- how much % from base amount will get medic
    },
    effects = {
        enabled = true,
        generalEffect = true, -- enable general damage effect? (will show up blood on screen when player is damaged)
        chance = 10, -- 10% chance to get effect when get hit in some body part below
        bones = {
            ['head'] = {effect = 'blackOut', value = 30}, -- add 30 value to blackOut effect
            ['leftArm'] = {effect = 'shakeAim', value = 30},
            ['rightArm'] = {effect = 'shakeAim', value = 30},
        }
    },
    modifiers = {
        [`WEAPON_UNARMED`] = 0.25, -- fist
    },
    bones = {
        -- These means when player got hit in one of these bones, it will register damage for that body part :)
        ['head'] = {
            ['12844'] = true, ['31086'] = true, ['25260'] = true, ['27474'] = true, ['39317'] = true,
        },
        ['torso'] = {
            ['0'] = true, ['11816'] = true,  ['24816'] = true, ['24817'] = true, ['24818'] = true
        },
        -- a bone id must appear under ONE body part only - listing it twice made
        -- the same wound register on an arm or a leg at random
        ['leftArm'] = {
            ['45509'] = true, ['61163'] = true, ['18905'] = true, ['36029'] = true, ['60309'] = true,
            ['64729'] = true,
        },
        ['rightArm'] = {
            ['2992'] = true, ['6286'] = true, ['28422'] = true, ['37119'] = true,
            ['40269'] = true, ['57005'] = true, ['10706'] = true,
        },
        ['leftLeg'] = {
            ['14201'] = true, ['46078'] = true, ['57717'] = true, ['58271'] = true, ['65245'] = true,
            ['63931'] = true,
        },
        ['rightLeg'] = {
            ['16335'] = true, ['24806'] = true, ['35502'] = true, ['36864'] = true, ['51826'] = true,
            ['52301'] = true,
        }
    },
    weapons = {
        [`WEAPON_UNARMED`] = {
            injuries = {
                -- there must be some damage at [1] index !!!
                [1] = {label = 'Bruise', color = 'grape.6', items = {['ointment'] = 1}},
                [5] = {label = 'Minor Cut', color = 'red.6', items = {['disinfectant'] = 1, ['gauze'] = 1, ['bandage'] = 1}},
                [7] = {label = 'Deep Cut', color = 'red.7', items = {['disinfectant'] = 1, ['suture_kit'] = 1, ['bandage'] = 1}},
                [10] = {label = 'Fracture', color = 'red.8', items = {['splint'] = 1, ['medical_kit'] = 1}},
                [20] = {label = 'Broken Bone', color = 'red.9', items = {['splint'] = 1, ['advanced_medical_kit'] = 2}},
            }
        },
        [`WEAPON_KNUCKLE`] = {
            injuries = {
                [1] = {label = 'Knuckle Bruise', color = 'grape.6', items = {['ointment'] = 1, ['icepack'] = 1}},
                [3] = {label = 'Split Skin', color = 'red.6', items = {['disinfectant'] = 1, ['gauze'] = 1, ['bandage'] = 1}},
                [5] = {label = 'Deep Laceration', color = 'red.7', items = {['disinfectant'] = 1, ['suture_kit'] = 1, ['bandage'] = 1}},
                [8] = {label = 'Fracture', color = 'red.8', items = {['splint'] = 1, ['medical_kit'] = 1}},
                [12] = {label = 'Shattered Bone', color = 'red.9', items = {['splint'] = 1, ['advanced_medical_kit'] = 2, ['morphine'] = 1}},
            }
        },
        [`WEAPON_KNIFE`] = {
            injuries = {
                [1] = {label = 'Knife Small Cut', color = 'grape.6', items = {['disinfectant'] = 1, ['gauze'] = 1, ['bandage'] = 1}},
                [2] = {label = 'Knife Minor Cut', color = 'red.6', items = { ['disinfectant'] = 1, ['gauze'] = 2, ['bandage'] = 1}},
                [3] = {label = 'Knife Deep Cut', color = 'red.7', items = {['disinfectant'] = 1, ['suture_kit'] = 1, ['medical_kit'] = 1, ['bandage'] = 1}},
                [4] = {label = 'Stab Wound', color = 'red.8', items = {['suture_kit'] = 2, ['advanced_medical_kit'] = 1, ['bandage'] = 2}},
                [5] = {label = 'Severed Artery', color = 'red.9', items = {['gauze'] = 2, ['blood_bag_250'] = 1, ['suture_kit'] = 1, ['advanced_medical_kit'] = 1}},
                [6] = {label = 'Critical Laceration', color = 'red.9', items = {['gauze'] = 2, ['blood_bag_500'] = 1, ['suture_kit'] = 1, ['advanced_medical_kit'] = 1}},
            }
        },
        [`WEAPON_PISTOL`] = {
            injuries = {
                [1] = {label = 'Small Caliber Wound', color = 'red.5', items = {['tourniquet'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [3] = {label = 'Caliber Wound', color = 'red.6', items = {['bandage'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1, ['morphine'] = 1}},
                [5] = {label = 'Large Caliber Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['morphine'] = 2}},
                [7] = {label = 'Heavy Bleeding Wound', color = 'red.8', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1, ['morphine'] = 2}},
            },

            -- you can use advancedInjuries for every weapon and bones [head, torso, leftArm, rightArm, leftLeg, rightLeg]
            -- advancedInjuries = {
            --     ['head'] = {
            --         [1] = {label = 'Headshot Wound', color = 'red.8', items = {['suture_kit'] = 2, ['blood_bag_500'] = 1, ['medical_kit'] = 1, ['morphine'] = 2}},
            --     },
            -- }
        },
        [`WEAPON_COMBATPISTOL`] = {
            injuries = {
                [1] = {label = 'Small Caliber Wound', color = 'red.5', items = {['tourniquet'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [3] = {label = 'Caliber Wound', color = 'red.6', items = {['bandage'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1, ['morphine'] = 1}},
                [5] = {label = 'Large Caliber Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['morphine'] = 2}},
                [7] = {label = 'Heavy Bleeding Wound', color = 'red.8', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1, ['morphine'] = 2}},
            }
        },
        [`WEAPON_VINTAGEPISTOL`] = {
            injuries = {
                [1] = {label = 'Small Caliber Wound', color = 'red.5', items = {['tourniquet'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [3] = {label = 'Caliber Wound', color = 'red.6', items = {['bandage'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1, ['morphine'] = 1}},
                [5] = {label = 'Large Caliber Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['morphine'] = 2}},
                [7] = {label = 'Heavy Bleeding Wound', color = 'red.8', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1, ['morphine'] = 2}},
            }
        },
        [`WEAPON_SNSPISTOL_MK2`] = {
            injuries = {
                [1] = {label = 'Small Caliber Wound', color = 'red.5', items = {['tourniquet'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [3] = {label = 'Caliber Wound', color = 'red.6', items = {['bandage'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1, ['morphine'] = 1}},
                [5] = {label = 'Large Caliber Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['morphine'] = 2}},
                [7] = {label = 'Heavy Bleeding Wound', color = 'red.8', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1, ['morphine'] = 2}},
            }
        },
        [`WEAPON_PISTOL50`] = {
            injuries = {
                [1] = {label = 'Small Caliber Wound', color = 'red.5', items = {['tourniquet'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [3] = {label = 'Caliber Wound', color = 'red.6', items = {['bandage'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1, ['morphine'] = 1}},
                [5] = {label = 'Large Caliber Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['morphine'] = 2}},
                [7] = {label = 'Heavy Bleeding Wound', color = 'red.8', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1, ['morphine'] = 2}},
            }
        },
        [`WEAPON_SNSPISTOL`] = {
            injuries = {
                [1] = {label = 'Small Caliber Wound', color = 'red.5', items = {['tourniquet'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [3] = {label = 'Caliber Wound', color = 'red.6', items = {['bandage'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1, ['morphine'] = 1}},
                [5] = {label = 'Large Caliber Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['morphine'] = 2}},
                [7] = {label = 'Heavy Bleeding Wound', color = 'red.8', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1, ['morphine'] = 2}},
            }
        },
        [`WEAPON_PISTOL_MK2`] = {
            injuries = {
                [1] = {label = 'Small Caliber Wound', color = 'red.5', items = {['tourniquet'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [3] = {label = 'Caliber Wound', color = 'red.6', items = {['bandage'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1, ['morphine'] = 1}},
                [5] = {label = 'Large Caliber Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['morphine'] = 2}},
                [7] = {label = 'Heavy Bleeding Wound', color = 'red.8', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1, ['morphine'] = 2}},
            }
        },
        [`WEAPON_HEAVYPISTOL`] = {
            injuries = {
                [1] = {label = 'Small Caliber Wound', color = 'red.5', items = {['tourniquet'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [3] = {label = 'Caliber Wound', color = 'red.6', items = {['bandage'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1, ['morphine'] = 1}},
                [5] = {label = 'Large Caliber Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['morphine'] = 2}},
                [7] = {label = 'Heavy Bleeding Wound', color = 'red.8', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1, ['morphine'] = 2}},
            }
        },
        [`WEAPON_APPISTOL`] = {
            injuries = {
                [1] = {label = 'Small Caliber Wound', color = 'red.5', items = {['tourniquet'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [3] = {label = 'Caliber Wound', color = 'red.6', items = {['bandage'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1, ['morphine'] = 1}},
                [5] = {label = 'Large Caliber Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['morphine'] = 2}},
                [7] = {label = 'Heavy Bleeding Wound', color = 'red.8', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1, ['morphine'] = 2}},
            }
        },
        [`WEAPON_SMG`] = {
            injuries = {
                [1] = {label = 'Light SMG Wound', color = 'red.6', items = {['tourniquet'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [5] = {label = 'SMG Wound', color = 'red.7', items = {['bandage'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [7] = {label = 'Multiple SMG Wounds', color = 'red.8', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1}},
                [10] = {label = 'Critical SMG Trauma', color = 'red.9', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1}},
                [15] = {label = 'SMG Arterial Damage', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1}},
            }
        },
        [`WEAPON_COMBATPDW`] = {
            injuries = {
                [1] = {label = 'Light SMG Wound', color = 'red.6', items = {['tourniquet'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [5] = {label = 'SMG Wound', color = 'red.7', items = {['bandage'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [7] = {label = 'Multiple SMG Wounds', color = 'red.8', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1}},
                [10] = {label = 'Critical SMG Trauma', color = 'red.9', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1}},
                [15] = {label = 'SMG Arterial Damage', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1}},
            }
        },
        [`WEAPON_MICROSMG`] = {
            injuries = {
                [1] = {label = 'Light SMG Wound', color = 'red.6', items = {['tourniquet'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [5] = {label = 'SMG Wound', color = 'red.7', items = {['bandage'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [7] = {label = 'Multiple SMG Wounds', color = 'red.8', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1}},
                [10] = {label = 'Critical SMG Trauma', color = 'red.9', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1}},
                [15] = {label = 'SMG Arterial Damage', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1}},
            }
        },
        [`WEAPON_TECPISTOL`] = {
            injuries = {
                [1] = {label = 'Light SMG Wound', color = 'red.6', items = {['tourniquet'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [5] = {label = 'SMG Wound', color = 'red.7', items = {['bandage'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [7] = {label = 'Multiple SMG Wounds', color = 'red.8', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1}},
                [10] = {label = 'Critical SMG Trauma', color = 'red.9', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1}},
                [15] = {label = 'SMG Arterial Damage', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1}},
            }
        },
        [`WEAPON_MINISMG`] = {
            injuries = {
                [1] = {label = 'Light SMG Wound', color = 'red.6', items = {['tourniquet'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [5] = {label = 'SMG Wound', color = 'red.7', items = {['bandage'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [7] = {label = 'Multiple SMG Wounds', color = 'red.8', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1}},
                [10] = {label = 'Critical SMG Trauma', color = 'red.9', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1}},
                [15] = {label = 'SMG Arterial Damage', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1}},
            }
        },
        [`WEAPON_MACHINEPISTOL`] = {
            injuries = {
                [1] = {label = 'Light SMG Wound', color = 'red.6', items = {['tourniquet'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [5] = {label = 'SMG Wound', color = 'red.7', items = {['bandage'] = 1, ['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [7] = {label = 'Multiple SMG Wounds', color = 'red.8', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1}},
                [10] = {label = 'Critical SMG Trauma', color = 'red.9', items = {['suture_kit'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1}},
                [15] = {label = 'SMG Arterial Damage', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 1, ['medical_kit'] = 1}},
            }
        },
        [`WEAPON_CARBINERIFLE`] = {
            injuries = {
                [1] = {label = 'Rifle Graze', color = 'red.6', items = {['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [4] = {label = 'Rifle Entry Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_250'] = 1, ['medical_kit'] = 1}},
                [7] = {label = 'Rifle Exit Wound', color = 'red.8', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_250'] = 1, ['medical_kit'] = 1}},
                [9] = {label = 'High Velocity Impact', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 1, ['advanced_medical_kit'] = 1}},
                [12] = {label = 'Rifle Organ Damage', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 2, ['advanced_medical_kit'] = 1}},
            }
        },
        [`WEAPON_ASSAULTRIFLE_MK2`] = {
            injuries = {
                [1] = {label = 'Rifle Graze', color = 'red.6', items = {['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [4] = {label = 'Rifle Entry Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_250'] = 1, ['medical_kit'] = 1}},
                [7] = {label = 'Rifle Exit Wound', color = 'red.8', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_250'] = 1, ['medical_kit'] = 1}},
                [9] = {label = 'High Velocity Impact', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 1, ['advanced_medical_kit'] = 1}},
                [12] = {label = 'Rifle Organ Damage', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 2, ['advanced_medical_kit'] = 1}},
            }
        },
        [`WEAPON_ADVANCEDRIFLE`] = {
            injuries = {
                [1] = {label = 'Rifle Graze', color = 'red.6', items = {['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [4] = {label = 'Rifle Entry Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_250'] = 1, ['medical_kit'] = 1}},
                [7] = {label = 'Rifle Exit Wound', color = 'red.8', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_250'] = 1, ['medical_kit'] = 1}},
                [9] = {label = 'High Velocity Impact', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 1, ['advanced_medical_kit'] = 1}},
                [12] = {label = 'Rifle Organ Damage', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 2, ['advanced_medical_kit'] = 1}},
            }
        },
        [`WEAPON_ASSAULTRIFLE`] = {
            injuries = {
                [1] = {label = 'Rifle Graze', color = 'red.6', items = {['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [4] = {label = 'Rifle Entry Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_250'] = 1, ['medical_kit'] = 1}},
                [7] = {label = 'Rifle Exit Wound', color = 'red.8', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_250'] = 1, ['medical_kit'] = 1}},
                [9] = {label = 'High Velocity Impact', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 1, ['advanced_medical_kit'] = 1}},
                [12] = {label = 'Rifle Organ Damage', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 2, ['advanced_medical_kit'] = 1}},
            }
        },
        [`WEAPON_TACTICALRIFLE`] = {
            injuries = {
                [1] = {label = 'Rifle Graze', color = 'red.6', items = {['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [4] = {label = 'Rifle Entry Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_250'] = 1, ['medical_kit'] = 1}},
                [7] = {label = 'Rifle Exit Wound', color = 'red.8', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_250'] = 1, ['medical_kit'] = 1}},
                [9] = {label = 'High Velocity Impact', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 1, ['advanced_medical_kit'] = 1}},
                [12] = {label = 'Rifle Organ Damage', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 2, ['advanced_medical_kit'] = 1}},
            }
        },
        [`WEAPON_CARBINERIFLE_MK2`] = {
            injuries = {
                [1] = {label = 'Rifle Graze', color = 'red.6', items = {['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [4] = {label = 'Rifle Entry Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_250'] = 1, ['medical_kit'] = 1}},
                [7] = {label = 'Rifle Exit Wound', color = 'red.8', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_250'] = 1, ['medical_kit'] = 1}},
                [9] = {label = 'High Velocity Impact', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 1, ['advanced_medical_kit'] = 1}},
                [12] = {label = 'Rifle Organ Damage', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 2, ['advanced_medical_kit'] = 1}},
            }
        },
        [`WEAPON_SHOTGUN`] = {
            injuries = {
                [1] = {label = 'Shotgun Pellet Wound', color = 'red.6', items = {['suture_kit'] = 1, ['blood_bag_250'] = 1}},
                [2] = {label = 'Shotgun Spread Wound', color = 'red.7', items = {['suture_kit'] = 1, ['blood_bag_250'] = 1, ['medical_kit'] = 1}},
                [4] = {label = 'Shotgun Blast Trauma', color = 'red.8', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_250'] = 1, ['medical_kit'] = 1}},
                [6] = {label = 'Close Range Devastation', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 1, ['advanced_medical_kit'] = 1}},
                [8] = {label = 'Shotgun Critical Trauma', color = 'red.9', items = {['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 2, ['advanced_medical_kit'] = 1}},
            }
        },
        [`WEAPON_SNIPER`] = {
            injuries = {
                [1] = {label = 'Sniper Graze', color = 'red.7', items = {['bandage'] = 2, ['advanced_medical_kit'] = 1}},
                [2] = {label = 'High Caliber Impact', color = 'red.8', items = {['bandage'] = 3, ['suture_kit'] = 1, ['morphine'] = 1, ['blood_bag_250'] = 1}},
                [3] = {label = 'Armor Piercing Wound', color = 'red.9', items = {['bandage'] = 4, ['suture_kit'] = 1, ['cyclonamine'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 1}},
                [4] = {label = 'Devastating Impact', color = 'red.9', items = {['bandage'] = 4, ['suture_kit'] = 2, ['cyclonamine'] = 1, ['adrenaline'] = 1, ['blood_bag_500'] = 1}},
                [5] = {label = 'Critical Sniper Trauma', color = 'red.9', items = {['bandage'] = 4, ['suture_kit'] = 1, ['cyclonamine'] = 1, ['morphine'] = 1, ['morphine'] = 1, ['blood_bag_500'] = 1}},
            }
        },
        [`WEAPON_MACHETE`] = {
            injuries = {
                [1] = {label = 'Machete Slash', color = 'red.6', items = {['bandage'] = 2, ['disinfectant'] = 1}},
                [3] = {label = 'Deep Machete Cut', color = 'red.7', items = {['bandage'] = 2, ['disinfectant'] = 1, ['suture_kit'] = 1}},
                [5] = {label = 'Severed Muscle', color = 'red.8', items = {['bandage'] = 2, ['suture_kit'] = 1, ['tourniquet'] = 1}},
            }
        },
        [`WEAPON_CROWBAR`] = {
            injuries = {
                [1] = {label = 'Blunt Force Bruise', color = 'grape.6', items = {['bandage'] = 1, ['ointment'] = 1, ['icepack'] = 1}},
                [2] = {label = 'Crowbar Laceration', color = 'red.6', items = {['bandage'] = 2, ['disinfectant'] = 1}},
                [4] = {label = 'Bone Fracture', color = 'red.8', items = {['bandage'] = 3, ['advanced_medical_kit'] = 2}},
                [6] = {label = 'Compound Fracture', color = 'red.9', items = {['bandage'] = 3, ['advanced_medical_kit'] = 2, ['morphine'] = 1, ['adrenaline'] = 1}},
                [8] = {label = 'Severe Head Trauma', color = 'red.9', items = {['bandage'] = 3, ['advanced_medical_kit'] = 1, ['morphine'] = 2, ['suture_kit'] = 1}},
            }
        },
        [`WEAPON_WRENCH`] = {
            injuries = {
                [1] = {label = 'Blunt Force Bruise', color = 'grape.6', items = {['bandage'] = 1, ['ointment'] = 1, ['icepack'] = 1}},
                [2] = {label = 'Wrench Laceration', color = 'red.6', items = {['bandage'] = 2, ['disinfectant'] = 1}},
                [4] = {label = 'Bone Fracture', color = 'red.8', items = {['bandage'] = 3, ['advanced_medical_kit'] = 2}},
                [6] = {label = 'Compound Fracture', color = 'red.9', items = {['bandage'] = 3, ['advanced_medical_kit'] = 2, ['morphine'] = 1, ['adrenaline'] = 1}},
                [8] = {label = 'Severe Head Trauma', color = 'red.9', items = {['bandage'] = 3, ['advanced_medical_kit'] = 1, ['morphine'] = 2, ['suture_kit'] = 1}},
            }
        },
        [`WEAPON_HAMMER`] = {
            injuries = {
                [1] = {label = 'Blunt Force Bruise', color = 'grape.6', items = {['bandage'] = 1, ['ointment'] = 1, ['icepack'] = 1}},
                [2] = {label = 'Hammer Laceration', color = 'red.6', items = {['bandage'] = 2, ['disinfectant'] = 1}},
                [4] = {label = 'Bone Fracture', color = 'red.8', items = {['bandage'] = 3, ['advanced_medical_kit'] = 2}},
                [6] = {label = 'Compound Fracture', color = 'red.9', items = {['bandage'] = 3, ['advanced_medical_kit'] = 2, ['morphine'] = 1, ['adrenaline'] = 1}},
                [8] = {label = 'Severe Head Trauma', color = 'red.9', items = {['bandage'] = 3, ['advanced_medical_kit'] = 1, ['morphine'] = 2, ['suture_kit'] = 1}},
            }
        },
        [`WEAPON_DAGGER`] = {
            injuries = {
                [1] = {label = 'Knife Small Cut', color = 'grape.6', items = {['disinfectant'] = 1, ['gauze'] = 1, ['bandage'] = 1}},
                [2] = {label = 'Knife Minor Cut', color = 'red.6', items = { ['disinfectant'] = 1, ['gauze'] = 2, ['bandage'] = 1}},
                [3] = {label = 'Knife Deep Cut', color = 'red.7', items = {['disinfectant'] = 1, ['suture_kit'] = 1, ['medical_kit'] = 1, ['bandage'] = 1}},
                [4] = {label = 'Stab Wound', color = 'red.8', items = {['suture_kit'] = 2, ['advanced_medical_kit'] = 1, ['bandage'] = 2}},
                [5] = {label = 'Severed Artery', color = 'red.9', items = {['gauze'] = 2, ['blood_bag_250'] = 1, ['suture_kit'] = 1, ['advanced_medical_kit'] = 1}},
                [6] = {label = 'Critical Laceration', color = 'red.9', items = {['gauze'] = 2, ['blood_bag_500'] = 1, ['suture_kit'] = 1, ['advanced_medical_kit'] = 1}},
            }
        },
        [`WEAPON_BATTLEAXE`] = {
            injuries = {
                [1] = {label = 'Blunt Force Bruise', color = 'grape.6', items = {['bandage'] = 1, ['ointment'] = 1, ['icepack'] = 1}},
                [2] = {label = 'Axe Laceration', color = 'red.6', items = {['bandage'] = 2, ['disinfectant'] = 1}},
                [4] = {label = 'Bone Fracture', color = 'red.8', items = {['bandage'] = 3, ['advanced_medical_kit'] = 2}},
                [6] = {label = 'Compound Fracture', color = 'red.9', items = {['bandage'] = 3, ['advanced_medical_kit'] = 2, ['morphine'] = 1, ['adrenaline'] = 1}},
                [8] = {label = 'Severe Head Trauma', color = 'red.9', items = {['bandage'] = 3, ['advanced_medical_kit'] = 1, ['morphine'] = 2, ['suture_kit'] = 1}},
            }
        },
        [`WEAPON_BAT`] = {
            injuries = {
                [1] = {label = 'Bat Bruise', color = 'grape.6', items = {['bandage'] = 1, ['icepack'] = 1}},
                [2] = {label = 'Bat Welt', color = 'red.6', items = {['bandage'] = 2, ['icepack'] = 1}},
                [3] = {label = 'Rib Fracture', color = 'red.7', items = {['bandage'] = 3, ['advanced_medical_kit'] = 1}},
                [4] = {label = 'Multiple Fractures', color = 'red.8', items = {['bandage'] = 4, ['advanced_medical_kit'] = 2, ['splint'] = 1}},
                [5] = {label = 'Severe Blunt Trauma', color = 'red.9', items = {['bandage'] = 5, ['advanced_medical_kit'] = 3, ['blood_bag_250'] = 1}},
            }
        },
        [`WEAPON_HAMMER`] = {
            injuries = {
                [1] = {label = 'Hammer Bruise', color = 'grape.6', items = {['bandage'] = 1, ['icepack'] = 1}},
                [2] = {label = 'Hammer Laceration', color = 'red.6', items = {['bandage'] = 2}},
                [3] = {label = 'Crushed Bone', color = 'red.8', items = {['bandage'] = 3, ['advanced_medical_kit'] = 1, ['splint'] = 1}},
                [4] = {label = 'Shattered Bone', color = 'red.9', items = {['bandage'] = 4, ['advanced_medical_kit'] = 1, ['suture_kit'] = 1}},
                [5] = {label = 'Pulverized Trauma', color = 'red.9', items = {['bandage'] = 4, ['advanced_medical_kit'] = 1, ['blood_bag_250'] = 1, ['suture_kit'] = 2}},
            }
        },
        [`WEAPON_EXPLOSION`] = {
            injuries = {
                [1] = {label = 'Blast Bruise', color = 'red.6', items = {['bandage'] = 2, ['ointment'] = 1}},
                [2] = {label = 'Shrapnel Wound', color = 'red.7', items = {['bandage'] = 3, ['suture_kit'] = 1, ['ointment'] = 1}},
                [3] = {label = 'Blast Burns', color = 'red.8', items = {['bandage'] = 3, ['advanced_medical_kit'] = 1, ['ointment'] = 2}},
                [4] = {label = 'Multiple Shrapnel', color = 'red.9', items = {['bandage'] = 3, ['suture_kit'] = 2, ['blood_bag_250'] = 1}},
                [5] = {label = 'Catastrophic Blast Injury', color = 'red.9', items = {['ointment'] = 3, ['suture_kit'] = 1, ['bandage'] = 1, ['gauze'] = 1}},
            }
        },
        [`WEAPON_FIRE`] = {
            injuries = {
                [1] = {label = 'Minor Burn', color = 'orange.6', items = {['ointment'] = 1}},
                [2] = {label = 'First Degree Burn', color = 'orange.7', items = {['bandage'] = 1, ['ointment'] = 2}},
                [3] = {label = 'Second Degree Burn', color = 'red.7', items = {['bandage'] = 2, ['advanced_medical_kit'] = 1, ['ointment'] = 3}},
                [4] = {label = 'Third Degree Burn', color = 'red.9', items = {['bandage'] = 3, ['advanced_medical_kit'] = 2, ['ointment'] = 4, ['morphine'] = 1}},
                [5] = {label = 'Severe Burns', color = 'red.9', items = {['bandage'] = 3, ['advanced_medical_kit'] = 3, ['ointment'] = 5, ['suture_kit'] = 1, ['morphine'] = 2}},
            }
        },
        [`WEAPON_FALL`] = {
            injuries = {
                [1] = {label = 'Scraped', color = 'grape.6', items = {['bandage'] = 1, ['disinfectant'] = 1}},
                [2] = {label = 'Sprained', color = 'red.6', items = {['bandage'] = 2, ['icepack'] = 1}},
                [3] = {label = 'Broken', color = 'red.7', items = {['bandage'] = 3, ['advanced_medical_kit'] = 1, ['splint'] = 1}},
                [4] = {label = 'Multiple Fractures', color = 'red.8', items = {['bandage'] = 3, ['advanced_medical_kit'] = 2, ['splint'] = 2}},
                [5] = {label = 'Spinal Injury', color = 'red.9', items = {['bandage'] = 3, ['advanced_medical_kit'] = 1, ['blood_bag_500'] = 1, ['suture_kit'] = 2, ['morphine'] = 2}},
            }
        },
        -- damages from vehicle
        [-1553120962] = {
            injuries = {
                [1] = {label = 'Road Rash', color = 'red.6', items = {['bandage'] = 2, ['disinfectant'] = 1}},
                [2] = {label = 'Impact Bruising', color = 'red.7', items = {['bandage'] = 3, ['icepack'] = 2}},
                [3] = {label = 'Broken Ribs', color = 'red.8', items = {['bandage'] = 1, ['advanced_medical_kit'] = 2, ['splint'] = 1}},
                [4] = {label = 'Internal Bleeding', color = 'red.9', items = {['morphine'] = 2, ['blood_bag_250'] = 1, ['suture_kit'] = 1}},
                [5] = {label = 'Massive Trauma', color = 'red.9', items = {['morphine'] = 2, ['blood_bag_500'] = 1, ['suture_kit'] = 1}},
            }
        },
    }
}

---@class Config.Pulse
---@field enabled boolean [enable pulse feature?]
---@field minPulse number [default minimum pulse value]
---@field maxPulse number [default maximum pulse value]
---@field critical table {enabled: boolean, chance: number, requiredInjuries: number, pulse: table<number>} [critical pulse settings]
--- Info: Pulse will decrease when player get injuries and increase when player heal injuries
--- Info: When player is in death/bleeding state there is a chance to get critical pulse value
Config.Pulse = {
    enabled = true,
    minPulse = 70, 
    maxPulse = 200,
    critical = {
        enabled = true,
        chance = 10, -- 10% chance to get critical pulse when in death/bleeding state
        requiredInjuries = 5, -- required number of injuries to get critical pulse
        pulse = {35, 50}, -- pulse value when critical [script will choose 35 or 50]
    }
}

---@class Config.Temperature
---@field enabled boolean [enable temperature feature?]
---@field minTemperature number [minimum temperature]
---@field maxTemperature number [maximum temperature]
---@field items table<string, number> [list of items that can affect temperature and their effect value]
---@field critical table {enabled: boolean, chance: number, requiredInjuries: number, temperature: table<number>} [critical temperature settings]
--- Info: Temperature will decrease when player get cold items and increase when player get hot items
--- Info: When player is in death/bleeding state there is a chance to get critical temperature value
Config.Temperature = {
    enabled = true,
    minTemperature = 36, -- minimum temperature
    maxTemperature = 38, -- maximum temperature
    items = {
        ['icepack'] = -0.5, -- icepack will reduce temperature by 0.5
        ['antipyretics'] = 0.5, -- antipyretics will increase temperature by 0.5
    },
    critical = {
        enabled = true,
        chance = 10, -- 10% chance to get critical temperature when in death/bleeding state
        requiredInjuries = 10, -- required number of injuries to get critical temperature
        temperature = {32, 41}, -- temperature value when critical [script will choose 34.0 or 42.0]
    }
}

---@class Config.Defibrilator
---@field enabled boolean [enable defibrilator feature?]
---@field allowedJobs table<string> [which jobs are allowed to use defibrilator]
---@field propModel string [defibrilator prop model]
---@field onUse function(targetId: number) [this will execute when defibrilator is used on some player, targetId = player id of target]
Config.Defibrilator = {
    enabled = true,
    allowedJobs = {'ambulance'},
    propModel = 'lifepak15',
    onUse = function(targetId)
        -- this will execute when defibrilator is used on some player
        -- targetId = player id of target
        if Bridge.Progress.StartCircle({
            duration = 5000,
            label = locale('preparing_defibrilator'),
            position = 'bottom',
            canCancel = false
        }) then
            local result = lib.skillCheck({'easy', 'medium', 'hard'})
            return result
        end
    end
}

---@class Config.BodyBag
---@field enabled: boolean [enable body bag feature?]
---@field respawnPlayer: boolean [option to respawn player at hospital in body bag for medics?]
---@field dropItems: boolean [drop items on ground when player is respawned in body bag?]
---@field prop: {model: string, coords: vec3, rot: vec3} [body bag prop settings]
Config.BodyBag = {
    enabled = true,
    respawnPlayer = true,
    dropItems = true, -- drop items on ground when player is respawned in body bag
    prop = {
        model = 'xm_prop_body_bag',
        coords = vec3(-0.4, -0.13, -0.14),
        rot = vec3(-94.32, 93.43, 114.67)
    }
}

---@class Config.Stretcher
---@field enabled boolean [enable stretcher feature?]
---@field useDetachTarget boolean [use target to detach stretcher? only for ox_target, false = text ui]
---@field anims table {carry: {dict: string, clip: string, flag: number}, lay: {dict: string, clip: string, flag: number}} [stretcher animations]
---@field prop {model: string, foldModel: string, coords: vec3, rot: vec3, bone: number} [stretcher prop settings]
---@field vehicleModels table<integer, {coords: vec3, rot: vec3}> [list of vehicle models that can store stretcher and their coords/rot settings]
--- Info: You can add your custom vehicle models to this list
Config.Stretcher = {
    enabled = true,
    useDetachTarget = false,
    vehicleDistance = 7.0, -- max distance (m) between the medic and the ambulance to put the stretcher in it (the option only shows inside this range)
    anims = {
        carry = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        lay = { dict = 'anim@gangops@morgue@table@', clip = 'body_search', flag = 1 }
    },
    prop = {
        model = 'strykergurney',
        foldModel = 'loweredstrykergurney',
        coords = vec3(1.58, -0.08, -0.17),
        rot = vec3(81.91, 10.4, -143.3),
        bone = 18905 -- left hand
    },
    vehicleModels = {
        [`ambulance`] = {
            -- left/right | forward/back | up/down
            coords = vec3(0.0, -3.25, -0.25),
            rot = vec3(0.0, 0.0, 0.0)
        },
        [`maverick`] = {
            coords = vec3(0.0, -0.15, -0.45),
            rot = vec3(0.0, 0.0, 0.0)
        }
    },
}

---@class Config.Radial
---@field enabled boolean [enable radial menu feature?]
---@field requireDuty boolean [require to be on duty to see menu?]
---@field items table<{id: string, icon: string, label: string, onSelect: function}> [list of radial items]
--- Info: Our script use ox_lib radial menu!
Config.Radial = {
    enabled = true,
    requireDuty = true, -- require to be on duty to see menu?
    items = {
        {
            id = 'emsTablet',
            icon = 'tablet',
            label = locale('tablet'),
            onSelect = function()
                if GetResourceState('p_emsmdt') == 'started' then
                    exports['p_emsmdt']:OpenMDT()
                elseif GetResourceState('piotreq_gmt') == 'started' then
                    TriggerEvent('piotreq_gmt:OpenGMT')
                elseif GetResourceState('tk_mdt') == 'started' then
                    exports['tk_mdt']:openUI('ambulance')
                elseif GetResourceState('lb-tablet') == 'started' then
                    TriggerEvent('tablet:toggleOpen')
                elseif GetResourceState('kartik-mdt') == 'started' then
                    exports['kartik-mdt']:openMDT()
                elseif GetResourceState('qf_mdt') == 'started' then
                    exports['qf_mdt']:OpenMDT()
                else
                    lib.print.error('You are not using supported MDT! Add it in config.lua')
                end
            end
        },
        {
            id = 'emsDispatch',
            icon = 'tablet',
            label = locale('dispatch'),
            onSelect = function()
                -- p_emsmdt keeps its dispatch inside the MDT
                if GetResourceState('p_emsmdt') == 'started' then
                    exports['p_emsmdt']:OpenMDT()
                    return
                end

                if GetResourceState('piotreq_gmt') == 'started' then
                    exports['piotreq_gmt']:OpenDispatch()
                    return
                end

                if Bridge.Dispatch and Bridge.Dispatch.Open then
                    Bridge.Dispatch.Open()
                else
                    Alerts:open()
                end
            end
        },
        {
            id = 'emsTerminal',
            icon = 'tablet',
            label = locale('set_terminal'),
            onSelect = function()
                TV:terminal()
            end
        },
        {
            id = 'emsInsurance',
            icon = 'hospital-user',
            label = locale('check_insurance'),
            onSelect = function()
                local plyId, plyPed, _ = lib.getClosestPlayer(GetEntityCoords(cache.ped), 4.0, false)
                if not plyPed or plyPed == 0 then
                    Bridge.Notify.showNotify(locale('no_players'), 'error')
                    return
                end
                
                if Bridge.Progress.Start({
                    duration = 10000,
                    label = locale('checking_insurance'),
                    canCancel = true,
                    anim = {dict = 'amb@code_human_in_bus_passenger_idles@female@tablet@idle_a', clip = 'idle_a', flag = 49},
                    prop = {model = 'prop_cs_tablet', pos = vec3(0.0, 0.0, -0.02), rot = vec3(0.0, 0.0, 0.0)}
                }) then
                    local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(plyPed))
                    TriggerServerEvent('p_ambulancejob/server/insurance/check', targetId)
                end
            end
        }
    }
}

---@class Config.Radio
---@field enabled boolean [enable radio feature?]
---@field channels table<{label: string, channel: number, jobs: string[]}> [list of radio channels]
--- Info: You can add your custom radio channels to this list
--- Info: This feature require pma-voice resource [its not custom radio, its as option in radial menu!]
Config.Radio = {
    enabled = true,
    channels = {
        {label = '#1 EMS', channel = 1, jobs = {'ambulance'}},
        {label = '#2 EMS', channel = 2, jobs = {'ambulance'}},
        {label = '#3 EMS', channel = 3, jobs = {'ambulance'}},
        {label = '#4 EMS', channel = 4, jobs = {'ambulance'}},
        {label = '#5 EMS', channel = 5, jobs = {'ambulance'}}
    }
}

--- Cache System for Interactions [do not touch this!]
Cache = {
    policeJob = GetResourceState('p_policejob') ~= 'missing',
    closestVeh = nil,
    players = {}
}

---@class Config.Interactions
---@field enabled boolean [enable interactions feature?]
---@field options table<string, Interaction> [list of interactions]

---@class Interaction
---@field type string ['player' or 'vehicle']
---@field label string [display name of interaction]
---@field icon string [icon for interaction]
---@field distance number [max distance to interact]
---@field jobs string[] [which jobs are allowed to see this interaction]
---@field onSelect function [this will execute when interaction is selected]
---@field canInteract? function [if this function return false, interaction will be hidden]
Config.Interactions = {
    enabled = true,
    playerBlood = {
        enabled = true, -- enabled option to take player blood?
        healthToRemove = 20, -- how much health to remove when taking blood [max is 200]
        cooldownPerPlayer = 10, -- in minutes
        doubleCooldown = true -- if true, taking 500ml blood will set cooldown 2x longer
    },
    options = {
        ['openHealingMenu'] = {
            type = 'player',
            label = locale('heal_player'),
            icon = 'fas fa-suitcase-medical',
            distance = 2.0,
            jobs = {'ambulance'},
            onSelect = function(data)
                local entity = type(data) == 'number' and data or data.entity
                local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(entity))
                Damages:menu(targetId)
            end,
            canInteract = function(entity)
                return Death.deathType == "none"
            end
        },
        ['checkPlayerInsurance'] = {
            type = 'player',
            label = locale('check_insurance'),
            icon = 'fas fa-file-medical',
            distance = 2.0,
            jobs = {'ambulance'},
            onSelect = function(data)
                if Bridge.Progress.Start({
                    duration = 10000,
                    label = locale('checking_insurance'),
                    canCancel = true,
                    anim = {dict = 'amb@code_human_in_bus_passenger_idles@female@tablet@idle_a', clip = 'idle_a', flag = 49},
                    prop = {model = 'prop_cs_tablet', pos = vec3(0.0, 0.0, -0.02), rot = vec3(0.0, 0.0, 0.0)}
                }) then
                    local entity = type(data) == 'number' and data or data.entity
                    local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(entity))
                    TriggerServerEvent('p_ambulancejob/server/insurance/check', targetId)
                end
            end,
            canInteract = function(entity)
                return Death.deathType == "none"
            end
        },
        ['putPlayerInVehicle'] = {
            type = 'player',
            label = locale('put_in_vehicle'),
            icon = 'fas fa-car',
            distance = 2.0,
            jobs = {'ambulance'},
            onSelect = function(data, seat)
                local entity = type(data) == 'number' and data or data.entity
                local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(entity))
                TriggerServerEvent('p_ambulancejob/server/interactions/putInPlayer', {seat = seat, player = targetId})
            end,
            canInteract = function(entity, seat)
                -- to avoid duplicated options from both jobs :)
                if Cache.policeJob then
                    return false
                end

                if Death.deathType ~= "none" then
                    return false
                end

                if not Cache.closestVeh or Cache.closestVeh.time < GetGameTimer() then
                    local vehicle, coords = lib.getClosestVehicle(GetEntityCoords(cache.ped), 4.0, false)
                    if vehicle and vehicle ~= 0 then
                        if IsVehicleSeatFree(vehicle, seat) and NetworkGetEntityIsNetworked(vehicle) then
                            Cache.closestVeh = {entity = vehicle, time = GetGameTimer() + 3000}
                        else
                            Cache.closestVeh = {entity = nil, time = GetGameTimer() + 1000}
                        end
                    else
                        Cache.closestVeh = {entity = nil, time = GetGameTimer() + 1000}
                    end
                end

                if not Cache.closestVeh or not Cache.closestVeh.entity then
                    return false
                end

                local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(entity))
                return PlayerStateCache[targetId]?.isDead
            end,
        },
        ['takeOutPlayerVehicle'] = {
            type = 'vehicle',
            label = locale('take_out_vehicle'),
            icon = 'fas fa-car',
            distance = 3.0,
            jobs = {'ambulance'},
            onSelect = function(data, seat)
                local entity = type(data) == 'number' and data or data.entity
                local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(GetPedInVehicleSeat(entity, seat)))
                TriggerServerEvent('p_ambulancejob/server/interactions/takeOutPlayer', {seat = seat, player = targetId})
            end,
            canInteract = function(entity, seat)
                if Cache.policeJob or Death.deathType ~= "none" then
                    return false
                end

                local seatPed = GetPedInVehicleSeat(entity, seat)
                if not seatPed or seatPed == 0 or not IsPedAPlayer(seatPed) then
                    return false
                end
                
                local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(seatPed))
                return PlayerStateCache[targetId]?.isDead
            end
        },
        ['takePlayerBlood'] = {
            type = 'player',
            label = locale('collect_player_blood'),
            icon = 'fas fa-eye-dropper',
            distance = 3.0,
            jobs = {'ambulance'},
            onSelect = function(data)
                local entity = type(data) == 'number' and data or data.entity
                local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(entity))
                local function takePlayerBlood(amount)
                    if Bridge.Progress.Start({
                        duration = amount == 250 and 5000 or 10000,
                        label = locale('collecting_blood'),
                        canCancel = true,
                        anim = {dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinic_loop_mechandplayer', flag = 49},
                        prop = {model = 'prop_syringe_01', pos = vec3(0.04, 0.04, 0.0), rot = vec3(125.44, 0.0, 0.0), bone = 6286}
                    }) then
                        TriggerServerEvent('p_ambulancejob/server/interactions/takeBlood', targetId, amount)
                    end
                end
                lib.registerContext({
                    id = 'take_player_blood_menu',
                    title = locale('take_player_blood_menu'),
                    options = {
                        {
                            title = locale('take_250ml_blood'),
                            description = locale('take_250ml_blood_desc'),
                            icon = 'fas fa-eye-dropper',
                            onSelect = function()
                                takePlayerBlood(250)
                            end
                        },
                        {
                            title = locale('take_500ml_blood'),
                            description = locale('take_500ml_blood_desc'),
                            icon = 'fas fa-eye-dropper',
                            onSelect = function()
                                takePlayerBlood(500)
                            end
                        },
                    }
                })
                lib.showContext('take_player_blood_menu')
            end,
            canInteract = function(entity)
                if not Config.Interactions.playerBlood.enabled or Death.deathType ~= "none" then
                    return false
                end

                local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(entity))
                return not PlayerStateCache[targetId]?.isDead
            end,
        },
        ['checkPlayerBlood'] = {
            type = 'player',
            label = locale('check_player_blood'),
            icon = 'fas fa-droplet',
            distance = 3.0,
            jobs = {'ambulance'},
            onSelect = function(data)
                local entity = type(data) == 'number' and data or data.entity
                local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(entity))
                if Bridge.Progress.Start({
                    duration = 4000,
                    label = locale('checking_blood_type'),
                    canCancel = true,
                    anim = {dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinic_loop_mechandplayer', flag = 49},
                    prop = {model = 'prop_syringe_01', pos = vec3(0.04, 0.04, 0.0), rot = vec3(125.44, 0.0, 0.0), bone = 6286}
                }) then
                    local bloodType = lib.callback.await('p_ambulancejob/server/interactions/getBloodType', false, targetId)
                    if bloodType then
                        Bridge.Notify.showNotify(locale('player_blood_type', bloodType), 'success')
                    else
                        Bridge.Notify.showNotify(locale('blood_type_unknown'), 'error')
                    end
                end
            end,
            canInteract = function(entity)
                if not Config.BloodTypes?.enabled or Death.deathType ~= "none" then
                    return false
                end

                return true
            end,
        },
        ['carryPlayer'] = {
            type = 'player',
            label = locale('carry_player'),
            icon = 'fas fa-hands-helping',
            distance = 2.0,
            onSelect = function(data)
                local entity = type(data) == 'number' and data or data.entity
                local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(entity))
                TriggerServerEvent('p_ambulancejob/server/interactions/carryPlayer', targetId)
            end,
            canInteract = function(entity)
                if Cache.policeJob then
                    return false
                end

                return Death.deathType == "none"
            end,
            needConfirm = true, -- require confirmation from other player before executing interaction
            animData = {
                carried = {
                    dict = 'nm',
                    clip = 'firemans_carry',
                    flag = 33,
                    offset = {
                        coords = vector3(0.25, -0.05, 0.63),
                        rotation = vector3(0.25, 0.0, 180.0)
                    }
                },
                carrying = {
                    dict = 'missfinale_c2mcs_1',
                    clip = 'fin_c2_mcs_1_camman',
                    flag = 49
                }
            }
        }
    }
}

---@class Config.GPS
---@field allowedJobs table<string> [which jobs are allowed to use GPS]
Config.GPS = {
    requiredItem = true, -- true = gps will turn off when player remove gps item from inventory
    allowedJobs = {'ambulance'},
    showHeading = true, -- show heading on gps?
    types = {
        ['walk'] = {sprite = 1, color = 1, sirenColor = 63, scale = 1.1},
        ['car'] = {sprite = 56, color = 1, sirenColor = 63, scale = 1.1},
        ['boat'] = {sprite = 755, color = 1, sirenColor = 63, scale = 1.1},
        ['heli'] = {sprite = 43, color = 1, sirenColor = 63, scale = 1.1},
        ['plane'] = {sprite = 758, color = 1, sirenColor = 63, scale = 1.1}
    }
}

---@class Config.Elevators
---@field enabled boolean [enable elevators feature?]
---@field points table<string, ElevPoint> [list of elevator points]

Config.Elevators = {
    enabled = true,
    points = {} -- points are added from thread at top of file
}

---@class Config.Beds
---@field enabled boolean [enable beds feature?]
---@field coords table<vec3> [list of coords where player can lie on bed]
---@field models table<string | number, {offset: vec3, rot: vec3, detach?: vec3}> [list of bed models with their offset and rotation]
---@field detach? vec3 [optional detach position of player from bed, if not set, player will be detached on default offset vec3(0.0, -1.0, 0.0)]
Config.Beds = {
    enabled = true,
    -- useful if bed is not an object
    coords = {
        {
            target = vec3(312.42, -598.66, 42.79), -- target coords where player can lie on bed
            offset = vec4(312.21, -598.91, 43.79, 167.00), -- coords where player will be placed when lying on bed
        }
    },
    models = {
        [`kiiya_pillbox_prop_bed_3`] = {
            offset = vec3(0.0, 0.0, 1.75),
            rot = vec3(-0.05, 0.0, 90.0)
        },
        [`fm_hsp_med_bed_02`] = {
            offset = vec3(0.0, 0.0, 1.25),
            rot = vec3(0.0, 0.0, 270.0)
        },
        [`fm_hsp_med_bed_01`] = {
            offset = vec3(0.0, 0.0, 1.25),
            rot = vec3(0.0, 0.0, 90.0)
        },
        [`wx_hospital_bed`] = {
            offset = vec3(-0.2, 0.0, 1.825),
            rot = vec3(0.0, 0.0, 180.0),
            detach = vec3(0.0, -1.65, 0.0)
        },
        [`promt_hospital_sandy_bed2`] = {
            offset = vec3(-0.2, 0.0, 1.825),
            rot = vec3(0.0, 0.0, 180.0),
            detach = vec3(0.0, -1.65, 0.0)
        },
        [`v_med_bed1`] = {
            offset = vec3(-0.2, 0.0, 1.35),
            rot = vec3(0.0, 0.0, 180.0),
            detach = vec3(0.0, -1.65, 0.0)
        },
        [`5d_pillbox_letto1`] = {
            offset = vec3(-0.2, 0.0, 1.35),
            rot = vec3(0.0, 0.0, 180.0),
            detach = vec3(0.0, -1.65, 0.0)
        },
        [`v_diables_hopital_bed01`] = {
            offset = vec3(-0.2, 0.0, 1.35),
            rot = vec3(0.0, 0.0, 180.0),
            detach = vec3(0.0, -1.65, 0.0)
        },
        [`aldore_hospital_med_bed`] = {
            offset = vec3(-0.2, 0.0, 1.35),
            rot = vec3(0.0, 0.0, 90.0),
            detach = vec3(0.0, -1.65, 0.0)
        }
    },
    anims = {
        {dict = 'missfinale_c1@', clip = 'lying_dead_player0', flag = 1}
    }
}

---@class Config.Outfits
---@field enabled: boolean [enable outfits feature?]
---@field access table<{[jobName]: grade}> [which jobs and grades are allowed to create outfits]
Config.Outfits = {
    enabled = true,
    access = {
        ['ambulance'] = 0
    }
}

---@class Config.Sounds
---@field enabled boolean [enable sounds feature?]
---@field presets table<string, {volume: number [0.0 - 1.0], sounds: table<string>}> [list of sound presets with their volume and sound files]
--- You can use Sounds:play('sound_name', volume) to play a sound, sounds must be in web/sounds folder!
Config.Sounds = {
    enabled = false,
    presets = {
        ['damage'] = {
            volume = 0.1,
            sounds = {'fracture1.wav', 'fracture2.wav'}
        },
        ['heal'] = {
            volume = 0.15,
            sounds = {'inject.wav'}
        },
        ['bleeding'] = {
            volume = 0.15,
            sounds = {'slowheartbeat.wav'}
        },
    }
}

---@class Config.BloodTypes
---@field enabled boolean [enable blood types feature?, true = script will assign blood type to player and blood bags will have blood types]
---@field overwriteQB boolean [set to true if you want to overwrite qb blood types, if false you should set types in qb config]
---@field types string[] [list of blood types available in the server]
---@field compatibility table<string, string[]> [donor blood type -> the blood types that can receive it]
Config.BloodTypes = {
    enabled = true,
    overwriteQB = false,
    types = {'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'},
    compatibility = {
        ['O-']  = {'O-', 'O+', 'A-', 'A+', 'B-', 'B+', 'AB-', 'AB+'},
        ['O+']  = {'O+', 'A+', 'B+', 'AB+'},
        ['A-']  = {'A-', 'A+', 'AB-', 'AB+'},
        ['A+']  = {'A+', 'AB+'},
        ['B-']  = {'B-', 'B+', 'AB-', 'AB+'},
        ['B+']  = {'B+', 'AB+'},
        ['AB-'] = {'AB-', 'AB+'},
        ['AB+'] = {'AB+'},
    },
}

---@class Config.Creator
---@field enabled: boolean [enable creator feature?]
---@field access table<{[jobName]: grade}> [which jobs and grades are allowed to create outfits]
Config.Creator = {
    enabled = true,
    access = {
        ['ambulance'] = 3
    }
}