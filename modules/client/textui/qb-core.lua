local createTextUI = PebbleBridge.loadModule("shared/textui")

---@param text string
---@param position TextUIPosition
local function show(text, position)
    exports["qb-core"]:DrawText(text, position)
end

local function hide()
    exports["qb-core"]:HideText()
end

return createTextUI({ show = show, hide = hide })
