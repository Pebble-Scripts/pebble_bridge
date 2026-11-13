---Client fuel bridge for resources exposing GetFuel(vehicle) and SetFuel(vehicle, amount).

---@param resource string
---@return FuelBridge
local function createExportFuel(resource)
    local provider = exports[resource]

    ---@type FuelBridge
    local fuel = {}

    function fuel.get(vehicle)
        return provider:GetFuel(vehicle) or 0
    end

    function fuel.set(vehicle, amount)
        provider:SetFuel(vehicle, amount)
    end

    return fuel
end

return createExportFuel
