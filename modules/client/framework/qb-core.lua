local QBCore = exports["qb-core"]:GetCoreObject()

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

---@type ClientFrameworkBridge
local framework = {}

function framework.onPlayerLoaded(callback)
    RegisterNetEvent("QBCore:Client:OnPlayerLoaded", callback)
end

function framework.onPlayerUnloaded(callback)
    RegisterNetEvent("QBCore:Client:OnPlayerUnload", callback)
end

function framework.onJobChanged(callback)
    local function onJobUpdate(job)
        callback(toJob(job))
    end

    RegisterNetEvent("QBCore:Client:OnJobUpdate", onJobUpdate)
end

function framework.isPlayerLoaded()
    return LocalPlayer.state.isLoggedIn == true
end

function framework.canInteract()
    local metadata = QBCore.Functions.GetPlayerData().metadata
    return not metadata.isdead and not metadata.inlaststand and not metadata.ishandcuffed
end

function framework.getIdentifier()
    return QBCore.Functions.GetPlayerData().citizenid
end

function framework.getJob()
    local job = QBCore.Functions.GetPlayerData().job
    return job and toJob(job)
end

function framework.getGang()
    local gang = QBCore.Functions.GetPlayerData().gang
    return gang and {
        name = gang.name,
        label = gang.label,
        grade = gang.grade.level,
        gradeLabel = gang.grade.name,
        isBoss = gang.isboss == true,
    }
end

return framework
