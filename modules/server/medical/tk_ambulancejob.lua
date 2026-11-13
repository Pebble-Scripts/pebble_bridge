local isDeadByState = PebbleBridge.loadModule("shared/medical")

---@type MedicalBridge
local medical = { isDead = isDeadByState }

function medical.revive(src)
    exports.tk_ambulancejob:revive(src, true)
end

return medical
