---@diagnostic disable: duplicate-set-field
local resourceName = "custom"
if GetResourceState(resourceName) == 'missing' then return end
Phone = Phone or {}

--- Resource name of the phone system being bridged.
---@return string
Phone.GetResourceName = function()
    return resourceName
end


--- Send an email from the local player.
---@param email string
---@param title string
---@param message string
---@return boolean
Phone.SendEmail = function(email, title, message)
    return false
end

Bridge.RegisterModule("Phone", Phone)

return Phone
