local normalizeAlert = PebbleBridge.loadModule("shared/dispatch")

---@type DispatchBridge
local dispatch = {}

function dispatch.sendAlert(input)
    local alert = normalizeAlert(input)
    TriggerEvent("cd_dispatch:AddNotification", {
        job_table = alert.jobs,
        coords = alert.coords,
        title = alert.title,
        message = alert.message,
        flash = alert.priority and 1 or 0,
        unique_id = tostring(math.random(1000000, 9999999)),
        sound = 1,
        blip = {
            sprite = alert.blip.sprite,
            scale = alert.blip.scale,
            colour = alert.blip.colour,
            flashes = alert.blip.flash,
            text = alert.blip.text,
            time = alert.duration,
            radius = 0,
        },
    })
end

return dispatch
