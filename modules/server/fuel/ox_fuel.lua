---@type FuelBridge
local fuel = {}

function fuel.get()
    error("Fuel.get is client only")
end

function fuel.set(vehicle, amount)
    Entity(vehicle).state:set("fuel", amount, true)
end

return fuel
