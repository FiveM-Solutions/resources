-- Builds Config.Locations from map files enabled in Config.EnabledMaps
Config.Locations = {}

--- Map files place things with `coords = vec4(x, y, z, heading)`; the scripts read a vec3
--- position plus `heading`, so every such entry is split up here (a plain vec3 + heading
--- still works too)
local function splitCoords(node)
    for _, value in pairs(node) do
        if type(value) == 'table' then
            if type(value.coords) == 'vector4' then
                local c = value.coords
                value.coords = vec3(c.x, c.y, c.z)
                value.heading = value.heading or c.w
            end
            splitCoords(value)
        end
    end
end

-- Config.EnabledMaps entries: 'id' (jobs from the map file) or { map = 'id', jobs = { ... } }
-- (`job = 'name'` works too). Afterwards it is a plain list of ids again (the creator reads it)
local mapIds, jobsFromConfig = {}, {}
for _, entry in ipairs(Config.EnabledMaps) do
    if type(entry) == 'string' then
        mapIds[#mapIds + 1] = entry
    elseif type(entry) == 'table' and type(entry.map or entry[1]) == 'string' then
        local id = entry.map or entry[1]
        mapIds[#mapIds + 1] = id
        local jobs = type(entry.jobs) == 'table' and entry.jobs or (type(entry.job) == 'string' and { entry.job }) or nil
        if jobs then jobsFromConfig[id] = jobs end
    end
end
Config.EnabledMaps = mapIds

for i = 1, #Config.EnabledMaps do
    local mapId = Config.EnabledMaps[i]
    local ok, map = pcall(lib.load, ('maps.%s'):format(mapId))
    if ok and type(map) == 'table' then
        -- the job(s) set in Config.EnabledMaps win over the map file's; a workshop can be shared
        -- by several jobs (`jobs = { 'mechanic', 'mechanic2' }`; the older `job = 'mechanic'` still works)
        local listed = jobsFromConfig[mapId] or (type(map.jobs) == 'table' and map.jobs) or { map.job }
        local jobs = {}
        for j = 1, #listed do
            local name = listed[j]
            if name and Config.Jobs[name] then
                jobs[#jobs + 1] = name
            elseif name then
                print(('[p_mechanic] Map \'%s\': job \'%s\' ignored, it is not listed in Config.Jobs (config/main.lua)'):format(mapId, tostring(name)))
            end
        end
        if #jobs > 0 then
            splitCoords(map)
            map.id = mapId
            map.jobs = jobs
            map.job = jobs[1] -- the first job, for the few places that need just one
            map.label = map.label or Config.Jobs[jobs[1]].label
            map.tuningZones = map.tuningZones or {}
            map.lifters = map.lifters or {}
            map.dynos = map.dynos or {}
            map.stashes = map.stashes or {}
            map.ecuPcs = map.ecuPcs or {}
            Config.Locations[#Config.Locations + 1] = map
        else
            print(('[p_mechanic] Map \'%s\' skipped: none of its jobs are listed in Config.Jobs (config/main.lua)'):format(mapId))
        end
    else
        print(('[p_mechanic] Failed to load map \'%s\': %s'):format(mapId, map))
    end
end

function GetLocationById(id)
    for i = 1, #Config.Locations do
        if Config.Locations[i].id == id then return Config.Locations[i] end
    end
    return nil
end

--- True when the job works at this location
function LocationHasJob(location, jobName)
    if not location or not jobName then return false end
    for i = 1, #location.jobs do
        if location.jobs[i] == jobName then return true end
    end
    return false
end

--- A point that stands for the workshop on the map: its blip, else the first thing placed in it
function LocationAnchor(location)
    if not location then return nil end
    local function at(entry) return type(entry) == 'table' and entry.coords or nil end
    return at(location.blip)
        or at(location.tuningZones and location.tuningZones[1])
        or at(location.stashes and location.stashes[1])
        or at(location.workOrderStorage)
        or at(location.deliveryPoint)
        or (location.fleetGarage and at(location.fleetGarage.ped))
end

--- A workshop of the job. One job can run several workshops (the same job in several map files):
--- `near` - a player's server id (server side) or a vector3 - picks the one closest to it, which is
--- the workshop the player is working at. Without it: the job's first workshop.
function GetLocationByJob(jobName, near)
    local pos
    if type(near) == 'vector3' then
        pos = near
    elseif type(near) == 'number' and IsDuplicityVersion() then
        local ped = GetPlayerPed(near)
        if ped and ped ~= 0 then pos = GetEntityCoords(ped) end
    end
    local best, bestDistance
    for i = 1, #Config.Locations do
        local location = Config.Locations[i]
        if LocationHasJob(location, jobName) then
            if not pos then return location end
            local anchor = LocationAnchor(location)
            local distance = anchor and #(pos - vec3(anchor.x, anchor.y, anchor.z)) or math.huge
            if not best or distance < bestDistance then best, bestDistance = location, distance end
        end
    end
    return best
end

--- Every workshop of the job
function GetLocationsByJob(jobName)
    local list = {}
    for i = 1, #Config.Locations do
        if LocationHasJob(Config.Locations[i], jobName) then list[#list + 1] = Config.Locations[i] end
    end
    return list
end

--- Who owned a row written before rows carried their business: the first job of the first
--- workshop, which is where everything went until then
function LegacyJob()
    local first = Config.Locations[1]
    if first and first.jobs and first.jobs[1] then return first.jobs[1] end
    return next(Config.Jobs)
end

--- The parts storage of a job at a location. A workshop with one job keeps the plain id;
--- a shared workshop gives every job its own storage so their stock stays separate.
function WorkshopStashId(location, jobName)
    if not location then return 'mechanic_storage_main' end
    if #location.jobs <= 1 or not jobName then
        return ('mechanic_storage_%s'):format(location.id)
    end
    return ('mechanic_storage_%s_%s'):format(location.id, jobName)
end

function IsWorkshopJob(jobName)
    return jobName ~= nil and Config.Jobs[jobName] ~= nil
end

-- Returns the location whose tuning zone contains the coords
function GetTuningLocation(coords)
    for i = 1, #Config.Locations do
        local zones = Config.Locations[i].tuningZones
        for z = 1, #zones do
            if #(coords - zones[z].coords) <= zones[z].radius then
                return Config.Locations[i]
            end
        end
    end
    return nil
end
