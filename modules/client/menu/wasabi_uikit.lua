---wasabi_uikit context menus take ox_lib-style options.

---@type MenuBridge
local menu = {}

function menu.open(data)
    exports.wasabi_uikit:RegisterContextMenu({
        id = data.id,
        title = data.title,
        enableWalk = false,
        options = data.options,
    })
    exports.wasabi_uikit:OpenContextMenu(data.id)
end

function menu.close()
    exports.wasabi_uikit:CloseContextMenu()
end

return menu
