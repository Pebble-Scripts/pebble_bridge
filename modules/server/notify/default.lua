---Notifications are drawn on the client, so the server forwards them to the player's copy of the bridge.

local NOTIFY_EVENT = ("%s:client:notify"):format(PebbleBridge.resource)

---@type ServerNotifyBridge
local notify = {}

function notify.notify(src, options)
    TriggerClientEvent(NOTIFY_EVENT, src, options)
end

return notify
