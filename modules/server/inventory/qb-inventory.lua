local stashes = PebbleBridge.loadModule("server/stashes")

local qb = exports["qb-inventory"]
local QBCore = exports["qb-core"]:GetCoreObject()

local STASH_PREFIX = stashes.prefix
local IMAGE_PATH = "nui://qb-inventory/html/images/%s"
local REASON = PebbleBridge.resource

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
    local item = QBCore.Shared.Items[name:lower()]
    return item and toItemInfo(name, item)
end

function inventory.getAllItems()
    local items = {}
    for name, item in pairs(QBCore.Shared.Items) do
        items[name] = toItemInfo(name, item)
    end
    return items
end

function inventory.count(src, name)
    return qb:GetItemCount(src, name) or 0
end

function inventory.addItem(inv, name, count, metadata)
    return qb:AddItem(inv, name, count, false, metadata, REASON) == true
end

function inventory.removeItem(inv, name, count, slot)
    return qb:RemoveItem(inv, name, count, slot or false, REASON) == true
end

function inventory.createTempStash(options)
    stashCounter += 1
    local stashId = ("%s%d_%d"):format(STASH_PREFIX, os.time(), stashCounter)
    local data = { label = options.label, maxweight = options.maxWeight, slots = options.slots }

    stashData[stashId] = data
    qb:CreateInventory(stashId, data)

    for i = 1, #options.items do
        local item = options.items[i]
        qb:AddItem(stashId, item.name, item.count, false, item.metadata, REASON)
    end

    return stashId
end

function inventory.openStash(src, stashId)
    qb:OpenInventory(src, stashId, stashData[stashId])
end

function inventory.closeStash(src)
    qb:CloseInventory(src)
end

function inventory.getStashItems(stashId)
    local stash = qb:GetInventory(stashId)
    local items = {}
    local size = 0
    if not stash then return items end

    for _, item in pairs(stash.items or {}) do
        size += 1
        items[size] = { name = item.name, count = item.amount, metadata = item.info }
    end

    return items
end

function inventory.deleteStash(stashId)
    inventory.removeStashWatcher(stashId)
    stashData[stashId] = nil
    qb:ClearStash(stashId)
    qb:RemoveInventory(stashId)
end

function inventory.onStashEmptied(stashId, callback)
    watchers[stashId] = callback
end

function inventory.removeStashWatcher(stashId)
    watchers[stashId] = nil
end

---qb-inventory has no move hooks, so emptiness is checked whenever someone closes the stash.
---@param inventoryId string
local function onInventoryClosed(inventoryId)
    local callback = watchers[inventoryId]
    if callback and #inventory.getStashItems(inventoryId) == 0 then
        callback()
    end
end


---@param src number
---@return SlotItem[]
local function getPlayerItems(src)
    local player = QBCore.Functions.GetPlayer(src)
    local items = {}
    local size = 0
    if not player then return items end

    for _, item in pairs(player.PlayerData.items or {}) do
        size += 1
        items[size] = { name = item.name, count = item.amount, slot = item.slot, metadata = item.info or {} }
    end
    return items
end

function inventory.canCarry(src, name, count)
    return qb:CanAddItem(src, name, count) == true
end

inventory.getPlayerItems = getPlayerItems

function inventory.setItemMetadata(src, slot, metadata)
    local item = PebbleBridge.Inventory.getItemBySlot(src, slot)
    if not item then return false end

    return qb:SetItemData(src, item.name, "info", metadata, slot) == true
end

AddEventHandler("qb-inventory:server:closeInventory", onInventoryClosed)
stashes.purgeLeftovers({ table = "inventories", column = "identifier" })

return inventory
