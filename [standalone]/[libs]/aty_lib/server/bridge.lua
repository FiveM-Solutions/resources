Utils = {
    Framework = nil,
    FrameworkObject = nil,
    FrameworkShared = nil,
    InventoryName = nil,
    SkinScript = nil,
    SQLScript = nil,
}

Init = {
    Frameworks  =  { "es_extended", "qb-core" },
    Inventories =  { "ox_inventory", "qb-inventory", "esx_inventoryhud", "qs-inventory", "codem-inventory", "gfx-inventory", "ps-inventory", "tgiann-inventory", "origen_inventory" },
    SkinScripts =  { "esx_skin", "qb-clothing", "skinchanger", "illenium-appearance", "fivem-appearance", "tgiann-clothing", "crm-appearance", "rcore_clothing", "bl_appearance", "prism-appearance", "aty_clothing", "0r-clothing" },
    SQLScripts  =  { "mysql-async", "ghmattimysql", "oxmysql" },
}

---@return Returns the initialized framework object
function GetFramework()
    return Utils.Framework
end

---@return Returns the initialized framework object
function GetFrameworkObject()
    return Utils.FrameworkObject
end

---@return Returns the initialized framework shared object
function GetFrameworkShared()
    return Utils.FrameworkShared
end

---@return Returns the initialized inventory name
function GetSkinScript()
    return Utils.SkinScript
end

---@return Returns the initialized inventory name
function GetInventoryName()
    return Utils.InventoryName
end

---@return Returns the initialized SQL script name
function GetSQLScript()
    return Utils.SQLScript
end