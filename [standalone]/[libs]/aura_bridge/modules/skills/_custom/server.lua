---@diagnostic disable: duplicate-set-field
if GetResourceState('custom') == 'missing' then return end
Skills = Skills or {}

--- Resource name of the skills system being bridged.
---@return string
function Skills.GetResourceName()
    return "custom"
end

--- Return the level of a skill for a player.
---@param src number
---@param skillName string
---@return number
function Skills.GetSkillLevel(src, skillName)
    return 0
end

--- Add XP to a skill for a player.
---@param src number
---@param skillName string
---@param amount number
---@return boolean
function Skills.AddXp(src, skillName, amount)
    return false
end

--- Remove XP from a skill for a player.
---@param src number
---@param skillName string
---@param amount number
---@return boolean
function Skills.RemoveXp(src, skillName, amount)
    return false
end

Bridge.RegisterModule("Skills", Skills)

return Skills
