local normalizeAlert = PebbleBridge.loadModule("shared/dispatch")

---@type DispatchBridge
local dispatch = {}

function dispatch.sendAlert(input)
    local alert = normalizeAlert(input)
    exports.tk_dispatch:addCall({
        title = alert.title,
        code = alert.code,
        message = alert.message,
        coords = alert.coords,
        flash = alert.priority,
        playSound = true,
        jobs = alert.jobs,
        blip = {
            sprite = alert.blip.sprite,
            scale = alert.blip.scale,
            color = alert.blip.colour,
            flash = alert.blip.flash,
        },
    })
end

return dispatch
