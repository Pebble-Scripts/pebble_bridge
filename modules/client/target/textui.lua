---Target fallback for servers without a target resource: shows "[E] label" for the nearest valid option.

local SCAN_INTERVAL = 250
local POOL_RADIUS = 3.0
local INTERACT_KEY = 38

---@type table<integer, TargetOption[]>
local entityOptions = {}
---@type table<integer, TargetOption[]>
local modelOptions = {}
---@type TargetOption[]
local pedOptions = {}
---@type TargetOption[]
local playerOptions = {}
---@type TargetOption[]
local vehicleOptions = {}
---@type table<string, { contains: fun(coords: vector3): boolean, options: TargetOption[] }>
local zones = {}

---@class TextUiCandidate
---@field option TargetOption
---@field entity integer
---@field distance number

---@type TextUiCandidate?
local current
local shownLabel

---@param list TargetOption[]
---@param names string[]
---@return TargetOption[]
local function withoutNames(list, names)
    local remove = {}
    for i = 1, #names do remove[names[i]] = true end

    local kept = {}
    local size = 0
    for i = 1, #list do
        if not remove[list[i].name] then
            size += 1
            kept[size] = list[i]
        end
    end
    return kept
end

---@param options TargetOption[]
---@param entity integer
---@param distance number
---@param best TextUiCandidate?
---@return TextUiCandidate?
local function consider(options, entity, distance, best)
    for i = 1, #options do
        local option = options[i]
        if distance <= option.distance and (not best or distance < best.distance)
            and (not option.canInteract or option.canInteract(entity)) then
            best = { option = option, entity = entity, distance = distance }
        end
    end
    return best
end

---@param box TargetBox
---@param coords vector3
---@return boolean
local function isInsideBox(box, coords)
    if coords.z < box.minZ or coords.z > box.maxZ then return false end

    local heading = math.rad(-box.heading)
    local dx, dy = coords.x - box.coords.x, coords.y - box.coords.y
    local localX = dx * math.cos(heading) - dy * math.sin(heading)
    local localY = dx * math.sin(heading) + dy * math.cos(heading)
    return math.abs(localX) <= box.width / 2 and math.abs(localY) <= box.length / 2
end

---@param playerCoords vector3
---@return TextUiCandidate?
local function findBest(playerCoords)
    local best

    for entity, options in pairs(entityOptions) do
        if DoesEntityExist(entity) then
            best = consider(options, entity, #(GetEntityCoords(entity) - playerCoords), best)
        end
    end

    if next(modelOptions) then
        local objects = GetGamePool("CObject")
        for i = 1, #objects do
            local options = modelOptions[GetEntityModel(objects[i])]
            if options then
                local distance = #(GetEntityCoords(objects[i]) - playerCoords)
                if distance <= POOL_RADIUS then
                    best = consider(options, objects[i], distance, best)
                end
            end
        end
    end

    local peds = GetGamePool("CPed")
    for i = 1, #peds do
        local ped = peds[i]
        if ped ~= cache.ped then
            local distance = #(GetEntityCoords(ped) - playerCoords)
            if distance <= POOL_RADIUS then
                local options = IsPedAPlayer(ped) and playerOptions or modelOptions[GetEntityModel(ped)] or pedOptions
                best = consider(options, ped, distance, best)
            end
        end
    end

    if #vehicleOptions > 0 then
        local vehicles = GetGamePool("CVehicle")
        for i = 1, #vehicles do
            local distance = #(GetEntityCoords(vehicles[i]) - playerCoords)
            if distance <= POOL_RADIUS then
                best = consider(vehicleOptions, vehicles[i], distance, best)
            end
        end
    end

    for _, zone in pairs(zones) do
        if zone.contains(playerCoords) then
            best = consider(zone.options, 0, 0.0, best)
        end
    end

    return best
end

local function updatePrompt()
    local label = current and ("[E] %s"):format(current.option.label)
    if label == shownLabel then return end

    if label then
        PebbleBridge.TextUI.show(label)
    else
        PebbleBridge.TextUI.hide()
    end
    shownLabel = label
end

local function scanLoop()
    while true do
        current = findBest(GetEntityCoords(cache.ped))
        updatePrompt()
        Wait(SCAN_INTERVAL)
    end
end

local function inputLoop()
    while true do
        if current and IsControlJustReleased(0, INTERACT_KEY) then
            local selected = current
            current = nil
            updatePrompt()
            selected.option.onSelect(selected.entity)
        end
        Wait(current and 0 or SCAN_INTERVAL)
    end
end

CreateThread(scanLoop)
CreateThread(inputLoop)

---@type TargetBridge
local target = {}

function target.addLocalEntity(entity, options)
    entityOptions[entity] = options
end

function target.removeLocalEntity(entity, names)
    local options = entityOptions[entity]
    if not options then return end

    local kept = withoutNames(options, names)
    entityOptions[entity] = #kept > 0 and kept or nil
end

function target.addModels(models, options)
    for i = 1, #models do
        modelOptions[models[i]] = options
    end
end

function target.removeModels(models, names)
    for i = 1, #models do
        local options = modelOptions[models[i]]
        if options then
            local kept = withoutNames(options, names)
            modelOptions[models[i]] = #kept > 0 and kept or nil
        end
    end
end

function target.addGlobalPed(options)
    pedOptions = options
end

function target.removeGlobalPed(names)
    pedOptions = withoutNames(pedOptions, names)
end

function target.addGlobalPlayer(options)
    playerOptions = options
end

function target.removeGlobalPlayer(names)
    playerOptions = withoutNames(playerOptions, names)
end

function target.addGlobalVehicle(options)
    vehicleOptions = options
end

function target.removeGlobalVehicle(names)
    vehicleOptions = withoutNames(vehicleOptions, names)
end

function target.addBox(id, box, options)
    local function contains(coords)
        return isInsideBox(box, coords)
    end

    zones[id] = { contains = contains, options = options }
end

function target.addSphere(id, sphere, options)
    local function contains(coords)
        return #(coords - sphere.coords) <= sphere.radius
    end

    zones[id] = { contains = contains, options = options }
end

function target.removeBox(id)
    zones[id] = nil
end

return target
