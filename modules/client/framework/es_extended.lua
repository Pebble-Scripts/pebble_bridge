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

---@type ClientFrameworkBridge
local framework = {}

function framework.onPlayerLoaded(callback)
    RegisterNetEvent("esx:playerLoaded", callback)
end

function framework.onPlayerUnloaded(callback)
    RegisterNetEvent("esx:onPlayerLogout", callback)
end

function framework.isPlayerLoaded()
    return ESX.IsPlayerLoaded()
end

function framework.canInteract()
    return not isDead and not IsPedCuffed(cache.ped)
end

return framework
