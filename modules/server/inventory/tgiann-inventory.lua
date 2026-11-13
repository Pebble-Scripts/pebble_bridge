local tgiann = exports["tgiann-inventory"]

local IMAGE_PATH = "nui://inventory_images/images/%s"

---@type table<string, string>
local stashHooks = {}

---@param value string
---@return string
local function escapePattern(value)
    return (value:gsub("%p", "%%%0"))
end

---@param name string
---@param item table
---@return ItemInfo
local function toItemInfo(name, item)
    return {
        name = name,
        label = item.label,
        weight = item.weight or 0,
        image = IMAGE_PATH:format(item.image or name .. ".webp"),
    }
end

---@type InventoryBridge
local inventory = {}

function inventory.getItem(name)
    local item = tgiann:Items(name)
    return item and toItemInfo(name, item)
end

function inventory.getAllItems()
    local items = {}
    for name, item in pairs(tgiann:Items()) do
        items[name] = toItemInfo(name, item)
    end
    return items
end

function inventory.count(src, name, metadata)
    return tgiann:GetItemCount(src, name, metadata) or 0
end

function inventory.addItem(inv, name, count, metadata)
    return tgiann:AddItem(inv, name, count, nil, metadata) == true
end

function inventory.removeItem(inv, name, count, slot)
    return tgiann:RemoveItem(inv, name, count, slot) == true
end

function inventory.createTempStash(options)
    return tgiann:CreateTemporaryStash({
        label = options.label,
        slots = options.slots,
        maxWeight = options.maxWeight,
        items = options.items,
    })
end

function inventory.openStash(src, stashId)
    tgiann:ForceOpenInventory(src, "stash", stashId)
end

function inventory.closeStash(src)
    tgiann:CloseInventory(src)
end

function inventory.getStashItems(stashId)
    local items = {}
    local size = 0
    for _, slot in pairs(tgiann:GetInventoryItems(stashId) or {}) do
        size += 1
        items[size] = { name = slot.name, count = slot.amount or slot.count, metadata = slot.info or slot.metadata }
    end
    return items
end

function inventory.deleteStash(stashId)
    inventory.removeStashWatcher(stashId)
    pcall(tgiann.DeleteInventory, tgiann, "stash", stashId)
end

function inventory.onStashEmptied(stashId, callback)
    inventory.removeStashWatcher(stashId)

    local function checkEmpty()
        if #inventory.getStashItems(stashId) == 0 then
            callback()
        end
    end

    local function onSwap(payload)
        if payload.fromInventory == stashId then
            SetTimeout(0, checkEmpty)
        end
        return true
    end

    stashHooks[stashId] = tgiann:RegisterHook("swapItems", onSwap, {
        inventoryFilter = { ("^%s$"):format(escapePattern(stashId)) },
    })
end

function inventory.removeStashWatcher(stashId)
    local hookId = stashHooks[stashId]
    if not hookId then return end

    tgiann:RemoveHooks(hookId)
    stashHooks[stashId] = nil
end


function inventory.canCarry(src, name, count)
    return tgiann:CanCarryItem(src, name, count) == true
end

function inventory.getPlayerItems(src)
    local items = {}
    local size = 0
    for _, slot in pairs(tgiann:GetPlayerItems(src) or {}) do
        size += 1
        items[size] = {
            name = slot.name,
            count = slot.amount or slot.count,
            slot = slot.slot,
            metadata = slot.info or slot.metadata or {},
        }
    end
    return items
end

function inventory.setItemMetadata(src, slot, metadata)
    local item = PebbleBridge.Inventory.getItemBySlot(src, slot)
    if not item then return false end

    tgiann:UpdateItemMetadata(src, item.name, slot, metadata)
    return true
end

return inventory
