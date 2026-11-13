---@type AppearanceBridge
local appearance = {}

function appearance.get()
    return nil
end

function appearance.set()
    lib.print.warn("no appearance resource found; set pebble_bridge:appearance")
end

return appearance
