local createTextUI = PebbleBridge.loadModule("shared/textui")

---@param text string
local function show(text)
    exports["jg-textui"]:DrawText(text)
end

local function hide()
    exports["jg-textui"]:HideText()
end

return createTextUI({ show = show, hide = hide })
