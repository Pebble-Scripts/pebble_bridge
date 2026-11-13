local createTextUI = PebbleBridge.loadModule("shared/textui")

---@param text string
local function show(text)
    TriggerEvent("cd_drawtextui:ShowUI", "show", text)
end

local function hide()
    TriggerEvent("cd_drawtextui:HideUI")
end

return createTextUI({ show = show, hide = hide })
