---@type InputBridge
local input = {}

function input.dialog(heading, rows)
    return lib.inputDialog(heading, rows)
end

function input.confirm(data)
    return lib.alertDialog({ header = data.header, content = data.content, centered = true, cancel = true }) == "confirm"
end

return input
