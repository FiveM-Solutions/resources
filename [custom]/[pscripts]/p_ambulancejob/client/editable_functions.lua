Editable = {}
Editable.playerData = {}
Editable.allJobs = {}

function Editable:getAllJobs()
    -- fill the same table: target options hold a reference to it
    for jobName in pairs(self.allJobs) do
        self.allJobs[jobName] = nil
    end
    for k, v in pairs(Config.Hospitals) do
        for _, jobName in pairs(v.jobs) do
            if not self.allJobs[jobName] then
                self.allJobs[jobName] = 0
            end
        end
    end
    self.jobsLoaded = true
end

-- Waits until the EMS jobs are known, so target options are not registered with an empty job list
function Editable:waitForJobs()
    local timeout = GetGameTimer() + 15000
    while not self.jobsLoaded and GetGameTimer() < timeout do
        Citizen.Wait(100)
    end
    return self.allJobs
end

function Editable:onGarageVehicleCreated(vehicle)
    -- you can implement your own logic here on spawned vehicle garage
end

function Editable:playClothesAnim()
    local animDict = lib.requestAnimDict('clothingtie')
    TaskPlayAnim(cache.ped, animDict, 'try_tie_negative_a', 2.0, 2.0, 2000, 49, 0, false, false, false)
    RemoveAnimDict(animDict)
    Citizen.Wait(1000)
end

function Editable:initRadial()
    if not Config.Radial.enabled then return end

    lib.registerRadial({
        id = 'ambulance_menu',
        items = Config.Radial.items
    })
    self.registeredRadial = true
end

function Editable:initRadio()
    if not Config.Radio.enabled then return end
    local playerJob = Bridge.Framework.fetchPlayerJob()
    if not self.allJobs[playerJob.name] then return end

    local options = {
        { label = locale('off_radio'), icon = 'xmark', onSelect = function() exports['pma-voice']:setRadioChannel(0) end }
    }
    for k, v in pairs(Config.Radio.channels) do
        if lib.table.contains(v.jobs, playerJob.name) then
            options[k + 1] = {
                label = v.label,
                icon = 'walkie-talkie',
                onSelect = function()
                    exports['pma-voice']:setRadioChannel(v.channel)
                end
            }
        end
    end

    lib.registerRadial({
        id = 'ambulance_radio_menu',
        items = options
    })
    lib.addRadialItem({
        {
            id = 'ambulance_radio',
            label = locale('radio'),
            icon = 'walkie-talkie',
            menu = 'ambulance_radio_menu',
        }
    })
end

RegisterNetEvent('p_bridge/client/setPlayerData', function(player)
    local time = GetGameTimer() + 3000
    while not Editable.allJobs do
        Citizen.Wait(100)
        if time < GetGameTimer() then return end
    end

    if not Config.Radial.enabled then return end
    if Editable.allJobs[player?.job?.name] then
        if not Editable.registeredRadial then
            Editable:initRadial()
        end

        lib.addRadialItem({
            {
                id = 'ambulance_job_menu',
                label = locale('job_menu'),
                icon = 'fa-solid fa-briefcase-medical',
                menu = 'ambulance_menu',
            }
        })

        Editable:initRadio()
    else
        lib.removeRadialItem('ambulance_job_menu')
    end
end)

Citizen.CreateThread(function()
    local start = GetGameTimer()
    while not next(Config.Hospitals) and GetGameTimer() - start < 3000 do
        Citizen.Wait(50)
    end
    Editable:getAllJobs()
    local left = 3000 - (GetGameTimer() - start)
    if left > 0 then Citizen.Wait(left) end
    Editable:initRadial()
    Editable:initRadio()
end)