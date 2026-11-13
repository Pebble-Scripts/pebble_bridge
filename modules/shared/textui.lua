---Builds a TextUI bridge from a provider's show and hide calls, tracking what is on screen.

---@class TextUIHandlers
---@field show fun(text: string, position: TextUIPosition, icon?: string)
---@field hide fun()

---@param handlers TextUIHandlers
---@return TextUIBridge
local function createTextUI(handlers)
    ---@type string?
    local shownText

    ---@type TextUIBridge
    local textUI = {}

    function textUI.show(text, options)
        options = options or {}
        handlers.show(text, options.position or "right", options.icon)
        shownText = text
    end

    function textUI.hide()
        if not shownText then return end

        handlers.hide()
        shownText = nil
    end

    function textUI.isOpen()
        return shownText ~= nil, shownText
    end

    return textUI
end

return createTextUI
