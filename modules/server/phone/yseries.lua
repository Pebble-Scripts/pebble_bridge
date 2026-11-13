---@type PhoneBridge
local phone = {}

local yseries = exports.yseries

function phone.sendMessage(src, message)
    local number = yseries:GetPhoneNumberBySourceId(src)
    if not number then return false end

    local from = tostring(message.from):gsub("-", "")
    return yseries:SendMessageTo(from, number, message.message) ~= false
end

function phone.sendNotification(src, notification)
    local number = yseries:GetPhoneNumberBySourceId(src)
    if not number then return end

    yseries:SendNotification({
        app = "email",
        title = notification.title,
        text = notification.message,
        timeout = 5000,
    }, "phoneNumber", number)
end

return phone
