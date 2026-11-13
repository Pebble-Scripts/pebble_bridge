local TYPES = { inform = "info", success = "success", error = "error", warning = "warning" }

---@type NotifyBridge
local notify = {}

function notify.notify(options)
    exports.lation_ui:notify({
        title = options.title,
        message = options.message,
        type = TYPES[options.type] or "info",
        duration = options.duration or 5000,
    })
end

return notify
