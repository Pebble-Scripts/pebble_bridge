local isDeadByState = PebbleBridge.loadModule("shared/medical")

---@type MedicalBridge
local medical = { isDead = isDeadByState }

function medical.revive(src)
    TriggerClientEvent("esx_ambulancejob:revive", src)
end

return medical
