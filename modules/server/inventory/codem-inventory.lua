local withBuiltinStashes = PebbleBridge.loadModule("server/inventory/builtin")

local codem = exports["codem-inventory"]

-- codem-inventory v1 does not document its image folder; this matches the default install.
local IMAGE_PATH = "nui://codem-inventory/html/itemimages/%s"

---@param name string
---@param item table
---@return ItemInfo
local function toItemInfo(name, item)
    return {
        name = name,
        label = item.label,
        weight = item.weight or 0,
        image = item.image and IMAGE_PATH:format(item.image),
    }
end

---codem-inventory v1 has no server API to fill a stash, so stashes open in the consumer resource's own loot window.
---@type InventoryBridge
local playerInventory = {}

function playerInventory.getItem(name)
    local item = codem:GetItemList()[name]
    return item and toItemInfo(name, item)
end

function playerInventory.getAllItems()
    local items = {}
    for name, item in pairs(codem:GetItemList()) do
        items[name] = toItemInfo(name, item)
    end
    return items
end

function playerInventory.count(src, name)
    return codem:GetItemsTotalAmount(src, name) or 0
end

function playerInventory.addItem(src, name, count, metadata)
    return codem:AddItem(src, name, count, nil, metadata) ~= false
end

function playerInventory.removeItem(src, name, count, slot)
    return codem:RemoveItem(src, name, count, slot) ~= false
end

return withBuiltinStashes(playerInventory)
