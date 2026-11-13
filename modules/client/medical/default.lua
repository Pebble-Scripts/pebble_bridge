local isDeadByState = PebbleBridge.loadModule("shared/medical")

---@type MedicalBridge
local medical = {}

function medical.isDead(src)
    if src == nil or src == cache.serverId then
        return isDeadByState(cache.serverId) or IsEntityDead(cache.ped)
    end
    return isDeadByState(src)
end

function medical.revive()
    error("Medical.revive is server only")
end

return medical
