local QBCore = exports["qb-core"]:GetCoreObject()

local NOTIFY_TYPES = { inform = "primary", success = "success", error = "error" }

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
    local player = QBCore.Functions.GetPlayer(src)
    return player and player.PlayerData.citizenid
end

function framework.getSourceByIdentifier(identifier)
    local player = QBCore.Functions.GetPlayerByCitizenId(identifier)
    return player and player.PlayerData.source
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

function framework.getMoney(src, account)
    local player = QBCore.Functions.GetPlayer(src)
    return player and player.PlayerData.money[account] or 0
end

function framework.addMoney(src, account, amount, reason)
    local player = QBCore.Functions.GetPlayer(src)
    return player ~= nil and player.Functions.AddMoney(account, amount, reason) == true
end

function framework.removeMoney(src, account, amount, reason)
    local player = QBCore.Functions.GetPlayer(src)
    return player ~= nil and player.Functions.RemoveMoney(account, amount, reason) == true
end

function framework.getJob(src)
    local player = QBCore.Functions.GetPlayer(src)
    return player and toJob(player.PlayerData.job)
end

function framework.getGang(src)
    local player = QBCore.Functions.GetPlayer(src)
    return player and toGang(player.PlayerData.gang)
end

function framework.getMetadata(src, key)
    local player = QBCore.Functions.GetPlayer(src)
    return player and player.PlayerData.metadata[key]
end

function framework.setMetadata(src, key, value)
    local player = QBCore.Functions.GetPlayer(src)
    if player then player.Functions.SetMetaData(key, value) end
end

function framework.registerUsableItem(name, callback)
    local function onUse(src, item)
        callback(src, { name = item.name, slot = item.slot, metadata = item.info or item.metadata })
    end

    QBCore.Functions.CreateUseableItem(name, onUse)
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
