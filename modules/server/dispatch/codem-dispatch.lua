local normalizeAlert = PebbleBridge.loadModule("shared/dispatch")

---@type DispatchBridge
local dispatch = {}

function dispatch.sendAlert(input)
    local alert = normalizeAlert(input)
    exports["codem-dispatch"]:CustomDispatch({
        type = alert.code,
        header = alert.title,
        text = alert.message,
        code = alert.code,
        coords = alert.coords,
        jobs = alert.jobs,
    })
end

return dispatch
