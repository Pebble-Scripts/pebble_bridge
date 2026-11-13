---@type PhoneBridge
local phone = {}

local gks = exports.gksphone

function phone.sendMessage(src, message)
    local number = gks:GetPhoneBySource(src)
    if not number then return false end

    local result = gks:SendMessage(tostring(message.from), tostring(number), message.message)
    return result ~= nil and result.status == true
end

function phone.sendNotification(src, notification)
    gks:sendNotification(src, {
        title = notification.title,
        message = notification.message,
        icon = "/html/img/icons/messages.png",
        duration = 5000,
        type = "info",
        buttonactive = false,
    })
end

return phone
