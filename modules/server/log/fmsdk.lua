---Fivemanage through its fmsdk resource.

---@type LogBridge
local log = {}

function log.send(entry)
    local metadata = { event = entry.event, resource = PebbleBridge.resource, playerSource = entry.src }
    for key, value in pairs(entry.fields or {}) do
        metadata[key] = value
    end

    exports.fmsdk:LogMessage(entry.level or "info", entry.message, metadata)
end

return log
