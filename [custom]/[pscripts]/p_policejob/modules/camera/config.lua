while not Config do Citizen.Wait(1) end

Config.Camera = {
    ---@field Enabled: boolean [master toggle for the handheld camera feature]
    Enabled = true,

    ---@field Jobs: table|nil [jobs allowed to use the camera - { jobName = minGrade }; nil = everyone can use it]
    Jobs = {
        ['police'] = 0,
        ['sheriff'] = 0,
    },

    -- chat command that opens the photo gallery (photos in the inventory; file them into cases on the case board)
    GalleryCommand = 'photos',

    ---@field AllowInVehicle: boolean [allow using the camera while sitting in a vehicle; false also closes the camera when the player enters one]
    AllowInVehicle = false,

    ---@field onCameraStart: function [CLIENT - called when the camera mode opens]
    onCameraStart = function()
        lib.showTextUI(locale('camera_controls'))
    end,

    ---@field onCameraStop: function [CLIENT - called when the camera mode closes]
    onCameraStop = function()
        lib.hideTextUI()
    end,
}
