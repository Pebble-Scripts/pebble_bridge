local createTextUI = PebbleBridge.loadModule("shared/textui")

---@param text string
---@param position TextUIPosition
---@param icon? string
local function show(text, position, icon)
    lib.showTextUI(text, { position = ("%s-center"):format(position), icon = icon })
end

local function hide()
    lib.hideTextUI()
end

return createTextUI({ show = show, hide = hide })
