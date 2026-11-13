---@type FuelBridge
local fuel = {}

function fuel.get()
    error("Fuel.get is client only")
end

function fuel.set(vehicle, amount)
    exports["Renewed-Fuel"]:SetFuel(vehicle, amount)
end

return fuel
