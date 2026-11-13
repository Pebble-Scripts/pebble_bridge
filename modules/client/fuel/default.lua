---No fuel resource: the game's own fuel level.

---@type FuelBridge
local fuel = {}

function fuel.get(vehicle)
    return GetVehicleFuelLevel(vehicle)
end

function fuel.set(vehicle, amount)
    SetVehicleFuelLevel(vehicle, amount + 0.0)
end

return fuel
