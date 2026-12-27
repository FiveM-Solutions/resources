function Client.Functions.__Thread_Furniture()
    CreateThread(function()
        SetNuiFocus(false, false)
        local rotationInput = false
        local radarChanged = false
        while Client.Player.inDecorationMode do
            DisableAllControlActions(0)
            -- General <-
            EnableControlAction(0, 245, true) -- T
            EnableControlAction(0, 246, true) -- Y
            EnableControlAction(0, 249, true) -- N
            -- Decoration Cam <-
            EnableControlAction(0, 38, true)  -- E
            EnableControlAction(0, 44, true)  -- Q
            EnableControlAction(0, 32, true)  -- W
            EnableControlAction(0, 33, true)  -- S
            -- Object <-
            EnableControlAction(0, 174, true) -- Left Arrow
            EnableControlAction(0, 175, true) -- Right Arrow
            EnableControlAction(0, 27, true)  -- Up Arrow
            EnableControlAction(0, 173, true) -- Down Arrow
            EnableControlAction(0, 19, true)  -- Left Alt
            EnableControlAction(0, 191, true) -- Enter
            --<
            if IsDisabledControlJustPressed(0, 217) then
                SetNuiFocus(true, true)
            end
            if not IsRadarHidden() then
                radarChanged = true
                DisplayRadar(false)
            end
            local previewObject = Client.Player.previewObject
            local cam = Client.Player.decorationCam
            CheckCamRotationInput(cam)
            CheckCamMovementInput(cam)
            if previewObject and DoesEntityExist(previewObject) then
                if IsDisabledControlJustPressed(0, 211) then
                    rotationInput = not rotationInput
                    Client.Functions.SendNotify(
                        _t("game.changed_rotationInput", rotationInput and "Rotate" or "Move"),
                        "success")
                end
                if IsDisabledControlJustPressed(0, 194) or IsDisabledControlJustPressed(0, 214) then
                    Client.Functions.ClearPreviewObject()
                end
                if IsControlJustReleased(0, 191) then -- Enter
                    Client.Functions.PlaceLastSelectedFurniture()
                end
                SetEntityDrawOutline(previewObject, true)
                SetEntityDrawOutlineColor(70, 134, 123, 75)
                SetEntityDrawOutlineShader(1)
                if rotationInput then
                    CheckObjectRotationInput(previewObject)
                else
                    CheckObjectMovementInput(previewObject)
                end
            end
            Wait(1)
        end
        if radarChanged then
            DisplayRadar(true)
        end
    end)
end

function Client.Functions.__Thread_Elevator()
    CreateThread(function()
        local floorElevatorIdNear = nil
        local function isNearAnyElevatorDoor(playerCoords)
            for key, value in pairs(Config.Elevator.coords.stops) do
                if #(vec2(playerCoords) - vec2(value)) < 3.0 and (math.abs(playerCoords.z - value.z) < 1.0) then
                    floorElevatorIdNear = key
                    return true
                end
            end
            return false
        end
        local function playerInElevator(playerCoords)
            for key, value in pairs(Config.Elevator.coords.stops) do
                if #(vec2(playerCoords) - vec2(value)) < 1.0 and (math.abs(playerCoords.z - value.z) < 1.0) then
                    return key
                end
            end
            return nil
        end
        local function CheckElevatorDoor(key, state)
            local coords = Config.Elevator.coords.stops[key]
            CreateThread(function()
                PA.Lib.Apartment._0xcfpFED(coords, state)
            end)
        end
        local isElevatorNearby = false
        local oldFree = nil
        while Client.Player.inApartment and not Client.Player.inRoom do
            local sleep = 500
            local playerCoords = GetEntityCoords(PlayerPedId())
            if isNearAnyElevatorDoor(playerCoords) then
                isElevatorNearby = true
                local elevator = nil
                if NetworkDoesEntityExistWithNetworkId(Client.ApartmentElevator.netId) then
                    if DoesEntityExist(NetToEnt(Client.ApartmentElevator.netId)) then
                        elevator = true
                    end
                end
                local free = (not elevator or Client.ApartmentElevator.onMove or
                    Client.ApartmentElevator.floor ~= floorElevatorIdNear)
                if free then
                    if not playerInElevator(playerCoords) then
                        CheckElevatorDoor(floorElevatorIdNear, free)
                    end
                else
                    CheckElevatorDoor(floorElevatorIdNear, free)
                end
            else
                if isElevatorNearby then
                    isElevatorNearby = false
                    CheckElevatorDoor(floorElevatorIdNear, false)
                end
            end
            Wait(sleep)
        end
        Client.Functions.DeleteElevatorTargets()
    end)
end

function Client.Functions.__Thread_Cameras()
    CreateThread(function()
        local cameras = Config.InteriorHotelCorridor.coords.cameras
        local floor = 0
        local camId = 1
        local camCoords = cameras[camId]
        local camRot = vec3(0.0, 0.0, cameras[camId].w)
        local currentCam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", vec3(camCoords), 0, 0, 0, Config.CCTV.FOV)

        local function InstructionButtonMessage(text)
            BeginTextCommandScaleformString("STRING")
            AddTextComponentScaleform(text)
            EndTextCommandScaleformString()
        end

        local function CreateInstuctionScaleform(scaleform)
            local scaleform = RequestScaleformMovie(scaleform)
            while not HasScaleformMovieLoaded(scaleform) do
                Wait(1)
            end
            PushScaleformMovieFunction(scaleform, "CLEAR_ALL")
            PopScaleformMovieFunctionVoid()

            PushScaleformMovieFunction(scaleform, "SET_CLEAR_SPACE")
            PushScaleformMovieFunctionParameterInt(200)
            PopScaleformMovieFunctionVoid()

            PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
            PushScaleformMovieFunctionParameterInt(3)
            InstructionButtonMessage("Floor: " .. floor .. " - " .. "Camera: " .. camId)
            PopScaleformMovieFunctionVoid()

            PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
            PushScaleformMovieFunctionParameterInt(2)
            ScaleformMovieMethodAddParamPlayerNameString(GetControlInstructionalButton(1, Config.CCTV.Controls.ZoomOut,
                true))
            ScaleformMovieMethodAddParamPlayerNameString(GetControlInstructionalButton(1, Config.CCTV.Controls.ZoomIn,
                true))
            InstructionButtonMessage(_t("game.cctv_zoom"))
            PopScaleformMovieFunctionVoid()

            PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
            PushScaleformMovieFunctionParameterInt(1)
            ScaleformMovieMethodAddParamPlayerNameString(GetControlInstructionalButton(1, Config.CCTV.Controls.Right,
                true))
            ScaleformMovieMethodAddParamPlayerNameString(GetControlInstructionalButton(1, Config.CCTV.Controls.Left, true))
            InstructionButtonMessage(_t("game.cctv_next_camera"))
            PopScaleformMovieFunctionVoid()

            PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
            PushScaleformMovieFunctionParameterInt(0)
            ScaleformMovieMethodAddParamPlayerNameString(GetControlInstructionalButton(1, Config.CCTV.Controls.Exit, true))
            InstructionButtonMessage(_t("game.cctv_exit"))
            PopScaleformMovieFunctionVoid()

            PushScaleformMovieFunction(scaleform, "DRAW_INSTRUCTIONAL_BUTTONS")
            PopScaleformMovieFunctionVoid()

            PushScaleformMovieFunction(scaleform, "SET_BACKGROUND_COLOUR")
            PushScaleformMovieFunctionParameterInt(0)
            PushScaleformMovieFunctionParameterInt(0)
            PushScaleformMovieFunctionParameterInt(0)
            PushScaleformMovieFunctionParameterInt(80)
            PopScaleformMovieFunctionVoid()

            return scaleform
        end

        local function ChangeCamera(id)
            if id == 1 then
                floor = 0
            elseif id <= 3 then
                floor = 1
            elseif id <= 5 then
                floor = 2
            elseif id <= 7 then
                floor = 3
            end
            camCoords = cameras[id]
            camRot = vec3(0.0, 0.0, cameras[camId].w)
            ClearFocus()
            SetCamCoord(currentCam, vec3(camCoords))
            SetCamRot(currentCam, vec3(camRot), 2)
            SetFocusArea(vec3(camCoords), 0.0, 0.0, 0.0)
            PointCamAtCoord(currentCam, vec3(camCoords))
            RenderScriptCams(true, false, 1, true, false)
        end

        SetNuiFocus(false, false)
        local PlayerPed = PlayerPedId()
        ClearFocus()
        SetCamRot(currentCam, vec3(camRot), 2)
        SetCamActive(currentCam, true)
        SetFocusArea(vec3(camCoords), 0.0, 0.0, 0.0)
        PointCamAtCoord(currentCam, vec3(camCoords))
        RenderScriptCams(true, false, 1, true, false)
        SetTimecycleModifier("scanline_cam_cheap")
        SetTimecycleModifierStrength(2.0)
        DisableAllControlActions(0)
        Wait(1000)
        DoScreenFadeIn(500)
        RequestAmbientAudioBank("Phone_Soundset_Franklin", 0, 0)
        RequestAmbientAudioBank("HintCamSounds", 0, 0)
        while Client.Player.inCameraMode do
            Wait(5)
            DisableAllControlActions(0)
            EnableControlAction(0, 245, true)
            EnableControlAction(0, 246, true)
            EnableControlAction(0, 249, true)
            HideHudComponentThisFrame(7)
            HideHudComponentThisFrame(8)
            HideHudComponentThisFrame(9)
            HideHudComponentThisFrame(6)
            HideHudComponentThisFrame(19)
            HideHudAndRadarThisFrame()

            CheckCamRotationInput(currentCam)

            local instructions = CreateInstuctionScaleform("instructional_buttons")
            DrawScaleformMovieFullscreen(instructions, 255, 255, 255, 255, 0)

            if IsDisabledControlJustPressed(0, Config.CCTV.Controls.Left) and camId > 1 then
                camId = camId - 1
                ChangeCamera(camId)
            end

            if IsDisabledControlJustPressed(0, Config.CCTV.Controls.Right) and camId < #cameras then
                camId = camId + 1
                ChangeCamera(camId)
            end

            if IsDisabledControlPressed(0, Config.CCTV.Controls.ZoomOut) and GetCamFov(currentCam) < Config.CCTV.MinZoom then
                SetCamFov(currentCam, GetCamFov(currentCam) + 1.0)
            end

            if IsDisabledControlPressed(0, Config.CCTV.Controls.ZoomIn) and GetCamFov(currentCam) > Config.CCTV.MaxZoom then
                SetCamFov(currentCam, GetCamFov(currentCam) - 1.0)
            end

            if IsDisabledControlJustPressed(0, Config.CCTV.Controls.Exit) then
                DoScreenFadeOut(500)
                while not IsScreenFadedOut() do Wait(100) end
                ClearFocus()
                ClearTimecycleModifier()
                ClearExtraTimecycleModifier()
                RenderScriptCams(false, false, 0, true, false)
                DestroyCam(currentCam, false)
                SetFocusEntity(PlayerPed)
                Client.Functions.CloseCameraMode()
                Wait(1000)
                DoScreenFadeIn(500)
                break
            end
        end
    end)
end

function Client.Functions.Thread_ApartmentsArea()
    CreateThread(function()
        while not Client.Functions.IsPlayerLoaded() do
            Wait(250)
        end
        for _, apartment in pairs(Config.Apartments) do
            if apartment.blip.active then
                local coords = apartment.blip.coords or apartment.coords.enter
                Client.Functions.AddBlipForCoord(coords, apartment.blip)
            end
        end

        local function showUI(message, coords)
            if Config.TextUIType == "drawtext" then
                Utils.Functions.DrawText3D(coords, message)
            elseif not isDrawTextUIOpen then
                Utils.Functions.DrawTextUI(message)
            end
        end

        local isWithinRange = false
        local isDrawTextUIOpen = false
        while Client.Functions.IsPlayerLoaded() do
            local sleep = 1000
            local playerCoords = GetEntityCoords(PlayerPedId())
            isWithinRange = false

            for key, apartment in pairs(Config.Apartments) do
                if #(playerCoords - vec3(apartment.coords.enter)) <= 1.5 then
                    sleep = 1
                    isWithinRange = true
                    Client.Player.inApartment = key
                    local message = "[E] " .. _t("game.enterApartment") .. " - [H] " .. _t("game.openUI")
                    if not isDrawTextUIOpen then
                        showUI(message, apartment.coords)
                        isDrawTextUIOpen = true
                    end

                    if IsControlJustPressed(0, 38) then
                        Client.Functions.GetIntoApartmentCorridor(key)
                    elseif IsControlJustPressed(0, 74) then
                        Client.Functions.OpenTablet(key)
                    end
                end
            end

            if not isWithinRange and isDrawTextUIOpen then
                Utils.Functions.HideTextUI()
                isDrawTextUIOpen = false
            end

            Wait(sleep)
        end
    end)
end

function Client.Functions.Thread_IntoCorridor()
    Wait(1000)
    Client.Functions.GetSoldRooms(Client.Player.inApartment)
    Client.Functions.CheckElevator()
    if Config.InteriorHotelCorridor.interactionType == "target" then
        Client.Functions.CreateCorridorDoorTargets()
    else
        CreateThread(function()
            local isDrawTextUIOpen = false
            local roomIdNear = nil
            local xPlayerIdentity = Client.Functions.GetPlayerIdentifier()
            local function showUI(message)
                if Config.TextUIType == "drawtext" then
                    Utils.Functions.DrawText3D(GetEntityCoords(PlayerPedId()), message)
                elseif not isDrawTextUIOpen then
                    isDrawTextUIOpen = true
                    Utils.Functions.DrawTextUI(message)
                end
            end

            local function checkRoomStatus(roomId)
                for _, value in pairs(Client.Player.rooms) do
                    if value.room_id == roomId and value.apartment_id == Client.Player.inApartment then
                        return true
                    end
                end
                for _, value in pairs(Client.SoldRooms) do
                    if value.room_id == roomId and value.apartment_id == Client.Player.inApartment then
                        if value.owner == xPlayerIdentity then
                            return true
                        end
                        for _, permission in pairs(value.permissions) do
                            if permission.user == xPlayerIdentity then
                                return true
                            end
                        end
                    end
                end
                return false
            end

            local function isNearAnyRoomDoor(playerCoords)
                for _, value in pairs(Config.Rooms) do
                    if #(playerCoords - vec3(value.coords.door)) < 1.0 then
                        roomIdNear = value.room_id
                        return true
                    end
                end
                return false
            end

            while Client.Player.inApartment and not Client.Player.inRoom do
                local sleep = 500
                local playerCoords = GetEntityCoords(PlayerPedId())

                if isNearAnyRoomDoor(playerCoords) then
                    if checkRoomStatus(roomIdNear) then
                        sleep = 1
                        showUI("[E] " .. _t("game.get_in_the_room", roomIdNear))
                        if IsControlJustPressed(0, 38) then
                            Client.Functions.GetIntoApartmentRoom(Client.Player.inApartment, roomIdNear)
                            break
                        end
                    else
                        if Config.UnauthorizedEntryIntoRooms.active then
                            sleep = 1
                            showUI("[H] " .. _t("game.force_door", roomIdNear))
                            if IsControlJustPressed(0, 74) then -- force [H]
                                Client.Functions.UnauthorizedEntry(Client.Player.inApartment, roomIdNear)
                                Wait(1500)
                            end
                        end
                    end
                elseif #(playerCoords - vec3(Config.InteriorHotelCorridor.coords.mainDoor)) < 1.25 then
                    sleep = 1
                    showUI("[E] " .. _t("game.leave_apartment"))
                    if IsControlJustPressed(0, 38) then
                        Client.Functions.LeaveApartmentCorridor(Client.Player.inApartment)
                        break
                    end
                elseif isDrawTextUIOpen then
                    isDrawTextUIOpen = false
                    Utils.Functions.HideTextUI()
                end
                Wait(sleep)
            end

            if isDrawTextUIOpen then
                Utils.Functions.HideTextUI()
            end
        end)
    end
    CreateThread(function()
        local xPlayerIdentity = Client.Functions.GetPlayerIdentifier()
        while Client.Player.inApartment and not Client.Player.inRoom do
            local sleep = 500
            local playerCoords = GetEntityCoords(PlayerPedId())
            for _, value in pairs(Client.SoldRooms) do
                local coords = Config.Rooms[value.room_id].coords.door
                local roomHeight = coords.z
                local playerHeight = playerCoords.z
                local heightDifference = math.abs(roomHeight - playerHeight)
                local dist = #(playerCoords - vec3(coords))
                if heightDifference <= 1.0 and dist < 10.0 and dist > 1.0 then
                    if value.apartment_id == Client.Player.inApartment then
                        if value.owner == xPlayerIdentity then
                            sleep = 1
                            Utils.Functions.DrawMarker(coords, 2)
                        else
                            for _, permission in pairs(value.permissions or {}) do
                                if permission.user == xPlayerIdentity then
                                    sleep = 1
                                    Utils.Functions.DrawMarker(coords, 2)
                                end
                            end
                        end
                    end
                end
            end
            Wait(sleep)
        end
    end)
end

function Client.Functions.Thread_IntoRoom()
    Client.Functions.CreateRoomModifyTargets()
    CreateThread(function()
        local isDrawTextUIOpen = false
        local roomCoords = Config.InteriorHotelRoom.coords

        local function showUI(message)
            if Config.TextUIType == "drawtext" then
                Utils.Functions.DrawText3D(GetEntityCoords(PlayerPedId()), message)
            elseif not isDrawTextUIOpen then
                isDrawTextUIOpen = true
                Utils.Functions.DrawTextUI(message)
            end
        end
        while Client.Player.inRoom do
            local sleep = 500
            SetRainLevel(0.0)
            local playerCoords = GetEntityCoords(PlayerPedId())
            if #(playerCoords - roomCoords.door) <= 0.5 then
                sleep = 1
                showUI("[E] " .. _t("game.leave_room"))
                if IsControlJustPressed(0, 38) then
                    Client.Functions.LeaveApartmentRoom(Client.Player.inApartment, Client.Player.inRoom.room_id)
                    break
                end
            elseif roomCoords.stash and #(playerCoords - roomCoords.stash) <= 1.0 then
                if Client.Player.inRoom.guest or Config.UnauthorizedEntryIntoRooms.canUseStash then
                    sleep = 1
                    showUI("[E] " .. _t("game.open_stash"))
                    if IsControlJustPressed(0, 38) then
                        Client.Functions.OpenStash()
                    end
                end
            elseif roomCoords.cloth and #(playerCoords - roomCoords.cloth) <= 1.0 then
                if Client.Player.inRoom.guest then
                    sleep = 1
                    showUI("[E] " .. _t("game.open_cloth"))
                    if IsControlJustPressed(0, 38) then
                        Client.Functions.OpenWardrobe()
                    end
                end
            elseif isDrawTextUIOpen then
                isDrawTextUIOpen = false
                Utils.Functions.HideTextUI()
            end
            Wait(sleep)
        end
        if isDrawTextUIOpen then
            Utils.Functions.HideTextUI()
        end
        Client.Functions.DeleteRoomModifyTargets()
    end)
end
