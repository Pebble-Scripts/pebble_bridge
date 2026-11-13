---@type MenuBridge
local menu = {}

function menu.open(data)
    lib.registerContext(data)
    lib.showContext(data.id)
end

function menu.close()
    lib.hideContext(false)
end

return menu
