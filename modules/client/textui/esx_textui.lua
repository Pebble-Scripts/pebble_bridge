local createTextUI = PebbleBridge.loadModule("shared/textui")

---@param text string
local function show(text)
    exports.esx_textui:TextUI(text, "info")
end

local function hide()
    exports.esx_textui:HideUI()
end

return createTextUI({ show = show, hide = hide })
