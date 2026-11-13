---@type ProgressBridge
local progress = {}

function progress.start(options)
    local style = options.style or PebbleBridge.settings.progressStyle
    if style == "circle" then
        return lib.progressCircle(options) == true
    end
    return lib.progressBar(options) == true
end

function progress.isActive()
    return lib.progressActive() == true
end

return progress
