---qb-menu: the title becomes a header row and each option runs its onSelect through qb-menu's isAction.

---@type MenuBridge
local menu = {}

---@param option MenuOption
---@return fun()
local function createAction(option)
    local function runAction()
        if option.onSelect then option.onSelect(option.args) end
    end

    return runAction
end

function menu.open(data)
    local rows = { { header = data.title, isMenuHeader = true } }
    local size = 1

    for i = 1, #data.options do
        local option = data.options[i]
        size += 1
        rows[size] = {
            header = option.title,
            txt = option.description,
            icon = option.icon and ("fas fa-%s"):format(option.icon),
            disabled = option.disabled,
            params = { isAction = true, event = createAction(option) },
        }
    end

    exports["qb-menu"]:openMenu(rows)
end

function menu.close()
    exports["qb-menu"]:closeMenu()
end

return menu
