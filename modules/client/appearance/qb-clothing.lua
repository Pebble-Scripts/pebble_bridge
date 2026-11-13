---qb-clothing can load a skin but has no way to read one back.
---@type AppearanceBridge
local appearance = {}

function appearance.get()
    return nil
end

function appearance.set(ped, data)
    TriggerEvent("qb-clothing:client:loadPlayerClothing", data, ped)
end

return appearance
