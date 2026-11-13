---Fuel resources that only expose client exports: the vehicle's owner applies the change.

---@type FuelBridge
local fuel = {}

local SET_EVENT = ("%s:client:setFuel"):format(PebbleBridge.resource)

function fuel.get()
    error("Fuel.get is client only")
end

function fuel.set(vehicle, amount)
    local owner = NetworkGetEntityOwner(vehicle)
    if owner <= 0 then return end

    TriggerClientEvent(SET_EVENT, owner, NetworkGetNetworkIdFromEntity(vehicle), amount)
end

return fuel
