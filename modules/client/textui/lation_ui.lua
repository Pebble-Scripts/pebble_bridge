local createTextUI = PebbleBridge.loadModule("shared/textui")

---@param text string
---@param position TextUIPosition
---@param icon? string
local function show(text, position, icon)
    exports.lation_ui:showText({ description = text, position = ("%s-center"):format(position), icon = icon })
end

local function hide()
    exports.lation_ui:hideText()
end

return createTextUI({ show = show, hide = hide })
