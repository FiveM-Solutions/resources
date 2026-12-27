---@diagnostic disable: duplicate-set-field
local resourceName = "custom"
if GetResourceState(resourceName) == 'missing' then return end
Phone = Phone or {}

--- Resource name of the phone system being bridged.
---@return string
Phone.GetResourceName = function()
    return resourceName
end


--- Retrieve the equipped phone number for a player.
---@param src number
---@return number|boolean
Phone.GetPlayerPhone = function(src)
    return false
end

--- Send an email to a player.
---@param src number
---@param email string
---@param title string
---@param message string
---@return boolean
Phone.SendEmail = function(src, email, title, message)
    return false
end

Bridge.RegisterModule("Phone", Phone)

return Phone
