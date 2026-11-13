local normalizeAlert = PebbleBridge.loadModule("shared/dispatch")

---@type DispatchBridge
local dispatch = {}

function dispatch.sendAlert(input)
    local alert = normalizeAlert(input)
    TriggerEvent("qs-dispatch:server:CreateDispatchCall", {
        job = alert.jobs,
        callLocation = alert.coords,
        callCode = { code = alert.code, snippet = alert.title },
        message = alert.message,
        flashes = alert.priority,
        blip = {
            sprite = alert.blip.sprite,
            scale = alert.blip.scale,
            colour = alert.blip.colour,
            flashes = alert.blip.flash,
            text = alert.blip.text,
            time = alert.duration * 60000,
        },
    })
end

return dispatch
