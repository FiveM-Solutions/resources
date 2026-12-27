local utils = {}

function utils.Lerp(a, b, t)
    return a + (b - a) * t
end

function utils.LerpAngle(a, b, t)
    local diff = ((b - a + 180) % 360) - 180
    return a + diff * t
end

return utils
