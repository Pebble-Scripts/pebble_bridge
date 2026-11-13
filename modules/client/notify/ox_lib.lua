---@type NotifyBridge
local notify = {}

function notify.notify(options)
    lib.notify({
        title = options.title,
        description = options.message,
        type = options.type or "inform",
        duration = options.duration,
    })
end

return notify
