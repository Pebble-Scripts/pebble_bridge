---lation_ui takes ox_lib progress options, with props always as a list.

---@type ProgressBridge
local progress = {}

local active = false

---@param prop? table
---@return table[]?
local function toPropList(prop)
    if not prop then return nil end
    return prop.model and { prop } or prop
end

function progress.start(options)
    active = true
    local finished = exports.lation_ui:progressBar({
        label = options.label,
        description = options.description,
        duration = options.duration,
        useWhileDead = options.useWhileDead,
        canCancel = options.canCancel,
        disable = options.disable,
        anim = options.anim,
        prop = toPropList(options.prop),
    })
    active = false
    return finished == true
end

function progress.isActive()
    return active
end

return progress
