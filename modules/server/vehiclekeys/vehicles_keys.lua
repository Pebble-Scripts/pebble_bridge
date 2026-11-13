local createPlateKeys = PebbleBridge.loadModule("shared/vehiclekeys")

---@param src number
---@param plate string
local function give(src, plate)
    exports.vehicles_keys:giveVehicleKeysToPlayerId(src, plate, "temporary")
end

---@param src number
---@param plate string
local function remove(src, plate)
    exports.vehicles_keys:removeKeysFromPlayerId(src, plate)
end

return createPlateKeys({ give = give, remove = remove })
