---lation_ui takes ox_lib input rows and alert data.

---@type InputBridge
local input = {}

function input.dialog(heading, rows)
    return exports.lation_ui:input({ title = heading, options = rows })
end

function input.confirm(data)
    return exports.lation_ui:alert({ header = data.header, content = data.content, cancel = true }) == "confirm"
end

return input
