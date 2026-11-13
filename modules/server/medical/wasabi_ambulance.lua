local isDeadByState = PebbleBridge.loadModule("shared/medical")

---@type MedicalBridge
local medical = { isDead = isDeadByState }

---Serves wasabi_ambulance and wasabi_ambulance_v2, which share their exports.
function medical.revive(src)
    exports[PebbleBridge.medicalName]:RevivePlayer(src)
end

return medical
