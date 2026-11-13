---Discord webhook embeds. The webhook comes from the entry or `set pebble_bridge:logWebhook` (keep it server-only).

local COLOURS = { info = 3447003, warn = 16763904, error = 15158332 }
local MAX_FIELDS = 25

---@type LogBridge
local log = {}

---@param status integer
---@param body? string
local function onResponse(status, body)
    if status >= 200 and status < 300 then return end
    lib.print.warn(("discord log failed with status %d: %s"):format(status, body or ""))
end

---@param entry LogEntry
---@return table[]
local function toFields(entry)
    local fields = {}
    local size = 0

    if entry.src then
        local framework = PebbleBridge.Framework --[[@as FrameworkBridge]]
        size += 1
        fields[size] = {
            name = "Player",
            value = ("%s (%s) [%d]"):format(framework.getName(entry.src), framework.getIdentifier(entry.src) or "?", entry.src),
        }
    end

    for key, value in pairs(entry.fields or {}) do
        if size >= MAX_FIELDS then break end
        size += 1
        fields[size] = { name = tostring(key), value = tostring(value), inline = true }
    end

    return fields
end

function log.send(entry)
    local webhook = entry.webhook or PebbleBridge.settings.logWebhook
    if not webhook or webhook == "" then
        lib.print.warn("discord log skipped: no webhook; set pebble_bridge:logWebhook")
        return
    end

    local payload = json.encode({
        username = PebbleBridge.resource,
        embeds = { {
            title = entry.event,
            description = entry.message,
            color = COLOURS[entry.level or "info"] or COLOURS.info,
            fields = toFields(entry),
            footer = { text = PebbleBridge.resource },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        } },
    })

    PerformHttpRequest(webhook, onResponse, "POST", payload, { ["Content-Type"] = "application/json" })
end

return log
