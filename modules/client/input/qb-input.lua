---qb-input: ox_lib rows are converted to qb-input fields and the keyed result back to a list. Confirms use ox_lib.

local QB_TYPES = { input = "text", textarea = "text", number = "number", select = "select", checkbox = "radio" }
local YES_NO = { { value = "true", text = "Yes" }, { value = "false", text = "No" } }

---@param options? { value: any, label: string }[]
---@return { value: any, text: string }[]?
local function toQBOptions(options)
    if not options then return nil end

    local converted = {}
    for i = 1, #options do
        converted[i] = { value = options[i].value, text = options[i].label }
    end
    return converted
end

---@param row InputRow
---@param index integer
---@return table
local function toQBField(row, index)
    local isCheckbox = row.type == "checkbox"
    return {
        text = row.label,
        name = tostring(index),
        type = QB_TYPES[row.type] or "text",
        isRequired = row.required == true,
        default = isCheckbox and tostring(row.checked == true) or row.default,
        options = isCheckbox and YES_NO or toQBOptions(row.options),
    }
end

---@param row InputRow
---@param value any
---@return any
local function fromQBValue(row, value)
    if row.type == "number" then return tonumber(value) end
    if row.type == "checkbox" then return value == "true" end
    if value == "" then return nil end
    return value
end

---@type InputBridge
local input = {}

function input.dialog(heading, rows)
    local fields = {}
    for i = 1, #rows do
        fields[i] = toQBField(rows[i], i)
    end

    local result = exports["qb-input"]:ShowInput({ header = heading, submitText = "Confirm", inputs = fields })
    if not result then return nil end

    local values = {}
    for i = 1, #rows do
        values[i] = fromQBValue(rows[i], result[tostring(i)])
    end
    return values
end

input.confirm = PebbleBridge.loadModule("client/input/ox_lib").confirm

return input
