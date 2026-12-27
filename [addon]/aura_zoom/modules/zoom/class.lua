---@class aura_zoom : OxClass
---@field zoomed boolean
---@field active boolean
---@field cam number
---@field fov number
---@field block boolean
local zoom = lib.class('aura_zoom')

function zoom:constructor()
    self.zoomed = false
    self.active = false
    self.cam = nil
    self.fov = 15.0
    self.block = false
end

return zoom:new()
