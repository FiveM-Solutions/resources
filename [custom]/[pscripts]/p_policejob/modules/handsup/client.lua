if not Config.Handsup.Enabled then return end

local handsUp = false
local pose = nil -- nil = basic hands up, otherwise a key of Config.Handsup.Poses
local cfg = Config.Handsup

-- Replicated so the server can see it (e.g. breathalyzer/drug test skip the
-- consent prompt for detained suspects).
local function setHandsUp(state, poseName)
    if handsUp == state and pose == poseName then return end
    handsUp = state
    pose = state and poseName or nil
    PJState('handsUp', state)
    PJState('handsUpPose', state and (poseName or 'basic') or nil)
    if cfg.BlockInventory ~= false then
        LocalPlayer.state:set('invBusy', state, false)
        PJState('inv_busy', state)
    end
end

local function exportHandler(exportName, func)
    AddEventHandler(('__cfx_export_qb-smallresources_%s'):format(exportName), function(setCB)
        setCB(func)
    end)
end

exports('isHandsUp', function()
    return handsUp
end)

exports('getHandsUpPose', function()
    return handsUp and (pose or 'basic') or nil
end)

-- compatible with qb-smallresources
exportHandler('getHandsup', function()
    return handsUp
end)

local function canToggle()
    local state = LocalPlayer.state
    if state.isDead or state.isCuffed or state.PhoneOpen then return false end
    if Interactions and Interactions.isInCuffProcess then return false end
    if GetResourceState('op-crime') == 'started' and exports['op-crime']:isRopeActive() then return false end
    return true
end

local function stop()
    if pose then ClearPedTasks(cache.ped) else ClearPedSecondaryTask(cache.ped) end
    setHandsUp(false)
end

local function start(poseName)
    local anim = poseName and cfg.Poses and cfg.Poses[poseName] or cfg.Animation
    if poseName and anim.enter then
        local enter = lib.requestAnimDict(anim.enter.dict)
        TaskPlayAnim(cache.ped, enter, anim.enter.clip, 4.0, 4.0, anim.enter.duration or 2000, 2, 0.0, false, false, false)
        RemoveAnimDict(enter)
        Wait(anim.enter.duration or 2000)
    end
    local dict = lib.requestAnimDict(anim.dict)
    TaskPlayAnim(cache.ped, dict, anim.clip, 2.0, 2.0, -1, anim.flag or 49, 0.0, false, false, false)
    RemoveAnimDict(dict)
    setHandsUp(true, poseName)

    local controls = cfg.DisableControls
    CreateThread(function()
        local myPose = poseName
        Wait(300)
        while handsUp and pose == myPose do
            Wait(1)
            for i = 1, #controls do
                DisableControlAction(controls[i][1], controls[i][2], true)
            end
            if myPose then
                -- poses on the ground: no walking away
                DisableControlAction(0, 30, true)
                DisableControlAction(0, 31, true)
                DisableControlAction(0, 21, true)
                DisableControlAction(0, 22, true)
            end
            if not IsEntityPlayingAnim(cache.ped, anim.dict, anim.clip, 3) then
                if pose == myPose then setHandsUp(false) end
            end
        end
    end)
end

local function toggle(poseName)
    if not canToggle() then return end
    if handsUp then
        local same = pose == poseName
        stop()
        if same then return end
        Wait(200)
    end
    start(poseName)
end

RegisterCommand(cfg.Command, function() toggle(nil) end, false)
RegisterKeyMapping(cfg.Command, locale('hands_up'), 'keyboard', cfg.Key)

for name, p in pairs(cfg.Poses or {}) do
    if p.command then
        RegisterCommand(p.command, function() toggle(name) end, false)
        RegisterKeyMapping(p.command, ('%s (%s)'):format(locale('hands_up'), name), 'keyboard', p.key or '')
    end
end

-- cuffed while posing: drop the pose so the cuff animation can play
AddStateBagChangeHandler('isCuffed', ('player:%s'):format(cache.serverId), function(_, _, value)
    if value and handsUp then setHandsUp(false) end
end)
