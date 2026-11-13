---@type FuelBridge
local fuel = {}

function fuel.get(vehicle)
    return Entity(vehicle).state.fuel or GetVehicleFuelLevel(vehicle)
end

function fuel.set(vehicle, amount)
    SetVehicleFuelLevel(vehicle, amount + 0.0)
    Entity(vehicle).state:set("fuel", amount, true)
end

return fuel
