local TYPES = { inform = "info", success = "success", error = "error", warning = "warning" }

---@type NotifyBridge
local notify = {}

function notify.notify(options)
    exports.okokNotify:Alert(options.title or "", options.message, options.duration or 5000, TYPES[options.type] or "info", false)
end

return notify
