local ESX = exports.es_extended:getSharedObject()

local isDead = false

local function onDeath()
    isDead = true
end

local function onSpawn()
    isDead = false
end

AddEventHandler("esx:onPlayerDeath", onDeath)
AddEventHandler("esx:onPlayerSpawn", onSpawn)

---@param job table
---@return BridgeJob
local function toJob(job)
    return {
        name = job.name,
        label = job.label,
        grade = job.grade,
        gradeLabel = job.grade_label,
        onDuty = job.onDuty ~= false,
        isBoss = job.grade_name == "boss",
    }
end

---@type ClientFrameworkBridge
local framework = {}

function framework.onPlayerLoaded(callback)
    RegisterNetEvent("esx:playerLoaded", callback)
end

function framework.onPlayerUnloaded(callback)
    RegisterNetEvent("esx:onPlayerLogout", callback)
end

function framework.onJobChanged(callback)
    local function onSetJob(job)
        callback(toJob(job))
    end

    RegisterNetEvent("esx:setJob", onSetJob)
end

function framework.isPlayerLoaded()
    return ESX.IsPlayerLoaded()
end

function framework.canInteract()
    return not isDead and not IsPedCuffed(cache.ped)
end

function framework.getIdentifier()
    return ESX.GetPlayerData().identifier
end

function framework.getJob()
    local job = ESX.GetPlayerData().job
    return job and toJob(job)
end

function framework.getGang()
    return nil
end

return framework
