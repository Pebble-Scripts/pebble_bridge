---@type FuelBridge
local fuel = {}

function fuel.get(vehicle)
    return GetVehicleFuelLevel(vehicle)
end

function fuel.set(vehicle, amount)
    exports.rcore_fuel:SetVehicleFuel(vehicle, amount)
end

return fuel
