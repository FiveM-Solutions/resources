---@diagnostic disable: duplicate-set-field
if GetResourceState('custom') == 'missing' then return end
Skills = Skills or {}

--- Resource name of the skills system being bridged.
---@return string
function Skills.GetResourceName()
    return "custom"
end

--- Return the level of a skill for the local player.
---@param skillName string
---@return number
function Skills.GetSkillLevel(skillName)
    return 0
end

Bridge.RegisterModule("Skills", Skills)

return Skills
