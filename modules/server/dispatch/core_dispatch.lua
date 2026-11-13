local normalizeAlert = PebbleBridge.loadModule("shared/dispatch")

---@type DispatchBridge
local dispatch = {}

function dispatch.sendAlert(input)
    local alert = normalizeAlert(input)
    for i = 1, #alert.jobs do
        exports.core_dispatch:sendAlert({
            code = alert.code,
            message = alert.message,
            extraInfo = {},
            coords = alert.coords,
            priority = alert.priority,
            job = alert.jobs[i],
            time = alert.duration * 60000,
            blip = alert.blip.sprite,
            color = alert.blip.colour,
        })
    end
end

return dispatch
