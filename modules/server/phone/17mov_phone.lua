---@type PhoneBridge
local phone = {}

local mov = exports["17mov_Phone"]

function phone.sendMessage(src, message)
    return mov:Messages_SendMessageToSrc(src, message.message, message.from) ~= false
end

function phone.sendNotification(src, notification)
    mov:SendNotificationToSrc(src, { app = "SYSTEM", title = notification.title, message = notification.message })
end

return phone
