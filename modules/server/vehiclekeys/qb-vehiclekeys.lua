local createPlateKeys = PebbleBridge.loadModule("shared/vehiclekeys")

---@param src number
---@param plate string
local function give(src, plate)
    exports["qb-vehiclekeys"]:GiveKeys(src, plate)
end

---@param src number
---@param plate string
local function remove(src, plate)
    exports["qb-vehiclekeys"]:RemoveKeys(src, plate)
end

return createPlateKeys({ give = give, remove = remove })
