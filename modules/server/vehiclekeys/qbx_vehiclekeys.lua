local createPlateKeys = PebbleBridge.loadModule("shared/vehiclekeys")

---@param src number
---@param _plate string
---@param vehicle integer
local function give(src, _plate, vehicle)
    exports.qbx_vehiclekeys:GiveKeys(src, vehicle)
end

---@param src number
---@param _plate string
---@param vehicle integer
local function remove(src, _plate, vehicle)
    exports.qbx_vehiclekeys:RemoveKeys(src, vehicle)
end

return createPlateKeys({ give = give, remove = remove })
