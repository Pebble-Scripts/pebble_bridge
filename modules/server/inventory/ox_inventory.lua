local createOxStyleInventory = PebbleBridge.loadModule("server/inventory/oxstyle")

local IMAGE_PATH = "nui://ox_inventory/web/images/%s"

---@param item table
---@return string
local function imageFor(item)
    local image = item.client and item.client.image
    return image or IMAGE_PATH:format(item.name .. ".png")
end

return createOxStyleInventory({ resource = "ox_inventory", imageFor = imageFor })
