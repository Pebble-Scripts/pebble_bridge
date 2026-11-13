---Fallbacks for servers that don't set convars. Convars win, e.g. in server.cfg:
---    setr pebble_bridge:framework "auto"
---    setr pebble_bridge:inventory "auto"
---    setr pebble_bridge:target "auto"
---    setr pebble_bridge:lootWindow "false"
---    setr pebble_bridge:debug "false"
return {
    ---"auto", "qbx_core", "qb-core", "es_extended" or "standalone"
    framework = "auto",

    ---"auto", "ox_inventory", "qb-inventory", "qs-inventory", "tgiann-inventory", "codem-inventoryv2",
    ---"ps-inventory" or "codem-inventory" (v1). The last two always use the built-in loot window.
    inventory = "auto",

    ---"auto", "ox_target", "qb-target" or "textui"
    target = "auto",

    ---Show temporary stashes in the consumer resource's own loot window instead of the inventory's stash UI.
    lootWindow = false,

    ---Draws target zones (qb-target debugPoly).
    debug = false,

    ---Loot window only: seconds each item takes to be found, one after another, the first time a player opens a stash.
    ---Keyed by item rarity; items without one use COMMON. Set every value to 0 to show everything at once.
    lootWindowSearchSeconds = {
        FIXED = 0.6,
        COMMON = 0.8,
        UNCOMMON = 1.1,
        RARE = 1.4,
        EPIC = 1.8,
        LEGENDARY = 2.3,
    },

    messages = {
        cannotCarry = "You can't carry that",
    },
}
