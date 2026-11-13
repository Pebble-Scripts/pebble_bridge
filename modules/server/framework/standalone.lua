---@type FrameworkBridge
local framework = {}

function framework.getIdentifier(src)
    return GetPlayerIdentifierByType(src --[[@as string]], "license")
end

function framework.getName(src)
    return GetPlayerName(src)
end

function framework.hasGroup(src, group)
    return IsPlayerAceAllowed(src --[[@as string]], ("group.%s"):format(group))
end

function framework.notify(src, message, notifyType)
    TriggerClientEvent("ox_lib:notify", src, { description = message, type = notifyType })
end

return framework
