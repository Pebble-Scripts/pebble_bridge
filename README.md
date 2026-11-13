# pebble_bridge

One bridge to frameworks, inventories, targets, UI (notifications, progress bars, TextUI, menus, input dialogs), logging and common services (dispatch, vehicle keys, fuel, medical, phone, appearance), shared by every Pebble Scripts resource. Configure it once per server; each Pebble resource picks it up.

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

Everything defaults to `auto`, which picks the first started resource from the lists below. Set convars in `server.cfg` to override. Use `setr` so clients see the same values:

```cfg
setr pebble_bridge:framework "auto"
setr pebble_bridge:inventory "auto"
setr pebble_bridge:target "auto"
setr pebble_bridge:dispatch "auto"
setr pebble_bridge:vehicleKeys "auto"
setr pebble_bridge:fuel "auto"
setr pebble_bridge:medical "auto"
setr pebble_bridge:phone "auto"
setr pebble_bridge:appearance "auto"
setr pebble_bridge:notify "auto"
setr pebble_bridge:progress "auto"
setr pebble_bridge:progressStyle "bar"  # ox_lib / wasabi_uikit: bar or circle
setr pebble_bridge:textUI "auto"
setr pebble_bridge:menu "auto"
setr pebble_bridge:input "auto"
set pebble_bridge:log "auto"
set pebble_bridge:logWebhook ""        # Discord webhook; `set`, not `setr`, so clients never see it
setr pebble_bridge:lootWindow "false" # true: show loot in the resource's own window with any inventory
setr pebble_bridge:debug "false"      # true: draw qb-target zones
```

`config.lua` holds the same settings as fallbacks for servers without convars, plus the loot window's search timing (`lootWindowSearchSeconds`) and messages.

## Supported resources

Listed in detection order. The last entry in italics is used when none of the others is started.

| Kind | Resources |
|---|---|
| Framework | qbx_core, qb-core, es_extended, *standalone* (license identifier, ace groups, no money or jobs) |
| Inventory | codem-inventoryv2, ox_inventory, tgiann-inventory, qs-inventory, qb-inventory (2.x), ps-inventory, codem-inventory (v1). Required. |
| Target | ox_target, qb-target, sleepless_interact, *textui* (ox_lib "[E]" prompt) |
| Dispatch | ps-dispatch, cd_dispatch, qs-dispatch, rcore_dispatch, core_dispatch, lb-tablet, tk_dispatch, origen_police, codem-dispatch, aty_dispatch, *none* (notification and blip for on-duty players) |
| Vehicle keys | qbx_vehiclekeys, qb-vehiclekeys, Renewed-Vehiclekeys, wasabi_carlock, MrNewbVehicleKeys, vehicles_keys, cd_garage, *none* |
| Fuel | ox_fuel, LegacyFuel, cdn-fuel, Renewed-Fuel, lc_fuel, rcore_fuel, *native* (GTA fuel level) |
| Medical | wasabi_ambulance (v1 and v2), osp_ambulance, p-ambulancejob, tk_ambulancejob, qbx_medical, qb-ambulancejob, esx_ambulancejob, *none* (state bags, framework metadata, native revive) |
| Phone | lb-phone, qs-smartphone-pro, gksphone, yseries, 17mov_Phone, *none* (framework notification) |
| Appearance | illenium-appearance, fivem-appearance, qb-clothing (set only), skinchanger / esx_skin, *none* |
| Notifications | wasabi_notify, okokNotify, lation_ui, brutal_notify, mythic_notify, *framework* (Qbox, QBCore or ESX notifications; ox_lib when standalone). `ox_lib` can also be set. |
| Progress bar | lation_ui, wasabi_uikit, progressbar (QBCore), esx_progressbar, *ox_lib* |
| TextUI | lation_ui, okokTextUI, jg-textui, cd_drawtextui, esx_textui, qb-core (DrawText), *ox_lib* |
| Menu | lation_ui, wasabi_uikit, qb-menu, *ox_lib* |
| Input dialog | lation_ui, wasabi_uikit, qb-input, *ox_lib* |
| Logging | discord (picked automatically when `pebble_bridge:logWebhook` is set), fmsdk (Fivemanage), *ox_lib* (`lib.logger`: Datadog, Fivemanage or Loki through ox_lib's convars) |

ps-inventory and codem-inventory v1 have no server API to fill a stash, so their stashes always open in the resource's own loot window.

qb-inventory and qs-inventory stashes are named `<resource>_stash_<time>_<n>` and deleted from the database when the resource restarts.

UI calls take ox_lib's option shapes (`lib.notify`, `lib.progressBar`, `lib.registerContext`, `lib.inputDialog`, `lib.alertDialog`), because lation_ui and wasabi_uikit use the same shapes; the qb and esx modules convert them. Options a provider can't show (props on esx_progressbar, icons on most TextUIs) are dropped.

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
PebbleBridge.require("1.2.0")

local bridge = PebbleBridge

local function giveReward(src)
    if not bridge.Inventory.addItem(src, "water", 1) then
        bridge.Notify.notify(src, { message = "You can't carry that", type = "error" })
    end
end
```

```lua
-- client
PebbleBridge.require("1.2.0")

local function onSelect(entity)
    print("selected", entity)
end

PebbleBridge.Target.addModels({ `prop_box_wood02a` }, {
    { name = "my_box", label = "Open", icon = "box-open", distance = 2.0, onSelect = onSelect },
})
```

Fields load on first access, so a resource that never touches `Target` never starts the TextUI loop, and one that only needs `Framework` doesn't need an inventory.

| Field | Side | Functions |
|---|---|---|
| `PebbleBridge.version` | both | `"1.2.0"` |
| `PebbleBridge.require(minVersion)` | both | Errors unless the major version matches and the version is at least `minVersion`. |
| `Framework` | server | `getIdentifier`, `getSourceByIdentifier`, `getName`, `hasGroup`, `notify`, `getMoney` / `addMoney` / `removeMoney` (`cash`, `bank`), `getJob`, `getGang`, `hasJob`, `hasJobOnDuty`, `hasGang`, `getPlayersWithJob`, `getPlayersOnDuty`, `getMetadata` / `setMetadata`, `registerUsableItem`, `onPlayerLoaded` / `onPlayerUnloaded` |
| `Framework` | client | `onPlayerLoaded`, `onPlayerUnloaded`, `onJobChanged`, `isPlayerLoaded`, `canInteract`, `getIdentifier`, `getJob`, `getGang`, `hasJob`, `hasJobOnDuty` |
| `Inventory` | server | `getItem`, `getAllItems`, `count`, `hasItem`, `canCarry`, `addItem`, `removeItem`, `getPlayerItems`, `getItemBySlot`, `setItemMetadata`, temporary stashes (`createTempStash`, `openStash`, `closeStash`, `getStashItems`, `deleteStash`, `onStashEmptied`, `removeStashWatcher`) |
| `Target` | client | `addLocalEntity`, `addModels`, `addGlobalPed`, `addGlobalPlayer`, `addGlobalVehicle`, `addBox`, `addSphere`, and a `remove…` for each |
| `Dispatch` | server | `sendAlert({ jobs, coords, title, message?, code?, blip?, duration?, priority? })` |
| `VehicleKeys` | server | `give(src, vehicle, plate?)`, `remove(src, vehicle, plate?)` |
| `Fuel` | client | `get(vehicle)`, `set(vehicle, amount)` |
| `Fuel` | server | `set(vehicle, amount)` (the vehicle's owner applies it when the fuel resource is client-only) |
| `Medical` | both | `isDead(src)` (dead or last stand; on the client any player's server id, default yourself) |
| `Medical` | server | `revive(src)` |
| `Phone` | server | `sendMessage(src, { from, message })`, `sendNotification(src, { title, message })` |
| `Appearance` | client | `get(ped)`, `set(ped, appearance)` with the provider's own appearance format |
| `Notify` | client | `notify({ message, title?, type?, duration? })` with `type` `inform`, `success`, `error` or `warning` |
| `Notify` | server | `notify(src, options)`. `Framework.notify(src, message, type)` is a shortcut for it. |
| `Progress` | client | `start(options)` (ox_lib progressBar options, plus `style`; blocks, returns true when finished), `isActive()` |
| `TextUI` | client | `show(text, { position?, icon? })`, `hide()`, `isOpen()` |
| `Menu` | client | `open({ id, title, options = { { title, description?, icon?, disabled?, args?, onSelect? } }, onExit? })`, `close()` |
| `Input` | client | `dialog(heading, rows)` (ox_lib inputDialog rows; returns one value per row or nil), `confirm({ header, content })` |
| `Log` | server | `send({ event, message, src?, level?, fields?, webhook? })` |
| `frameworkName`, `inventoryName`, `targetName`, `dispatchName`, `vehicleKeysName`, `fuelName`, `medicalName`, `phoneName`, `appearanceName`, `notifyName`, `progressName`, `textUIName`, `menuName`, `inputName`, `logName` | both | Resolved resource names. |
| `PebbleBridge.settings` | both | Resolved convars and config. |

Without a framework, money, jobs, gangs and metadata return empty values and log a warning once. `registerUsableItem` on standalone needs ox_inventory (it uses the `usingItem` hook). `getGang` is always `nil` on ESX.

Every interface is declared as a LuaLS class in [types.lua](types.lua). Add it to your `Lua.workspace.library` for completion.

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

## Adding a provider

Each kind has a folder under `modules/server/` and/or `modules/client/`, named after the setting in lower case (`modules/server/vehiclekeys/`). A provider is a file named after its resource in lower case that returns a table implementing the interface in `types.lua`. Add the resource name to the kind's `candidates` in `init.lua` so `auto` finds it. A folder's `default.lua` serves any provider without its own file on that side (for example client-only fuel resources on the server).

## Not verified in-game yet

Everything above was written against each resource's documentation or exports and checked with stubs only. In particular:

- tgiann-inventory: item image field and `inventory_images` path.
- codem-inventory v1: item image folder (`html/itemimages`), `GetInventory` and `SetItemMetadata`.
- qs-inventory: `inventory_stash` table and `stash` column used by the leftover purge, `GetInventory`, `SetItemMetadata`.
- qb-inventory: `SetItemData` for `setItemMetadata`. ps-inventory: metadata through `Player.Functions.SetInventory`.
- codem-inventoryv2: `CanCarryItem`, `GetSlot` and `SetMetadata` through its ox_inventory-compatible exports.
- Standalone `registerUsableItem` through ox_inventory's `usingItem` hook.
- The esx_progressbar, esx_textui and jg-textui modules were checked against their source, and okokNotify, okokTextUI, mythic_notify, qb-menu, qb-input and progressbar against existing scripts that call them. The rest of the UI modules follow other bridges' usage.
- lation_ui: `hideMenu` and the `alert` return value. wasabi_uikit: `CloseContextMenu`. wasabi_notify, brutal_notify and lation_ui notification types.
- The progressbar resource's `animation.task` for scenarios, and qb-menu's `isAction` callbacks.
- fmsdk's `LogMessage` signature.
- Dispatch payloads for every dispatch resource, cd_garage's `RemoveKeys` event, the qbx_medical revive event, and every phone resource.
