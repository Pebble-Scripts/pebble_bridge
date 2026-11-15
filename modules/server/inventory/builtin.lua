---Server-held loot stashes shown in the consumer resource's own loot window, for inventories that can't fill a
---stash from the server. The wrapped bridge only needs to handle player items. See the README for the window's event contract.

local VIEW_RANGE = 10.0
local VIEW_TIMEOUT = 300
local REVEAL_TOLERANCE = 250

---Least valuable first; FIXED sorts first because it drops every time.
local RARITY_RANK = { FIXED = 0, COMMON = 1, UNCOMMON = 2, RARE = 3, EPIC = 4, LEGENDARY = 5 }

local settings = PebbleBridge.settings

---@param name string
---@return string
local function scopeEvent(name)
    return ("%s:%s"):format(PebbleBridge.resource, name)
end

---@class BuiltinStashItem : LootItem
---@field id integer

---@class BuiltinStash
---@field label string
---@field items BuiltinStashItem[]
---@field viewers table<number, { coords: vector3, openedAt: integer }>
---@field searches table<number, table<integer, { at: integer, duration: integer }>> Per player, when each item is found (GetGameTimer ms).
---@field onEmptied? fun()

---@param playerInventory InventoryBridge Bridge providing getItem, getAllItems, count, addItem and removeItem.
---@return InventoryBridge
local function withBuiltinStashes(playerInventory)
    ---@type table<string, BuiltinStash>
    local stashes = {}
    local stashCounter = 0
    local itemCounter = 0

    ---@param item BuiltinStashItem
    ---@return integer
    local function searchDuration(item)
        local seconds = settings.lootWindowSearchSeconds[item.rarity or "COMMON"] or 0
        return math.floor(seconds * 1000)
    end

    ---Starts this player's search on first open: items are found one after another, in stash order.
    ---@param stash BuiltinStash
    ---@param src number
    ---@return table<integer, { at: integer, duration: integer }>
    local function searchFor(stash, src)
        local search = stash.searches[src]
        if search then return search end

        search = {}
        local at = GetGameTimer()
        for i = 1, #stash.items do
            local item = stash.items[i]
            local duration = searchDuration(item)
            at += duration
            search[item.id] = { at = at, duration = duration }
        end

        stash.searches[src] = search
        return search
    end

    ---@param stash BuiltinStash
    ---@param src number
    ---@param itemId integer
    ---@return boolean
    local function isFound(stash, src, itemId)
        local search = stash.searches[src]
        local entry = search and search[itemId]
        return entry ~= nil and GetGameTimer() >= entry.at - REVEAL_TOLERANCE
    end

    ---@param stash BuiltinStash
    ---@param src number
    ---@return table[]
    local function toClientItems(stash, src)
        local search = searchFor(stash, src)
        local now = GetGameTimer()
        local items = {}

        for i = 1, #stash.items do
            local item = stash.items[i]
            local info = playerInventory.getItem(item.name)
            local entry = search[item.id]
            items[i] = {
                id = item.id,
                name = item.name,
                count = item.count,
                label = info and info.label or item.name,
                image = info and info.image,
                rarity = item.rarity,
                revealIn = entry and math.max(0, entry.at - now) or 0,
                searchMs = entry and entry.duration or 0,
            }
        end
        return items
    end

    ---@param stashId string
    ---@param stash BuiltinStash
    local function broadcast(stashId, stash)
        for viewer in pairs(stash.viewers) do
            TriggerClientEvent(scopeEvent("client:lootWindowUpdated"), viewer, stashId, toClientItems(stash, viewer))
        end
    end

    ---@param src number
    ---@param stash BuiltinStash
    ---@return boolean
    local function canTake(src, stash)
        local view = stash.viewers[src]
        if not view then return false end

        if os.time() - view.openedAt > VIEW_TIMEOUT then
            stash.viewers[src] = nil
            return false
        end

        local ped = GetPlayerPed(src --[[@as string]])
        return ped ~= 0 and #(GetEntityCoords(ped) - view.coords) <= VIEW_RANGE
    end

    ---@param src number
    ---@param stashId string
    ---@param stash BuiltinStash
    ---@param index integer
    ---@return boolean taken
    local function takeAt(src, stashId, stash, index)
        local item = table.remove(stash.items, index)
        if not item then return false end

        if not playerInventory.addItem(src, item.name, item.count, item.metadata) then
            table.insert(stash.items, math.min(index, #stash.items + 1), item)
            return false
        end
        return true
    end

    ---Tells the player which items didn't fit so the window can flag them straight away.
    ---@param src number
    ---@param stashId string
    ---@param itemIds integer[]
    local function rejectTake(src, stashId, itemIds)
        PebbleBridge.Framework.notify(src, settings.messages.cannotCarry, "error")
        TriggerClientEvent(scopeEvent("client:lootTakeFailed"), src, stashId, itemIds, settings.messages.cannotCarry)
    end

    ---@param stashId string
    ---@param stash BuiltinStash
    local function afterTake(stashId, stash)
        broadcast(stashId, stash)
        if #stash.items == 0 and stash.onEmptied then
            stash.onEmptied()
        end
    end

    ---@param stashId string
    ---@param itemId integer
    local function onTake(stashId, itemId)
        local src = source --[[@as number]]
        local stash = type(stashId) == "string" and stashes[stashId]
        if not stash or not canTake(src, stash) then return end

        for i = 1, #stash.items do
            if stash.items[i].id == itemId then
                if not isFound(stash, src, itemId) then return end
                if takeAt(src, stashId, stash, i) then
                    afterTake(stashId, stash)
                else
                    rejectTake(src, stashId, { itemId })
                end
                return
            end
        end
    end

    ---@param stashId string
    local function onTakeAll(stashId)
        local src = source --[[@as number]]
        local stash = type(stashId) == "string" and stashes[stashId]
        if not stash or not canTake(src, stash) then return end

        local index = 1
        local tookAny = false
        local rejected = {}
        while index <= #stash.items do
            local itemId = stash.items[index].id
            if not isFound(stash, src, itemId) then
                index += 1
            elseif takeAt(src, stashId, stash, index) then
                tookAny = true
            else
                rejected[#rejected + 1] = itemId
                index += 1
            end
        end

        if tookAny then afterTake(stashId, stash) end
        if #rejected > 0 then rejectTake(src, stashId, rejected) end
    end

    ---@param stashId string
    local function onClosed(stashId)
        local stash = type(stashId) == "string" and stashes[stashId]
        if stash then stash.viewers[source --[[@as number]]] = nil end
    end

    local function onPlayerDropped()
        local src = source --[[@as number]]
        for _, stash in pairs(stashes) do
            stash.viewers[src] = nil
        end
    end

    RegisterNetEvent(scopeEvent("server:takeLoot"), onTake)
    RegisterNetEvent(scopeEvent("server:takeAllLoot"), onTakeAll)
    RegisterNetEvent(scopeEvent("server:closedLootWindow"), onClosed)
    AddEventHandler("playerDropped", onPlayerDropped)

    ---Least valuable first so the reveal builds towards the best item; extra drops without a rarity go last.
    ---@param a BuiltinStashItem
    ---@param b BuiltinStashItem
    ---@return boolean
    local function byRarity(a, b)
        local rankA = RARITY_RANK[a.rarity] or 6
        local rankB = RARITY_RANK[b.rarity] or 6
        if rankA ~= rankB then return rankA < rankB end
        return a.id < b.id
    end

    ---@type InventoryBridge
    local inventory = setmetatable({}, { __index = playerInventory })
    inventory.usesLootWindow = true

    function inventory.createTempStash(options)
        stashCounter += 1
        local stashId = ("builtin:%d"):format(stashCounter)
        local items = {}

        for i = 1, #options.items do
            itemCounter += 1
            local item = options.items[i]
            items[i] = { id = itemCounter, name = item.name, count = item.count, metadata = item.metadata, rarity = item.rarity }
        end
        table.sort(items, byRarity)

        stashes[stashId] = { label = options.label, items = items, viewers = {}, searches = {} }
        return stashId
    end

    function inventory.openStash(src, stashId)
        local stash = stashes[stashId]
        if not stash then return end

        stash.viewers[src] = { coords = GetEntityCoords(GetPlayerPed(src --[[@as string]])), openedAt = os.time() }
        TriggerClientEvent(scopeEvent("client:openLootWindow"), src, {
            stashId = stashId,
            label = stash.label,
            items = toClientItems(stash, src),
        })
    end

    function inventory.closeStash(src)
        TriggerClientEvent(scopeEvent("client:closeLootWindow"), src)
    end

    function inventory.getStashItems(stashId)
        local stash = stashes[stashId]
        return stash and stash.items or {}
    end

    function inventory.deleteStash(stashId)
        local stash = stashes[stashId]
        if not stash then return end

        for viewer in pairs(stash.viewers) do
            TriggerClientEvent(scopeEvent("client:closeLootWindow"), viewer, stashId)
        end
        stashes[stashId] = nil
    end

    function inventory.onStashEmptied(stashId, callback)
        local stash = stashes[stashId]
        if stash then stash.onEmptied = callback end
    end

    function inventory.removeStashWatcher(stashId)
        local stash = stashes[stashId]
        if stash then stash.onEmptied = nil end
    end

    return inventory
end

return withBuiltinStashes
