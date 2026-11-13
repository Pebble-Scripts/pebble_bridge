local isDeadByState = PebbleBridge.loadModule("shared/medical")

---@type MedicalBridge
local medical = { isDead = isDeadByState }

function medical.revive(src)
    TriggerClientEvent("qbx_medical:client:playerRevived", src)
end

return medical
