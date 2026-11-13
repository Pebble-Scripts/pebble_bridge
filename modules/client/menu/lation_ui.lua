---lation_ui menus take ox_lib context data.

---@type MenuBridge
local menu = {}

function menu.open(data)
    exports.lation_ui:registerMenu(data)
    exports.lation_ui:showMenu(data.id)
end

function menu.close()
    exports.lation_ui:hideMenu()
end

return menu
