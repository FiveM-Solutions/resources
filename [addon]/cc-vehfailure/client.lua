local QBCore = exports["qb-core"]:GetCoreObject()

local vehicleStalled = false
local previousHealth = 1000 -- Default max health for vehicles
local vehicleStallCounts = {} -- vehicle handle -> how many times it has stalled
local deadEngines = {} -- vehicle handle -> true once the engine has died for good

-- Function to calculate stall time based on damage severity
function GetStallTime(damagePercent)
    if damagePercent < Config.StallDamageThreshold then
        return 0 -- too light to matter
    elseif damagePercent < Config.HeavyDamageThreshold then
        return Config.StallTimeLight
    else
        return Config.StallTimeHeavy
    end
end

local stalledThreads = {}
local function enforceEngineOff(vehicle, threadId)
    Citizen.CreateThread(function()
        while stalledThreads[threadId] do
            if DoesEntityExist(vehicle) then
                -- Force engine off
                SetVehicleEngineOn(vehicle, false, true, true)
                SetVehicleUndriveable(vehicle, true)
                -- Block the engine-start control (INPUT_VEH_HOTWIRE_LEFT / 115 often maps)
                DisableControlAction(0, 115, true)
            else
                break
            end
            Citizen.Wait(50)
        end
    end)
end

-- Permanently kill the engine after too many stalls; only a repair brings it back
local function KillEngineForGood(vehicle)
    deadEngines[vehicle] = true
    local threadId = vehicle
    stalledThreads[threadId] = true
    enforceEngineOff(vehicle, threadId)

    SendNUIMessage({ action = "playSound", file = "stall.mp3" })
    QBCore.Functions.Notify("The engine has died! It needs a repair.", "error")
end

-- Function to handle vehicle stalling on impact
function StallVehicleOnImpact(vehicle, damagePercent)
    local vehicleClass = GetVehicleClass(vehicle)
    if vehicleClass == 15 or vehicleClass == 16 then
        return  -- no stalling for air vehicles
    end

    if deadEngines[vehicle] then
        return -- already dead, nothing more to do until it's repaired
    end

    -- Too light a hit (scraping a wall/curb) never stalls the engine
    if damagePercent < Config.StallDamageThreshold then
        return
    end

    -- This hit is hard enough to count as a real stall
    vehicleStallCounts[vehicle] = (vehicleStallCounts[vehicle] or 0) + 1
    local stallCount = vehicleStallCounts[vehicle]

    if stallCount > Config.MaxStallsBeforeEngineDeath then
        KillEngineForGood(vehicle)
        return
    end

    local stallTime = GetStallTime(damagePercent)
    if stallTime > 0 then
        -- Mark stall, start enforcing engine off
        local threadId = vehicle  -- simple unique key per vehicle
        stalledThreads[threadId] = true
        enforceEngineOff(vehicle, threadId)

        -- Play NUI sound + notify
        SendNUIMessage({ action = "playSound", file = "stall.mp3" })
        QBCore.Functions.Notify(("The engine has stalled! (%d/%d)"):format(stallCount, Config.MaxStallsBeforeEngineDeath), "error")

        -- Hold the stall
        Citizen.Wait(stallTime)

        -- Stop enforcing & restore driveability
        stalledThreads[threadId] = nil
        if DoesEntityExist(vehicle) and not deadEngines[vehicle] then
            SetVehicleUndriveable(vehicle, false)
            SetVehicleEngineOn(vehicle, true, true, true)
            QBCore.Functions.Notify("Engine restarted!", "success")
        end
    end
end

-- Monitor vehicle health and apply effects.
--
-- A single hard hit doesn't necessarily show up as one clean health drop on
-- one tick -- the crumple/deformation can play out over several frames. So
-- instead of judging each 100ms tick in isolation (which chops one real hit
-- into several tiny deltas that never individually cross the threshold), we
-- accumulate damage while health is actively falling, and only judge the
-- *total* once health has stopped changing for Config.ImpactSettleMs -- i.e.
-- once the impact has actually finished.
local impactAccum = 0
local lastDamageTime = 0

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(100) -- poll often enough to catch multi-frame crashes
        local player = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(player, false)

        if vehicle ~= 0 then
            local currentHealth = GetEntityHealth(vehicle)

            -- Initialize previousHealth when player enters a vehicle
            if previousHealth == 1000 then
                previousHealth = currentHealth
            end

            if currentHealth < previousHealth then
                -- Still taking damage -- keep accumulating, don't judge yet
                impactAccum = impactAccum + (previousHealth - currentHealth)
                previousHealth = currentHealth
                lastDamageTime = GetGameTimer()

            elseif currentHealth > previousHealth then
                -- Repaired: wipe stall history and revive a dead engine
                impactAccum = 0
                if vehicleStallCounts[vehicle] then
                    vehicleStallCounts[vehicle] = nil
                end
                if deadEngines[vehicle] then
                    deadEngines[vehicle] = nil
                    stalledThreads[vehicle] = nil
                    if DoesEntityExist(vehicle) then
                        SetVehicleUndriveable(vehicle, false)
                        SetVehicleEngineOn(vehicle, true, true, true)
                    end
                end
                previousHealth = currentHealth

            elseif impactAccum > 0 and (GetGameTimer() - lastDamageTime) >= Config.ImpactSettleMs then
                -- Health has stopped moving and enough time has passed --
                -- the impact is over, judge it as one whole event.
                local totalDamage = impactAccum
                local damagePercent = (totalDamage / GetEntityMaxHealth(vehicle)) * 100
                impactAccum = 0

                if totalDamage >= Config.MinRawDamageToStall then
                    StallVehicleOnImpact(vehicle, damagePercent)
                end
            end
        else
            -- Reset health tracking when not in a vehicle
            previousHealth = 1000
            impactAccum = 0
        end
    end
end)








local vehicleModifiers = {}
local throttleDisabled = false


local function getDisableTime(health)
    -- Add a small tolerance for floating-point comparisons
    local TOLERANCE = 0.0001

    -- Sort thresholds ascending by health
    table.sort(Config.HealthThresholds, function(a, b)
        return a.health < b.health
    end)
    
    for index, threshold in ipairs(Config.HealthThresholds) do
        -- Adjust comparison to include a tolerance
        if health <= threshold.health + TOLERANCE then
            return threshold.disableTime
        end
    end
    
    return 0 -- Default value if no match is found
end







-- Disable throttle control for a specific duration
local function disableThrottleForDuration(vehicle, duration)
    if not throttleDisabled then
        throttleDisabled = true

        -- Temporarily disable vehicle throttle control
        Citizen.CreateThread(function()
            local endTime = GetGameTimer() + duration
            while GetGameTimer() < endTime do
                DisableControlAction(0, 71, true) -- Disable vehicle throttle (accelerate)
                Wait(700)
            end
            throttleDisabled = false
        end)
    end
end

-- Main loop
CreateThread(function()
    while true do
        Wait(300) -- Run every 500ms

        local playerPed = PlayerPedId()
        if IsPedInAnyVehicle(playerPed, false) then
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            local health = GetVehicleEngineHealth(vehicle) / 1000.0 -- Normalize to 0.0-1.0

            if health <= 0.0 then
                throttleDisabled = false -- Reset state when vehicle is completely damaged
            else
                local disableTime = getDisableTime(health)
                if disableTime > 0 and not throttleDisabled then
                    --print(health, disableTime)
                    disableThrottleForDuration(vehicle, disableTime)
                end
            end
        else
            throttleDisabled = false -- Reset state when player exits the vehicle
        end
    end
end)



local maxSpeed = 310.0 -- Maximum speed in mph
local maxSpeedMS = maxSpeed * 0.44704 -- Convert mph to m/s

CreateThread(function()
    local lastSpeedLimitSet = -1.0
    while true do
        Wait(500) -- Check every half second to reduce load
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) then
            local vehicle = GetVehiclePedIsIn(ped, false)
            if DoesEntityExist(vehicle) and GetPedInVehicleSeat(vehicle, -1) == ped then
                local currentSpeed = GetEntitySpeed(vehicle)
                if currentSpeed > maxSpeedMS and lastSpeedLimitSet ~= maxSpeedMS then
                    SetEntityMaxSpeed(vehicle, maxSpeedMS)
                    lastSpeedLimitSet = maxSpeedMS
                elseif currentSpeed <= maxSpeedMS and lastSpeedLimitSet ~= 999.0 then
                    SetEntityMaxSpeed(vehicle, 999.0)
                    lastSpeedLimitSet = 999.0
                end
            else
                lastSpeedLimitSet = -1.0 -- Reset if not driver
            end
        else
            lastSpeedLimitSet = -1.0 -- Reset if not in vehicle
        end
    end
end)