---Builds a vehicle keys bridge from two functions that take a player and a trimmed plate.

---@param vehicle integer
---@param plate? string
---@return string
local function resolvePlate(vehicle, plate)
    return ((plate or GetVehicleNumberPlateText(vehicle)):gsub("^%s+", ""):gsub("%s+$", ""))
end

---@class PlateKeyHandlers
---@field give fun(src: number, plate: string, vehicle: integer)
---@field remove fun(src: number, plate: string, vehicle: integer)

---@param handlers PlateKeyHandlers
---@return VehicleKeysBridge
local function createPlateKeys(handlers)
    ---@type VehicleKeysBridge
    local keys = {}

    function keys.give(src, vehicle, plate)
        handlers.give(src, resolvePlate(vehicle, plate), vehicle)
    end

    function keys.remove(src, vehicle, plate)
        handlers.remove(src, resolvePlate(vehicle, plate), vehicle)
    end

    return keys
end

return createPlateKeys
