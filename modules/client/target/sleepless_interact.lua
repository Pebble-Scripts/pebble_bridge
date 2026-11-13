---sleepless_interact takes ox_target-style options, so options convert the same way.
local interact = exports.sleepless_interact

---@param options TargetOption[]
---@return table[]
local function convert(options)
    local converted = {}
    for i = 1, #options do
        local option = options[i]
        local function onSelect(data)
            option.onSelect(data.entity)
        end

        converted[i] = {
            name = option.name,
            label = option.label,
            icon = ("fa-solid fa-%s"):format(option.icon or "box-open"),
            distance = option.distance,
            canInteract = option.canInteract,
            onSelect = onSelect,
        }
    end
    return converted
end

---@type TargetBridge
local target = {}

---@type table<string, any>
local zoneIds = {}

function target.addLocalEntity(entity, options)
    interact:addLocalEntity(entity, convert(options))
end

function target.removeLocalEntity(entity, names)
    interact:removeLocalEntity(entity, names)
end

function target.addModels(models, options)
    interact:addModel(models, convert(options))
end

function target.removeModels(models, names)
    interact:removeModel(models, names)
end

function target.addGlobalPed(options)
    interact:addGlobalPed(convert(options))
end

function target.removeGlobalPed(names)
    interact:removeGlobalPed(names)
end

function target.addGlobalPlayer(options)
    interact:addGlobalPlayer(convert(options))
end

function target.removeGlobalPlayer(names)
    interact:removeGlobalPlayer(names)
end

function target.addGlobalVehicle(options)
    interact:addGlobalVehicle(convert(options))
end

function target.removeGlobalVehicle(names)
    interact:removeGlobalVehicle(names)
end

---sleepless_interact has no zones, only interaction points, so a box becomes a point at its centre.
function target.addBox(id, box, options)
    target.removeBox(id)
    zoneIds[id] = interact:addCoords(vec3(box.coords.x, box.coords.y, (box.minZ + box.maxZ) / 2), convert(options))
end

function target.addSphere(id, sphere, options)
    target.removeBox(id)
    zoneIds[id] = interact:addCoords(sphere.coords, convert(options))
end

function target.removeBox(id)
    local zoneId = zoneIds[id]
    if not zoneId then return end

    interact:removeCoords(zoneId)
    zoneIds[id] = nil
end

return target
