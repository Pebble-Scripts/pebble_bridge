local normalizeAlert = PebbleBridge.loadModule("shared/dispatch")

---@type DispatchBridge
local dispatch = {}

function dispatch.sendAlert(input)
    local alert = normalizeAlert(input)
    TriggerEvent("aty_dispatch:server:customDispatch",
        alert.title,
        alert.code,
        { street = "", road = "" },
        alert.coords,
        nil,
        nil,
        nil,
        nil,
        alert.blip.sprite,
        alert.jobs
    )
end

return dispatch
