local createOxStyleInventory = PebbleBridge.loadModule("server/inventory/oxstyle")

local imagePath = exports["codem-inventoryv2"]:imagePath()

---@param item table
---@return string
local function imageFor(item)
    local file = item.client and item.client.image or item.name .. ".png"
    return ("%s/%s"):format(imagePath, file)
end

return createOxStyleInventory({ resource = "codem-inventoryv2", imageFor = imageFor })
