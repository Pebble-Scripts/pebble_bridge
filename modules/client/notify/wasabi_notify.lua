local TYPES = { inform = "info", success = "success", error = "error", warning = "warning" }

---@type NotifyBridge
local notify = {}

function notify.notify(options)
    exports.wasabi_notify:notify(options.title or "", options.message, options.duration or 5000, TYPES[options.type] or "info")
end

return notify
