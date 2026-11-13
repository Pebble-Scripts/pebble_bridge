local createTextUI = PebbleBridge.loadModule("shared/textui")

---@param text string
---@param position TextUIPosition
local function show(text, position)
    exports.okokTextUI:Open(text, "darkblue", position == "left" and "left" or "right", false)
end

local function hide()
    exports.okokTextUI:Close()
end

return createTextUI({ show = show, hide = hide })
