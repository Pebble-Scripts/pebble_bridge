local qb = exports["qb-target"]

---qb-target removes options by label, so remember which label each option name was registered with.
---@type table<string, string>
local labelByName = {}

---@param options TargetOption[]
---@return { options: table[], distance: number }
local function convert(options)
    local converted = {}
    local distance = 2.0

    for i = 1, #options do
        local option = options[i]
        labelByName[option.name] = option.label
        distance = math.max(distance, option.distance or 0)
        converted[i] = {
            type = "client",
            icon = option.icon and ("fas fa-%s"):format(option.icon) or "fas fa-box-open",
            label = option.label,
            canInteract = option.canInteract,
            action = function(entity)
                option.onSelect(entity)
            end,
        }
    end

    return { options = converted, distance = distance }
end

---@param names string[]
---@return string[]
local function toLabels(names)
    local labels = {}
    for i = 1, #names do
        labels[i] = labelByName[names[i]] or names[i]
    end
    return labels
end

---@type TargetBridge
local target = {}

function target.addLocalEntity(entity, options)
    qb:AddTargetEntity(entity, convert(options))
end

function target.removeLocalEntity(entity, names)
    qb:RemoveTargetEntity(entity, toLabels(names))
end

function target.addModels(models, options)
    qb:AddTargetModel(models, convert(options))
end

function target.removeModels(models, names)
    qb:RemoveTargetModel(models, toLabels(names))
end

function target.addGlobalPed(options)
    qb:AddGlobalPed(convert(options))
end

function target.removeGlobalPed(names)
    qb:RemoveGlobalPed(toLabels(names))
end

function target.addGlobalPlayer(options)
    qb:AddGlobalPlayer(convert(options))
end

function target.removeGlobalPlayer(names)
    qb:RemoveGlobalPlayer(toLabels(names))
end

function target.addGlobalVehicle(options)
    qb:AddGlobalVehicle(convert(options))
end

function target.removeGlobalVehicle(names)
    qb:RemoveGlobalVehicle(toLabels(names))
end

function target.addBox(id, box, options)
    qb:AddBoxZone(id, vec3(box.coords.x, box.coords.y, box.coords.z), box.length, box.width, {
        name = id,
        heading = box.heading,
        minZ = box.minZ,
        maxZ = box.maxZ,
        debugPoly = PebbleBridge.settings.debug,
    }, convert(options))
end

function target.addSphere(id, sphere, options)
    qb:AddCircleZone(id, sphere.coords, sphere.radius, {
        name = id,
        useZ = true,
        debugPoly = PebbleBridge.settings.debug,
    }, convert(options))
end

function target.removeBox(id)
    qb:RemoveZone(id)
end

return target
