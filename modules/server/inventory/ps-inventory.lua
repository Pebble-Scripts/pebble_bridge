local withBuiltinStashes = PebbleBridge.loadModule("server/inventory/builtin")

local ps = exports["ps-inventory"]
local QBCore = exports["qb-core"]:GetCoreObject()

local IMAGE_PATH = "nui://ps-inventory/html/images/%s"
local REASON = PebbleBridge.resource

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

---ps-inventory has no server API to fill a stash, so stashes open in the consumer resource's own loot window.
---@type InventoryBridge
local playerInventory = {}

function playerInventory.getItem(name)
    local item = QBCore.Shared.Items[name:lower()]
    return item and toItemInfo(name, item)
end

function playerInventory.getAllItems()
    local items = {}
    for name, item in pairs(QBCore.Shared.Items) do
        items[name] = toItemInfo(name, item)
    end
    return items
end

function playerInventory.count(src, name)
    local total = 0
    local stacks = ps:GetItemsByName(src, name) or {}
    for i = 1, #stacks do
        total += stacks[i].amount or 0
    end
    return total
end

function playerInventory.addItem(src, name, count, metadata)
    return ps:AddItem(src, name, count, false, metadata, REASON) == true
end

function playerInventory.removeItem(src, name, count, slot)
    return ps:RemoveItem(src, name, count, slot) == true
end

return withBuiltinStashes(playerInventory)
