---wasabi_uikit takes ox_lib input rows. Its alert dialog's return value is undocumented, so confirms use ox_lib.

---@type InputBridge
local input = {}

function input.dialog(heading, rows)
    return exports.wasabi_uikit:InputDialog(heading, rows)
end

input.confirm = PebbleBridge.loadModule("client/input/ox_lib").confirm

return input
