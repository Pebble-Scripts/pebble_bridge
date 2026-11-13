local createPlateKeys = PebbleBridge.loadModule("shared/vehiclekeys")

---@param src number
---@param plate string
local function give(src, plate)
    exports.wasabi_carlock:GiveKey(src, plate)
end

---@param src number
---@param plate string
local function remove(src, plate)
    exports.wasabi_carlock:RemoveKey(src, plate)
end

return createPlateKeys({ give = give, remove = remove })
