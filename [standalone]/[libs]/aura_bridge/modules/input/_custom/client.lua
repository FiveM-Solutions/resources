---@diagnostic disable: duplicate-set-field
local resourceName = "custom"
if GetResourceState(resourceName) == 'missing' then return end

Input = {}

--- Open a dialog and return the player's input.
---@param title string
---@param data table
---@param isQBFormat boolean
---@param submitText string|nil
---@return table|nil
function Input.Open(title, data, isQBFormat, submitText)
    return nil
end

--- Resource name of the input handler being bridged.
---@return string
function Input.GetResourceName()
    return resourceName
end

Bridge.RegisterModule("Input", Input)

return Input
