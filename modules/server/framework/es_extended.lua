local ESX = exports.es_extended:getSharedObject()

local ACCOUNTS = { cash = "money", bank = "bank" }

---@type FrameworkBridge
local framework = {}

function framework.getIdentifier(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    return xPlayer and xPlayer.identifier
end

function framework.getSourceByIdentifier(identifier)
    local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    return xPlayer and xPlayer.source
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

function framework.getMoney(src, account)
    local xPlayer = ESX.GetPlayerFromId(src)
    local found = xPlayer and xPlayer.getAccount(ACCOUNTS[account] or account)
    return found and found.money or 0
end

function framework.addMoney(src, account, amount, reason)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return false end

    xPlayer.addAccountMoney(ACCOUNTS[account] or account, amount, reason)
    return true
end

function framework.removeMoney(src, account, amount, reason)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or framework.getMoney(src, account) < amount then return false end

    xPlayer.removeAccountMoney(ACCOUNTS[account] or account, amount, reason)
    return true
end

function framework.getJob(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return nil end

    local job = xPlayer.getJob()
    return {
        name = job.name,
        label = job.label,
        grade = job.grade,
        gradeLabel = job.grade_label,
        onDuty = job.onDuty ~= false,
        isBoss = job.grade_name == "boss",
    }
end

function framework.getGang()
    return nil
end

function framework.getMetadata(src, key)
    local xPlayer = ESX.GetPlayerFromId(src)
    return xPlayer and xPlayer.getMeta(key)
end

function framework.setMetadata(src, key, value)
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then xPlayer.setMeta(key, value) end
end

function framework.registerUsableItem(name, callback)
    local function onUse(src, itemName, item)
        callback(src, { name = itemName, slot = item and item.slot, metadata = item and item.metadata })
    end

    ESX.RegisterUsableItem(name, onUse)
end

function framework.onPlayerLoaded(callback)
    AddEventHandler("esx:playerLoaded", callback)
end

function framework.onPlayerUnloaded(callback)
    AddEventHandler("esx:playerDropped", callback)
    AddEventHandler("esx:playerLogout", callback)
end

return framework
