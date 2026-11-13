---@type PhoneBridge
local phone = {}

---qs-smartphone-pro has no documented SMS export for scripts, so messages arrive as mail.
local qs = exports["qs-smartphone-pro"]

function phone.sendMessage(src, message)
    return qs:sendNewMail(src, { sender = tostring(message.from), subject = tostring(message.from), message = message.message }) ~= false
end

function phone.sendNotification(src, notification)
    local identifier = GetPlayerIdentifier(src --[[@as string]], 0)
    local number = qs:GetPhoneNumberFromIdentifier(identifier, false)
    if not number then return end

    qs:sendNotification(number, { app = "system", head = notification.title, msg = notification.message }, false)
end

return phone
