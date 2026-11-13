---@type PhoneBridge
local phone = {}

---Without a phone resource, texts and phone notifications become regular notifications.
function phone.sendMessage(src, message)
    PebbleBridge.Notify.notify(src, { title = message.from, message = message.message })
    return true
end

function phone.sendNotification(src, notification)
    PebbleBridge.Notify.notify(src, { title = notification.title, message = notification.message })
end

return phone
