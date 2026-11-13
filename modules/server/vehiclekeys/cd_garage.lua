local createPlateKeys = PebbleBridge.loadModule("shared/vehiclekeys")

---@param src number
---@param plate string
local function give(src, plate)
    TriggerClientEvent("cd_garage:AddKeys", src, plate)
end

---@param src number
---@param plate string
local function remove(src, plate)
    TriggerClientEvent("cd_garage:RemoveKeys", src, plate)
end

return createPlateKeys({ give = give, remove = remove })
