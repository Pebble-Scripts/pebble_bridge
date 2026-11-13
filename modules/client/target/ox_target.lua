local ox = exports.ox_target

---@param options TargetOption[]
---@return table[]
local function convert(options)
    local converted = {}
    for i = 1, #options do
        local option = options[i]
        converted[i] = {
            name = option.name,
            label = option.label,
            icon = ("fa-solid fa-%s"):format(option.icon or "box-open"),
            distance = option.distance,
            canInteract = option.canInteract,
            onSelect = function(data)
                option.onSelect(data.entity)
            end,
        }
    end
    return converted
end

---@type TargetBridge
local target = {}

---@type table<string, integer>
local boxIds = {}

function target.addLocalEntity(entity, options)
    ox:addLocalEntity(entity, convert(options))
end

function target.removeLocalEntity(entity, names)
    ox:removeLocalEntity(entity, names)
end

function target.addModels(models, options)
    ox:addModel(models, convert(options))
end

function target.removeModels(models, names)
    ox:removeModel(models, names)
end

function target.addGlobalPed(options)
    ox:addGlobalPed(convert(options))
end

function target.removeGlobalPed(names)
    ox:removeGlobalPed(names)
end

function target.addGlobalPlayer(options)
    ox:addGlobalPlayer(convert(options))
end

function target.removeGlobalPlayer(names)
    ox:removeGlobalPlayer(names)
end

function target.addGlobalVehicle(options)
    ox:addGlobalVehicle(convert(options))
end

function target.removeGlobalVehicle(names)
    ox:removeGlobalVehicle(names)
end

function target.addBox(id, box, options)
    target.removeBox(id)
    boxIds[id] = ox:addBoxZone({
        coords = vec3(box.coords.x, box.coords.y, (box.minZ + box.maxZ) / 2),
        size = vec3(box.width, box.length, box.maxZ - box.minZ),
        rotation = box.heading,
        options = convert(options),
    })
end

function target.addSphere(id, sphere, options)
    target.removeBox(id)
    boxIds[id] = ox:addSphereZone({
        coords = sphere.coords,
        radius = sphere.radius,
        options = convert(options),
    })
end

function target.removeBox(id)
    local zoneId = boxIds[id]
    if not zoneId then return end

    ox:removeZone(zoneId)
    boxIds[id] = nil
end

return target
