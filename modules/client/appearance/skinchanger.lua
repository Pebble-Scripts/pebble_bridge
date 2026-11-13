---esx_skin / skinchanger only manage the local player's ped.
---@type AppearanceBridge
local appearance = {}

function appearance.get()
    local skin

    local function onSkin(result)
        skin = result
    end

    TriggerEvent("skinchanger:getSkin", onSkin)
    return skin
end

function appearance.set(_ped, data)
    TriggerEvent("skinchanger:loadSkin", data)
end

return appearance
