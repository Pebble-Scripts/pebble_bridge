---The framework's own notifications; ox_lib without a framework.

local DEFAULT_DURATION = 5000
local QB_TYPES = { inform = "primary", success = "success", error = "error", warning = "warning" }
local ESX_TYPES = { inform = "info", success = "success", error = "error", warning = "warning" }

local frameworkName = PebbleBridge.frameworkName

---@type NotifyBridge
local notify = {}

if frameworkName == "qbx_core" then
    function notify.notify(options)
        exports.qbx_core:Notify(options.message, options.type or "inform", options.duration or DEFAULT_DURATION, options.title)
    end
elseif frameworkName == "qb-core" then
    local QBCore = exports["qb-core"]:GetCoreObject()

    function notify.notify(options)
        QBCore.Functions.Notify(options.message, QB_TYPES[options.type] or "primary", options.duration or DEFAULT_DURATION)
    end
elseif frameworkName == "es_extended" then
    local ESX = exports.es_extended:getSharedObject()

    function notify.notify(options)
        ESX.ShowNotification(options.message, ESX_TYPES[options.type] or "info", options.duration or DEFAULT_DURATION)
    end
else
    return PebbleBridge.loadModule("client/notify/ox_lib")
end

return notify
