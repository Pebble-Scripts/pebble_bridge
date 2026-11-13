local normalizeAlert = PebbleBridge.loadModule("shared/dispatch")

---@type DispatchBridge
local dispatch = {}

---Without a dispatch resource, on-duty players of the jobs get a notification and a temporary blip.
function dispatch.sendAlert(input)
    local alert = normalizeAlert(input)
    local framework = PebbleBridge.Framework --[[@as FrameworkBridge]]
    local players = framework.getPlayersOnDuty(alert.jobs)
    local event = ("%s:client:dispatchBlip"):format(PebbleBridge.resource)

    for i = 1, #players do
        PebbleBridge.Notify.notify(players[i], { title = ("%s %s"):format(alert.code, alert.title), message = alert.message })
        TriggerClientEvent(event, players[i], alert.coords, alert.blip, alert.duration)
    end
end

return dispatch
