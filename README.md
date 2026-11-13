# pebble_bridge

One framework, inventory and target bridge shared by every Pebble Scripts resource. Configure it once per server; each Pebble resource picks it up.

pebble_bridge is open source code, not escrowed, so you can adjust an inventory's image path or export name yourself.

## Install

1. Put `pebble_bridge` in your resources folder.
2. Start it after your framework, inventory, target and ox_lib, and before any Pebble resource:

```cfg
ensure ox_lib
ensure oxmysql
ensure qb-core          # or qbx_core / es_extended
ensure ox_inventory     # your inventory
ensure ox_target        # optional
ensure pebble_bridge
ensure pebble_looting
```

## Configuration

Everything defaults to `auto`, which detects the started resource. Set convars in `server.cfg` to override. Use `setr` so clients see the same values:

```cfg
setr pebble_bridge:framework "auto"   # qbx_core, qb-core, es_extended, standalone
setr pebble_bridge:inventory "auto"   # see the table below
setr pebble_bridge:target "auto"      # ox_target, qb-target, textui
setr pebble_bridge:lootWindow "false" # true: show loot in the resource's own window with any inventory
setr pebble_bridge:debug "false"      # true: draw qb-target zones
```

`config.lua` holds the same settings as fallbacks for servers without convars, plus the loot window's search timing (`lootWindowSearchSeconds`) and messages.

## Supported resources

| Kind | Resources |
|---|---|
| Framework | qbx_core, qb-core, es_extended, standalone (license identifier, ace groups) |
| Inventory | ox_inventory, codem-inventoryv2, tgiann-inventory, qs-inventory, qb-inventory (2.x), ps-inventory, codem-inventory (v1) |
| Target | ox_target, qb-target, textui (ox_lib "[E]" prompt fallback) |

ps-inventory and codem-inventory v1 have no server API to fill a stash, so their stashes always open in the resource's own loot window.

Auto-detection order: frameworks `qbx_core`, `qb-core`, `es_extended`, then `standalone`. Inventories `codem-inventoryv2` (it also answers to ox_inventory exports), `ox_inventory`, `tgiann-inventory`, `qs-inventory`, `qb-inventory`, `ps-inventory`, `codem-inventory`. Targets `ox_target`, `qb-target`, then `textui`.

qb-inventory and qs-inventory stashes are named `<resource>_stash_<time>_<n>` and deleted from the database when the resource restarts.

## Using it in a resource

pebble_bridge is a shared library, loaded the way ox_lib is: its code runs inside your resource's Lua runtime, so target options, inventory hooks and net events belong to your resource and calls are plain local function calls.

```lua
-- fxmanifest.lua
lua54 "yes"

dependencies { "ox_lib", "pebble_bridge" }

shared_scripts {
    "@ox_lib/init.lua",
    "@pebble_bridge/init.lua",
}
```

```lua
-- server
PebbleBridge.require("1.0.0")

local bridge = PebbleBridge

local function giveReward(src)
    if not bridge.Inventory.addItem(src, "water", 1) then
        bridge.Framework.notify(src, "You can't carry that", "error")
    end
end
```

```lua
-- client
PebbleBridge.require("1.0.0")

local function onSelect(entity)
    print("selected", entity)
end

PebbleBridge.Target.addModels({ `prop_box_wood02a` }, {
    { name = "my_box", label = "Open", icon = "box-open", distance = 2.0, onSelect = onSelect },
})
```

Fields load on first access, so a resource that never touches `Target` never starts the TextUI loop, and one that only needs `Framework` doesn't need an inventory.

| Field | Side | Type |
|---|---|---|
| `PebbleBridge.version` | both | `"1.0.0"` |
| `PebbleBridge.require(minVersion)` | both | Errors unless the major version matches and the version is at least `minVersion`. |
| `PebbleBridge.Framework` | server | `FrameworkBridge`: `getIdentifier`, `getName`, `hasGroup`, `notify` |
| `PebbleBridge.Framework` | client | `ClientFrameworkBridge`: `onPlayerLoaded`, `onPlayerUnloaded`, `isPlayerLoaded`, `canInteract` |
| `PebbleBridge.Inventory` | server | `InventoryBridge`: items, counts, add/remove, temporary stashes and their empty watchers |
| `PebbleBridge.Target` | client | `TargetBridge`: local entities, models, global peds, box zones |
| `PebbleBridge.frameworkName`, `inventoryName`, `targetName` | | Resolved resource names. |
| `PebbleBridge.settings` | both | Resolved convars and config. |

The LuaLS classes are declared at the top of [init.lua](init.lua).

## Loot window contract

When an inventory can't fill a stash (or `pebble_bridge:lootWindow` is `true`), `Inventory.createTempStash` keeps the items on the server and `openStash` sends them to a window your resource draws. Events are prefixed with your resource name:

| Event | Direction | Payload |
|---|---|---|
| `<resource>:client:openLootWindow` | server → client | `{ stashId, label, items }` |
| `<resource>:client:lootWindowUpdated` | server → client | `stashId, items` |
| `<resource>:client:closeLootWindow` | server → client | `stashId?` |
| `<resource>:server:takeLoot` | client → server | `stashId, itemId` |
| `<resource>:server:takeAllLoot` | client → server | `stashId` |
| `<resource>:server:closedLootWindow` | client → server | `stashId` |

Each item is `{ id, name, count, label, image, rarity, revealIn, searchMs }`: items are found one after another the first time a player opens the stash, and the server refuses to hand out an item before its `revealIn` has passed. The window itself (NUI and the client script that forwards these events) stays in the consuming resource, because it is part of that resource's UI. pebble_looting's `client/lootwindow.lua` and `web/src/features/loot/loot-window.tsx` are the reference.

## Versioning

pebble_bridge follows semantic versioning, read from `version` in `fxmanifest.lua`.

- Patch: fixes, no interface changes.
- Minor: new modules, fields or functions. Existing calls keep working.
- Major: removed or changed interfaces.

Resources call `PebbleBridge.require("<major>.<minor>.<patch>")` with the oldest version they work with, so an outdated or too-new bridge fails at startup with a clear message instead of later at runtime.

## Not verified in-game yet

- tgiann-inventory: item image field and `inventory_images` path.
- codem-inventory v1: item image folder (`html/itemimages`).
- qs-inventory: `inventory_stash` table and `stash` column used by the leftover purge.
