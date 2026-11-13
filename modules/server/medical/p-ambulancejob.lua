local isDeadByState = PebbleBridge.loadModule("shared/medical")

---@type MedicalBridge
local medical = { isDead = isDeadByState }

function medical.revive(src)
    TriggerClientEvent("p_ambulancejob/client/death/revive", src)
end

return medical
