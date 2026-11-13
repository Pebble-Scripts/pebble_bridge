local isDeadByState = PebbleBridge.loadModule("shared/medical")

---@type MedicalBridge
local medical = { isDead = isDeadByState }

---Without a medical resource the bridge also checks framework metadata and revives with game natives.
local REVIVE_EVENT = ("%s:client:revive"):format(PebbleBridge.resource)

function medical.isDead(src)
    if isDeadByState(src) then return true end

    local framework = PebbleBridge.Framework --[[@as FrameworkBridge]]
    if PebbleBridge.frameworkName == "standalone" then
        local ped = GetPlayerPed(src --[[@as string]])
        return ped ~= 0 and GetEntityHealth(ped) <= 0
    end

    return framework.getMetadata(src, "isdead") == true or framework.getMetadata(src, "inlaststand") == true
end

function medical.revive(src)
    TriggerClientEvent(REVIVE_EVENT, src)
end

return medical
