---Appearance bridge for illenium-appearance and fivem-appearance, which share their client exports.

---@param resource string
---@return AppearanceBridge
local function createExportAppearance(resource)
    local provider = exports[resource]

    ---@type AppearanceBridge
    local appearance = {}

    function appearance.get(ped)
        return provider:getPedAppearance(ped)
    end

    function appearance.set(ped, data)
        if ped == cache.ped then
            provider:setPlayerAppearance(data)
            return
        end
        provider:setPedAppearance(ped, data)
    end

    return appearance
end

return createExportAppearance
