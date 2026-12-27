local utils = require 'modules.zoom.functions'
local config = lib.load('shared.config')

---@type aura_zoom
---@diagnostic disable-next-line: missing-fields
local zoom = lib.load('modules.zoom.class')
local playerState = LocalPlayer.state

---@param bool boolean
local function blockZoom(bool)
    zoom.block = bool
end

exports('blockZoom', blockZoom)

local function createCamera()
    local rotation, mode = GetGameplayCamRot(2), GetFollowPedCamViewMode()
    -- We check for first person to setup the zoom properly for first person without making it look bad
    local coords = mode == 4 and GetEntityCoords(cache.ped) + (GetEntityForwardVector(cache.ped) * 1.0) or GetGameplayCamCoord()
    zoom.cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coords.x, coords.y, mode == 4 and coords.z + 0.5 or coords.z, rotation.x, rotation.y, rotation.z, zoom.fov, true, 2)
    SetCamActive(zoom.cam, true)
    playerState:set("zoom", true, true)
end

local function disableZoom()
    if not zoom.cam then return end

    local mode = GetFollowPedCamViewMode()
    -- We have to check for first person here because cam likes going into the body with ease param higher than 0
    RenderScriptCams(false, true, mode == 4 and 0 or config.ease, true, true)
    SetCamActive(zoom.cam, false)
    DestroyCam(zoom.cam, true)
    zoom.active = false
    zoom.cam = nil
    playerState:set("zoom", false, true)
end

local function zoomThread()
    local previousCoords, previousRotation = GetGameplayCamCoord(), GetGameplayCamRot(2)

    CreateThread(function()
        while zoom.active do
            local rotation, mode = GetGameplayCamRot(2), GetFollowPedCamViewMode()
            local coords = mode == 4 and GetEntityCoords(cache.ped) + (GetEntityForwardVector(cache.ped) * 1.0) or GetGameplayCamCoord()
            local isArmed = IsPedArmed(cache.ped, 4)

            if isArmed then
                disableZoom()
                break
            end
            -- This is to fix the stupid glitchy cam when you run and stop running
            local smoothCoords = vector3(
                utils.Lerp(previousCoords.x, coords.x, 0.2),
                utils.Lerp(previousCoords.y, coords.y, 0.2),
                utils.Lerp(previousCoords.z, mode == 4 and coords.z + 0.5 or coords.z, 0.2)
            )
            local smoothRot = vector3(
                utils.LerpAngle(previousRotation.x, rotation.x, 0.2),
                utils.LerpAngle(previousRotation.y, rotation.y, 0.2),
                utils.LerpAngle(previousRotation.z, rotation.z, 0.2)
            )

            SetCamCoord(zoom.cam, smoothCoords.x, smoothCoords.y, smoothCoords.z)
            SetCamRot(zoom.cam, smoothRot.x, smoothRot.y, smoothRot.z, 2)

            previousCoords = smoothCoords
            previousRotation = smoothRot

            Wait(0)
        end
    end)
end

local function enableZoom()
    if zoom.active then return end

    zoom.active = true
    if not zoom.cam then createCamera() end

    SetCamFov(zoom.cam, zoom.fov)
    RenderScriptCams(true, true, config.ease, true, true)
    zoomThread()
end

local function AllowedToZoom()
    local ped = cache.ped
    return not IsPedDeadOrDying(ped, true)
        and not IsPedActiveInScenario(ped)
end

local function onPressed()
    if zoom.block or not AllowedToZoom() or IsPedArmed(cache.ped, 4) then return end
    enableZoom()
end

local function onReleased()
    if not zoom.active then return end
    disableZoom()
end

lib.addKeybind({
    name = 'aura_zoom',
    description = 'Zoom',
    defaultKey = config.zoom,
    onPressed = onPressed,
    onReleased = onReleased,
})
