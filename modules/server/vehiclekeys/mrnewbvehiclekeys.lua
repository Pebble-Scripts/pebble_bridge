local createPlateKeys = PebbleBridge.loadModule("shared/vehiclekeys")

---@param src number
---@param plate string
local function give(src, plate)
    exports.MrNewbVehicleKeys:GiveKeysByPlate(src, plate)
end

---@param src number
---@param plate string
local function remove(src, plate)
    exports.MrNewbVehicleKeys:RemoveKeysByPlate(src, plate)
end

return createPlateKeys({ give = give, remove = remove })
