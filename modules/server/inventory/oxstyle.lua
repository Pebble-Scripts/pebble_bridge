---Shared bridge for inventories that implement the ox_inventory server API (ox_inventory, codem-inventoryv2).

---@param value string
---@return string
local function escapePattern(value)
    return (value:gsub("%p", "%%%0"))
end

---@class OxStyleOptions
---@field resource string
---@field imageFor fun(item: table): string

---@param options OxStyleOptions
---@return InventoryBridge
local function createOxStyleInventory(options)
    local ox = exports[options.resource]

    ---@type table<string, string>
    local stashHooks = {}

    ---@param item table
    ---@return ItemInfo
    local function toItemInfo(item)
        return {
            name = item.name,
            label = item.label,
            weight = item.weight or 0,
            image = options.imageFor(item),
        }
    end

    ---@type InventoryBridge
    local inventory = {}

    function inventory.getItem(name)
        local item = ox:Items(name)
        return item and toItemInfo(item)
    end

    function inventory.getAllItems()
        local items = {}
        for name, item in pairs(ox:Items()) do
            items[name] = toItemInfo(item)
        end
        return items
    end

    function inventory.count(src, name, metadata)
        return ox:Search(src, "count", name, metadata) or 0
    end

    function inventory.addItem(inv, name, count, metadata)
        return ox:AddItem(inv, name, count, metadata) == true
    end

    function inventory.removeItem(inv, name, count, slot)
        return ox:RemoveItem(inv, name, count, nil, slot) == true
    end

    function inventory.createTempStash(stashOptions)
        local items = {}
        for i = 1, #stashOptions.items do
            local item = stashOptions.items[i]
            items[i] = { item.name, item.count, item.metadata }
        end

        return ox:CreateTemporaryStash({
            label = stashOptions.label,
            slots = stashOptions.slots,
            maxWeight = stashOptions.maxWeight,
            items = items,
        })
    end

    function inventory.openStash(src, stashId)
        ox:forceOpenInventory(src, "stash", stashId)
    end

    function inventory.closeStash(src)
        TriggerClientEvent("ox_inventory:closeInventory", src)
    end

    function inventory.getStashItems(stashId)
        local items = {}
        local size = 0
        for _, slot in pairs(ox:GetInventoryItems(stashId) or {}) do
            size += 1
            items[size] = { name = slot.name, count = slot.count, metadata = slot.metadata }
        end
        return items
    end

    function inventory.deleteStash(stashId)
        inventory.removeStashWatcher(stashId)
        ox:ClearInventory(stashId)
        ox:RemoveInventory(stashId)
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

        stashHooks[stashId] = ox:registerHook("swapItems", onSwap, {
            inventoryFilter = { ("^%s$"):format(escapePattern(stashId)) },
        })
    end

    function inventory.removeStashWatcher(stashId)
        local hookId = stashHooks[stashId]
        if not hookId then return end

        ox:removeHooks(hookId)
        stashHooks[stashId] = nil
    end


    function inventory.canCarry(src, name, count, metadata)
        return ox:CanCarryItem(src, name, count, metadata) == true
    end

    function inventory.getPlayerItems(src)
        local items = {}
        local size = 0
        for _, slot in pairs(ox:GetInventoryItems(src) or {}) do
            size += 1
            items[size] = { name = slot.name, count = slot.count, slot = slot.slot, metadata = slot.metadata or {} }
        end
        return items
    end

    function inventory.setItemMetadata(src, slot, metadata)
        if not ox:GetSlot(src, slot) then return false end

        ox:SetMetadata(src, slot, metadata)
        return true
    end

    return inventory
end

return createOxStyleInventory
