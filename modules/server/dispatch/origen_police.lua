local normalizeAlert = PebbleBridge.loadModule("shared/dispatch")

---@type DispatchBridge
local dispatch = {}

function dispatch.sendAlert(input)
    local alert = normalizeAlert(input)
    for i = 1, #alert.jobs do
        exports.origen_police:SendAlert({
            coords = alert.coords,
            title = alert.title,
            type = "GENERAL",
            message = alert.message,
            job = alert.jobs[i],
        })
    end
end

return dispatch
