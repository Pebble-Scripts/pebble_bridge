---@type ClientFrameworkBridge
local framework = {}

function framework.onPlayerLoaded(callback)
    AddEventHandler("playerSpawned", callback)
end

function framework.onPlayerUnloaded(_callback) end

function framework.onJobChanged(_callback) end

function framework.isPlayerLoaded()
    return NetworkIsPlayerActive(cache.playerId)
end

function framework.canInteract()
    return not IsEntityDead(cache.ped) and not IsPedCuffed(cache.ped)
end

---License identifiers are server-only.
function framework.getIdentifier()
    return nil
end

function framework.getJob()
    return nil
end

function framework.getGang()
    return nil
end

return framework
