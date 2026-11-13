local qbx = exports.qbx_core

---@type FrameworkBridge
local framework = {}

function framework.getIdentifier(src)
    local player = qbx:GetPlayer(src)
    return player and player.PlayerData.citizenid
end

function framework.getName(src)
    local player = qbx:GetPlayer(src)
    if not player then return GetPlayerName(src) end

    local charinfo = player.PlayerData.charinfo
    return ("%s %s"):format(charinfo.firstname, charinfo.lastname)
end

function framework.hasGroup(src, group)
    return qbx:HasPermission(src, group)
end

function framework.notify(src, message, notifyType)
    qbx:Notify(src, message, notifyType)
end

return framework
