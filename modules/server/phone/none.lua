---@type PhoneBridge
local phone = {}

---Without a phone resource, texts and phone notifications become framework notifications.
function phone.sendMessage(src, message)
    PebbleBridge.Framework.notify(src, ("%s: %s"):format(message.from, message.message), "inform")
    return true
end

function phone.sendNotification(src, notification)
    PebbleBridge.Framework.notify(src, ("%s: %s"):format(notification.title, notification.message), "inform")
end

return phone
