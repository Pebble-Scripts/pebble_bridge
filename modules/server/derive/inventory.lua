---Fills in shared inventory helpers and wraps the bridge in the loot window when configured.

---@param inventory InventoryBridge
---@return InventoryBridge
local function deriveInventory(inventory)
    local name = PebbleBridge.inventoryName

    function inventory.hasItem(src, itemName, count)
        return inventory.count(src, itemName) >= (count or 1)
    end

    if not inventory.canCarry then
        function inventory.canCarry()
            return true
        end
    end

    if not inventory.getItemBySlot then
        function inventory.getItemBySlot(src, slot)
            local items = inventory.getPlayerItems(src)
            for i = 1, #items do
                if items[i].slot == slot then return items[i] end
            end
        end
    end

    if not inventory.setItemMetadata then
        function inventory.setItemMetadata()
            lib.print.warn(("%s has no way to set item metadata through pebble_bridge"):format(name))
            return false
        end
    end

    if PebbleBridge.settings.lootWindow and not inventory.usesLootWindow then
        inventory = PebbleBridge.loadModule("server/inventory/builtin")(inventory)
    end

    lib.print.info(("framework: %s, inventory: %s"):format(PebbleBridge.frameworkName, name))
    return inventory
end

return deriveInventory
