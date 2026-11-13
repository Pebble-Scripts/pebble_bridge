local stashes = PebbleBridge.loadModule("server/stashes")

local qs = exports["qs-inventory"]

local STASH_PREFIX = stashes.prefix
local IMAGE_PATH = "nui://qs-inventory/web/dist/images/%s"

---@type table<string, { label: string, maxweight: number, slots: integer }>
local stashData = {}
---@type table<string, fun()>
local watchers = {}
local stashCounter = 0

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

---@type InventoryBridge
local inventory = {}

function inventory.getItem(name)
    local item = qs:GetItemList()[name]
    return item and toItemInfo(name, item)
end

function inventory.getAllItems()
    local items = {}
    for name, item in pairs(qs:GetItemList()) do
        items[name] = toItemInfo(name, item)
    end
    return items
end

function inventory.count(src, name)
    return qs:GetItemTotalAmount(src, name) or 0
end

function inventory.addItem(inv, name, count, metadata)
    local data = type(inv) == "string" and stashData[inv]
    if data then
        return qs:AddItemIntoStash(inv, name, count, nil, metadata, data.slots, data.maxweight) == true
    end
    return qs:AddItem(inv, name, count, nil, metadata) == true
end

function inventory.removeItem(inv, name, count, slot)
    if type(inv) == "string" then
        return qs:RemoveItemIntoStash(inv, name, count) == true
    end
    return qs:RemoveItem(inv, name, count, slot) == true
end

function inventory.createTempStash(options)
    stashCounter += 1
    local stashId = ("%s%d_%d"):format(STASH_PREFIX, os.time(), stashCounter)
    stashData[stashId] = { label = options.label, maxweight = options.maxWeight, slots = options.slots }

    for i = 1, #options.items do
        local item = options.items[i]
        qs:AddItemIntoStash(stashId, item.name, item.count, nil, item.metadata, options.slots, options.maxWeight)
    end

    return stashId
end

---qs-inventory opens stashes through its client flow, which works the same on the standard and Advanced editions.
function inventory.openStash(src, stashId)
    TriggerClientEvent(("%s:client:qsOpenStash"):format(PebbleBridge.resource), src, stashId, stashData[stashId])
end

function inventory.closeStash(src)
    TriggerClientEvent("inventory:client:forceCloseInventory", src)
end

function inventory.getStashItems(stashId)
    local items = {}
    local size = 0
    for _, item in pairs(qs:GetStashItems(stashId) or {}) do
        size += 1
        items[size] = { name = item.name, count = item.amount, metadata = item.info }
    end
    return items
end

function inventory.deleteStash(stashId)
    inventory.removeStashWatcher(stashId)
    stashData[stashId] = nil
    qs:ClearOtherInventory("stash", stashId)
end

function inventory.onStashEmptied(stashId, callback)
    watchers[stashId] = callback
end

function inventory.removeStashWatcher(stashId)
    watchers[stashId] = nil
end


function inventory.canCarry(src, name, count)
    return qs:CanCarryItem(src, name, count) == true
end

function inventory.getPlayerItems(src)
    local items = {}
    local size = 0
    for slot, item in pairs(qs:GetInventory(src) or {}) do
        size += 1
        items[size] = { name = item.name, count = item.amount, slot = item.slot or slot, metadata = item.info or {} }
    end
    return items
end

function inventory.setItemMetadata(src, slot, metadata)
    if not PebbleBridge.Inventory.getItemBySlot(src, slot) then return false end

    qs:SetItemMetadata(src, slot, metadata)
    return true
end

---@param stashId string
---@return fun()
local function createEmptyCheck(stashId)
    return function()
        local callback = watchers[stashId]
        if callback and #inventory.getStashItems(stashId) == 0 then
            callback()
        end
    end
end

---qs fires swapItems before the move is applied, so emptiness is checked a moment later.
---@param payload table
local function onSwap(payload)
    local from = type(payload.fromInventory) == "string" and payload.fromInventory:gsub("^Stash_", "")
    if from and watchers[from] then
        SetTimeout(500, createEmptyCheck(from))
    end
end

qs:registerHook("swapItems", onSwap)
stashes.purgeLeftovers({ table = "inventory_stash", column = "stash" })

return inventory
