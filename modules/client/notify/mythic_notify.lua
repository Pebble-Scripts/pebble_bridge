---mythic_notify only knows inform, success and error.
local TYPES = { inform = "inform", success = "success", error = "error", warning = "error" }

---@type NotifyBridge
local notify = {}

function notify.notify(options)
    exports.mythic_notify:SendAlert(TYPES[options.type] or "inform", options.message, options.duration or 5000)
end

return notify
