local normalizeAlert = PebbleBridge.loadModule("shared/dispatch")

---@type DispatchBridge
local dispatch = {}

function dispatch.sendAlert(input)
    local alert = normalizeAlert(input)
    TriggerEvent("ps-dispatch:server:notify", {
        jobs = alert.jobs,
        coords = alert.coords,
        code = alert.code,
        message = alert.title,
        length = alert.duration,
        flash = alert.priority,
        alert = {
            sprite = alert.blip.sprite,
            scale = alert.blip.scale,
            color = alert.blip.colour,
            flashes = alert.blip.flash,
            text = alert.blip.text,
            length = alert.duration,
        },
    })
end

return dispatch
