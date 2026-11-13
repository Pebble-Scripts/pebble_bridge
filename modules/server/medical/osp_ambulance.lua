local isDeadByState = PebbleBridge.loadModule("shared/medical")

---@type MedicalBridge
local medical = { isDead = isDeadByState }

function medical.revive(src)
    TriggerClientEvent("hospital:client:Revive", src)
end

return medical
