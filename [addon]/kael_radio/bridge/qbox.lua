local isServer = IsDuplicityVersion()
local adapter = {}

if isServer then
    function adapter.init()
        -- Server init
    end

    function adapter.getPlayer(src)
        local qbxPlayer = exports.qbx_core and exports.qbx_core:GetPlayer(src)
        if not qbxPlayer then return nil end

        local data = qbxPlayer.PlayerData or {}
        local charinfo = data.charinfo or {}
        local job = data.job or {}
        local gang = data.gang or {}
        local meta = data.metadata or {}

        local playerObj = {
            source = src,
            identifier = data.citizenid or tostring(src),
            name = (charinfo.firstname and charinfo.lastname) and ('%s %s'):format(charinfo.firstname, charinfo.lastname) or GetPlayerName(src),
            job = {
                name = job.name or 'unemployed',
                grade = (job.grade and job.grade.level) or (type(job.grade) == 'number' and job.grade) or 0,
                label = job.label or 'Unemployed',
                onDuty = job.onduty ~= false,
            },
            gang = {
                name = gang.name or 'none',
                grade = (gang.grade and gang.grade.level) or (type(gang.grade) == 'number' and gang.grade) or 0,
                label = gang.label or 'None',
            },
            isDead = meta.isdead == true or meta.inlaststand == true,
            raw = qbxPlayer
        }

        function playerObj.hasItem(item, count)
            count = count or 1
            if GetResourceState('ox_inventory') == 'started' then
                local itemCount = exports.ox_inventory:GetItemCount(src, item)
                return (itemCount or 0) >= count
            end
            local itemData = qbxPlayer.Functions.GetItemByName(item)
            return itemData and (itemData.amount or itemData.count or 0) >= count
        end

        function playerObj.getItem(item)
            if GetResourceState('ox_inventory') == 'started' then
                local items = exports.ox_inventory:GetInventoryItems(src)
                for _, it in pairs(items or {}) do
                    if it and it.name == item then return it end
                end
                return nil
            end
            return qbxPlayer.Functions.GetItemByName(item)
        end

        function playerObj.addItem(item, count, metadata)
            count = count or 1
            if GetResourceState('ox_inventory') == 'started' then
                return exports.ox_inventory:AddItem(src, item, count, metadata)
            end
            return qbxPlayer.Functions.AddItem(item, count, false, metadata)
        end

        function playerObj.removeItem(item, count)
            count = count or 1
            if GetResourceState('ox_inventory') == 'started' then
                return exports.ox_inventory:RemoveItem(src, item, count)
            end
            return qbxPlayer.Functions.RemoveItem(item, count)
        end

        return playerObj
    end

    function adapter.registerUsableItem(name, cb)
        if GetResourceState('ox_inventory') == 'started' then
            -- Ox handles usable items via exports or item registration
        end
        if exports.qbx_core and exports.qbx_core.CreateUseableItem then
            exports.qbx_core:CreateUseableItem(name, function(source, item)
                cb(source, item)
            end)
        end
    end
else
    -- Client implementation
    local playerData = {}

    local function updatePlayerData(data)
        if type(data) ~= 'table' then return false end
        local citizenid = data.citizenid or data.identifier or data.cid
        if not citizenid or citizenid == '' then return false end

        local charinfo = data.charinfo or {}
        local job = data.job or {}
        local gang = data.gang or {}
        local meta = data.metadata or {}

        playerData = {
            identifier = citizenid,
            name = (charinfo.firstname and charinfo.lastname) and ('%s %s'):format(charinfo.firstname, charinfo.lastname) or (data.name or 'Unknown'),
            job = {
                name = job.name or 'unemployed',
                grade = (job.grade and job.grade.level) or (type(job.grade) == 'number' and job.grade) or 0,
                label = job.label or 'Unemployed',
                onDuty = job.onduty ~= false,
            },
            gang = {
                name = gang.name or 'none',
                grade = (gang.grade and gang.grade.level) or (type(gang.grade) == 'number' and gang.grade) or 0,
                label = gang.label or 'None',
            },
            isDead = meta.isdead == true or meta.inlaststand == true,
        }
        return true
    end

    function adapter.init()
        if LocalPlayer.state.isLoggedIn then
            local data = exports.qbx_core and exports.qbx_core:GetPlayerData()
            if data then updatePlayerData(data) end
        end
    end

    function adapter.isPlayerLoaded()
        if not LocalPlayer.state.isLoggedIn then return false end
        if playerData.identifier and playerData.identifier ~= '' then return true end
        if exports.qbx_core then
            local data = exports.qbx_core:GetPlayerData()
            if data and updatePlayerData(data) then
                return true
            end
        end
        return false
    end

    function adapter.setPlayerData(data)
        updatePlayerData(data)
    end

    function adapter.getPlayerData()
        if (not playerData.identifier or playerData.identifier == '') and exports.qbx_core then
            local data = exports.qbx_core:GetPlayerData()
            if data then updatePlayerData(data) end
        end
        return playerData
    end

    local function onPlayerLoaded()
        CreateThread(function()
            local attempts = 0
            while attempts < 30 do
                local data = exports.qbx_core and exports.qbx_core:GetPlayerData()
                if data and updatePlayerData(data) then
                    break
                end
                attempts = attempts + 1
                Wait(100)
            end
            if Radio and not Radio.loaded then
                Radio.onLoaded()
            end
        end)
    end

    RegisterNetEvent('QBCore:Client:OnPlayerLoaded', onPlayerLoaded)
    RegisterNetEvent('qbx_core:client:playerLoaded', onPlayerLoaded)

    local function onPlayerUnloaded()
        playerData = {}
        if Radio and Radio.onUnloaded then Radio.onUnloaded() end
    end

    RegisterNetEvent('QBCore:Client:OnPlayerUnload', onPlayerUnloaded)
    RegisterNetEvent('qbx_core:client:playerLoggedOut', onPlayerUnloaded)

    RegisterNetEvent('QBCore:Player:SetPlayerData', function(data)
        if type(data) ~= 'table' then return end
        if updatePlayerData(data) then
            if Radio then
                if not Radio.loaded then
                    Radio.onLoaded()
                else
                    Radio.setPlayer(playerData)
                    local meta = data.metadata
                    if meta and Radio.setDead then Radio.setDead(meta.isdead or meta.inlaststand) end
                    if Radio.queueItemCheck then Radio.queueItemCheck() end
                end
            end
        end
    end)

    local function onJobUpdate(job)
        if type(job) ~= 'table' then return end
        if not playerData.job then playerData.job = {} end
        playerData.job.name = job.name
        playerData.job.grade = (job.grade and job.grade.level) or (type(job.grade) == 'number' and job.grade) or 0
        playerData.job.label = job.label
        playerData.job.onDuty = job.onduty ~= false
        if Radio then
            Radio.job = playerData.job.name
            Radio.jobGrade = playerData.job.grade
            Radio.onDuty = playerData.job.onDuty
            Radio.revalidate()
        end
    end

    RegisterNetEvent('QBCore:Client:OnJobUpdate', onJobUpdate)
    RegisterNetEvent('qbx_core:client:onJobUpdate', function(name, job)
        local j = type(job) == 'table' and job or { name = name }
        onJobUpdate(j)
    end)

    local function onGangUpdate(gang)
        if type(gang) ~= 'table' then return end
        if not playerData.gang then playerData.gang = {} end
        playerData.gang.name = gang.name
        playerData.gang.grade = (gang.grade and gang.grade.level) or (type(gang.grade) == 'number' and gang.grade) or 0
        playerData.gang.label = gang.label
        if Radio then
            Radio.gang = playerData.gang.name
            Radio.gangGrade = playerData.gang.grade
            Radio.revalidate()
        end
    end

    RegisterNetEvent('QBCore:Client:OnGangUpdate', onGangUpdate)
    RegisterNetEvent('qbx_core:client:onGangUpdate', function(name, gang)
        local g = type(gang) == 'table' and gang or { name = name }
        onGangUpdate(g)
    end)

    local function onDutyUpdate(onDuty)
        if playerData.job then playerData.job.onDuty = onDuty == true end
        if Radio then
            Radio.onDuty = onDuty == true
            Radio.revalidate()
        end
    end

    RegisterNetEvent('QBCore:Client:SetDuty', onDutyUpdate)
    RegisterNetEvent('qbx_core:client:onDutyUpdate', onDutyUpdate)
end

Framework.register('qbox', adapter)
