---ox_lib's logger, which sends to whichever service its own convars configure (Datadog, Fivemanage, Grafana Loki).

---@type LogBridge
local log = {}

function log.send(entry)
    local tags = { ("resource:%s"):format(PebbleBridge.resource), ("level:%s"):format(entry.level or "info") }
    local size = #tags

    for key, value in pairs(entry.fields or {}) do
        size += 1
        tags[size] = ("%s:%s"):format(key, tostring(value))
    end

    lib.logger(entry.src or 0, entry.event, entry.message, table.unpack(tags))
end

return log
