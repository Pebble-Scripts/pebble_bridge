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


function playerInventory.getPlayerItems(src)
    local identifier = PebbleBridge.Framework.getIdentifier(src)
    local items = {}
    local size = 0
    if not identifier then return items end

    for slot, item in pairs(codem:GetInventory(identifier, src) or {}) do
        size += 1
        items[size] = { name = item.name, count = item.amount, slot = tonumber(item.slot or slot), metadata = item.info or {} }
    end
    return items
end

function playerInventory.setItemMetadata(src, slot, metadata)
    if not PebbleBridge.Inventory.getItemBySlot(src, slot) then return false end

    codem:SetItemMetadata(src, slot, metadata)
    return true
end

return withBuiltinStashes(playerInventory)
