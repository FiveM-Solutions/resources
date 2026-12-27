---Handheld radio prop + hold animation while the radio UI is open.
Prop = { entity = nil }

local cfg = Config.Prop
local anim = cfg.anim
local modelHash = joaat(cfg.model)

local function deleteObject(obj)
    if not obj or not DoesEntityExist(obj) then return end
    DetachEntity(obj, true, false)
    SetEntityAsMissionEntity(obj, true, true)
    DeleteEntity(obj)
end

local function playAnim(ped)
    if IsEntityPlayingAnim(ped, anim.dict, anim.clip, 3) then return end
    if not pcall(lib.requestAnimDict, anim.dict, 3000) then
        return Utils.log('warn', 'Failed to load animation dictionary %s', anim.dict)
    end
    TaskPlayAnim(ped, anim.dict, anim.clip, anim.blendIn, anim.blendOut, -1, anim.flag, 0, false, false, false)
    RemoveAnimDict(anim.dict)
end

local function spawn(ped)
    if not pcall(lib.requestModel, modelHash, 5000) then
        return Utils.log('warn', 'Failed to load prop model %s', cfg.model)
    end

    local coords = GetEntityCoords(ped)
    local obj = CreateObject(modelHash, coords.x, coords.y, coords.z + 0.2, cfg.networked, cfg.networked, false)
    SetModelAsNoLongerNeeded(modelHash)

    if obj == 0 or not DoesEntityExist(obj) then
        return Utils.log('warn', 'Failed to create prop %s', cfg.model)
    end

    local off, rot = cfg.offset, cfg.rotation
    local rotOrder = cfg.rotationOrder or 2
    SetEntityCollision(obj, false, false)
    AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, cfg.bone),
        off.x, off.y, off.z, rot.x, rot.y, rot.z, true, false, false, false, rotOrder, true)

    Prop.entity = obj
end

---Creates (or re-uses) the prop in the player's hand and starts the hold animation.
function Prop.start(ped)
    if not cfg.enabled then return end
    ped = ped or cache.ped

    local current = Prop.entity
    if current and DoesEntityExist(current) and IsEntityAttachedToEntity(current, ped) then
        return playAnim(ped)
    end

    deleteObject(current)
    Prop.entity = nil
    spawn(ped)
    playAnim(ped)
end

function Prop.stop(ped)
    ped = ped or cache.ped
    if IsEntityPlayingAnim(ped, anim.dict, anim.clip, 3) then
        StopAnimTask(ped, anim.dict, anim.clip, anim.blendOut)
    end
    deleteObject(Prop.entity)
    Prop.entity = nil
end

---Removes stray radio props left attached to our ped (e.g. after a crash mid-restart).
function Prop.cleanupOrphans()
    if not cfg.enabled then return end
    local ped = cache.ped
    for _, obj in ipairs(GetGamePool('CObject')) do
        if obj ~= Prop.entity and GetEntityModel(obj) == modelHash and IsEntityAttachedToEntity(obj, ped)
            and (not NetworkGetEntityIsNetworked(obj) or NetworkGetEntityOwner(obj) == cache.playerId) then
            deleteObject(obj)
        end
    end
end

---------------------------------------------------------------------------
-- In-game Live Prop Adjuster Command (/radioprop)
---------------------------------------------------------------------------
RegisterCommand('radioprop', function()
    local input = lib.inputDialog('Radio Prop Position Adjuster', {
        { type = 'number', label = 'Bone ID (57005 or 28422)', default = cfg.bone },
        { type = 'number', label = 'Offset X (Front / Back)', default = cfg.offset.x, step = 0.005, precision = 4 },
        { type = 'number', label = 'Offset Y (Up / Down)', default = cfg.offset.y, step = 0.005, precision = 4 },
        { type = 'number', label = 'Offset Z (Left / Right)', default = cfg.offset.z, step = 0.005, precision = 4 },
        { type = 'number', label = 'Rotation X (Pitch)', default = cfg.rotation.x, step = 1.0, precision = 1 },
        { type = 'number', label = 'Rotation Y (Roll)', default = cfg.rotation.y, step = 1.0, precision = 1 },
        { type = 'number', label = 'Rotation Z (Yaw)', default = cfg.rotation.z, step = 1.0, precision = 1 },
        { type = 'number', label = 'Rotation Order (2 = ZXY, 1 = YZX)', default = cfg.rotationOrder or 2 },
    })

    if input then
        cfg.bone = tonumber(input[1]) or cfg.bone
        cfg.offset = vec3(tonumber(input[2]) or 0.0, tonumber(input[3]) or 0.0, tonumber(input[4]) or 0.0)
        cfg.rotation = vec3(tonumber(input[5]) or 0.0, tonumber(input[6]) or 0.0, tonumber(input[7]) or 0.0)
        cfg.rotationOrder = tonumber(input[8]) or 2

        Prop.stop()
        Prop.start()

        local code = string.format("bone = %s, offset = vec3(%.3f, %.3f, %.3f), rotation = vec3(%.1f, %.1f, %.1f), rotationOrder = %d",
            cfg.bone, cfg.offset.x, cfg.offset.y, cfg.offset.z, cfg.rotation.x, cfg.rotation.y, cfg.rotation.z, cfg.rotationOrder)
        print(('[kael_radio] New Prop Config: %s'):format(code))
        lib.notify({
            title = 'Prop Updated Live',
            description = 'Values applied to hand. Check F8 console to copy to config.lua.',
            type = 'success',
            duration = 5000,
        })
    end
end, false)
