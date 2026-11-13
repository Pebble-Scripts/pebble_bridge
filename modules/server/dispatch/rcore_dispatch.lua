local normalizeAlert = PebbleBridge.loadModule("shared/dispatch")

---@type DispatchBridge
local dispatch = {}

function dispatch.sendAlert(input)
    local alert = normalizeAlert(input)
    TriggerEvent("rcore_dispatch:server:sendAlert", {
        code = alert.code,
        default_priority = alert.priority and "high" or "medium",
        coords = alert.coords,
        job = alert.jobs,
        text = alert.message,
        type = "alerts",
        blip_time = alert.duration * 60,
        blip = {
            sprite = alert.blip.sprite,
            colour = alert.blip.colour,
            scale = alert.blip.scale,
            text = alert.blip.text,
        },
    })
end

return dispatch
