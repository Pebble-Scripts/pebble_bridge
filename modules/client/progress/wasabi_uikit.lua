---wasabi_uikit takes ox_lib progress options.

---@type ProgressBridge
local progress = {}

local active = false

function progress.start(options)
    active = true
    local finished = exports.wasabi_uikit:ProgressBar(options, options.style or PebbleBridge.settings.progressStyle)
    active = false
    return finished == true
end

function progress.isActive()
    return active
end

return progress
