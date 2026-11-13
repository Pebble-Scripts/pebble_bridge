local ESX = exports.es_extended:getSharedObject()

---@type FrameworkBridge
local framework = {}

function framework.getIdentifier(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    return xPlayer and xPlayer.identifier
end

function framework.getName(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    return xPlayer and xPlayer.getName() or GetPlayerName(src)
end

function framework.hasGroup(src, group)
    local xPlayer = ESX.GetPlayerFromId(src)
    return xPlayer ~= nil and xPlayer.getGroup() == group
end

function framework.notify(src, message, notifyType)
    TriggerClientEvent("esx:showNotification", src, message, notifyType == "inform" and "info" or notifyType)
end

return framework
