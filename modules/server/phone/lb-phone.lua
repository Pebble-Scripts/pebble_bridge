---@type PhoneBridge
local phone = {}

local lb = exports["lb-phone"]

function phone.sendMessage(src, message)
    local number = lb:GetEquippedPhoneNumber(src)
    if not number then return false end

    return lb:SendMessage(tostring(message.from), number, message.message) ~= false
end

function phone.sendNotification(src, notification)
    lb:SendNotification(src, { title = notification.title, content = notification.message })
end

return phone
