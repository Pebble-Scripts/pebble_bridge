local QBCore = exports["qb-core"]:GetCoreObject()

local NOTIFY_TYPES = { inform = "primary", success = "success", error = "error" }

---@type FrameworkBridge
local framework = {}

function framework.getIdentifier(src)
    local player = QBCore.Functions.GetPlayer(src)
    return player and player.PlayerData.citizenid
end

function framework.getName(src)
    local player = QBCore.Functions.GetPlayer(src)
    if not player then return GetPlayerName(src) end

    local charinfo = player.PlayerData.charinfo
    return ("%s %s"):format(charinfo.firstname, charinfo.lastname)
end

function framework.hasGroup(src, group)
    return QBCore.Functions.HasPermission(src, group)
end

function framework.notify(src, message, notifyType)
    TriggerClientEvent("QBCore:Notify", src, message, NOTIFY_TYPES[notifyType] or "primary")
end

return framework
