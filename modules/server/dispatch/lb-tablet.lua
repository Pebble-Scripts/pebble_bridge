local normalizeAlert = PebbleBridge.loadModule("shared/dispatch")

---@type DispatchBridge
local dispatch = {}

function dispatch.sendAlert(input)
    local alert = normalizeAlert(input)
    for i = 1, #alert.jobs do
        exports["lb-tablet"]:AddDispatch({
            priority = alert.priority and "high" or "medium",
            code = alert.code,
            title = alert.title,
            description = alert.message,
            location = { label = alert.blip.text, coords = vec2(alert.coords.x, alert.coords.y) },
            time = alert.duration * 60,
            job = alert.jobs[i],
            blip = {
                sprite = alert.blip.sprite,
                color = alert.blip.colour,
                size = alert.blip.scale,
                label = alert.blip.text,
            },
        })
    end
end

return dispatch
