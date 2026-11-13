local qbx = exports.qbx_core

---@param job table
---@return BridgeJob
local function toJob(job)
    return {
        name = job.name,
        label = job.label,
        grade = job.grade.level,
        gradeLabel = job.grade.name,
        onDuty = job.onduty == true,
        isBoss = job.isboss == true,
    }
end

---@param gang table
---@return BridgeGang
local function toGang(gang)
    return {
        name = gang.name,
        label = gang.label,
        grade = gang.grade.level,
        gradeLabel = gang.grade.name,
        isBoss = gang.isboss == true,
    }
end

---@type FrameworkBridge
local framework = {}

function framework.getIdentifier(src)
    local player = qbx:GetPlayer(src)
    return player and player.PlayerData.citizenid
end

function framework.getSourceByIdentifier(identifier)
    local player = qbx:GetPlayerByCitizenId(identifier)
    return player and player.PlayerData.source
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

function framework.getMoney(src, account)
    return qbx:GetMoney(src, account) or 0
end

function framework.addMoney(src, account, amount, reason)
    return qbx:AddMoney(src, account, amount, reason) == true
end

function framework.removeMoney(src, account, amount, reason)
    return qbx:RemoveMoney(src, account, amount, reason) == true
end

function framework.getJob(src)
    local player = qbx:GetPlayer(src)
    return player and toJob(player.PlayerData.job)
end

function framework.getGang(src)
    local player = qbx:GetPlayer(src)
    return player and toGang(player.PlayerData.gang)
end

function framework.getMetadata(src, key)
    return qbx:GetMetadata(src, key)
end

function framework.setMetadata(src, key, value)
    qbx:SetMetadata(src, key, value)
end

function framework.registerUsableItem(name, callback)
    local function onUse(src, item)
        callback(src, { name = item.name, slot = item.slot, metadata = item.metadata or item.info })
    end

    qbx:CreateUseableItem(name, onUse)
end

function framework.onPlayerLoaded(callback)
    local function onLoaded(player)
        callback(player.PlayerData.source)
    end

    AddEventHandler("QBCore:Server:PlayerLoaded", onLoaded)
end

function framework.onPlayerUnloaded(callback)
    AddEventHandler("QBCore:Server:OnPlayerUnload", callback)
end

return framework
