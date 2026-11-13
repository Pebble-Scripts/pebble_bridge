---Fallbacks for servers that don't set convars. Convars win, e.g. in server.cfg:
---    setr pebble_bridge:framework "auto"
---    setr pebble_bridge:inventory "auto"
---    setr pebble_bridge:target "auto"
---    setr pebble_bridge:dispatch "auto"
---    setr pebble_bridge:vehicleKeys "auto"
---    setr pebble_bridge:fuel "auto"
---    setr pebble_bridge:medical "auto"
---    setr pebble_bridge:phone "auto"
---    setr pebble_bridge:appearance "auto"
---    setr pebble_bridge:notify "auto"
---    setr pebble_bridge:progress "auto"
---    setr pebble_bridge:textUI "auto"
---    setr pebble_bridge:menu "auto"
---    setr pebble_bridge:input "auto"
---    setr pebble_bridge:progressStyle "bar"
---    set pebble_bridge:log "auto"
---    set pebble_bridge:logWebhook "https://discord.com/api/webhooks/..." -- set, not setr: keep it off clients
---    setr pebble_bridge:lootWindow "false"
---    setr pebble_bridge:debug "false"
return {
    ---"auto", "qbx_core", "qb-core", "es_extended" or "standalone"
    framework = "auto",

    ---"auto", "ox_inventory", "qb-inventory", "qs-inventory", "tgiann-inventory", "codem-inventoryv2",
    ---"ps-inventory" or "codem-inventory" (v1). The last two always use the built-in loot window.
    inventory = "auto",

    ---"auto", "ox_target", "qb-target", "sleepless_interact" or "textui"
    target = "auto",

    ---"auto", "ps-dispatch", "cd_dispatch", "qs-dispatch", "rcore_dispatch", "core_dispatch", "lb-tablet",
    ---"tk_dispatch", "origen_police", "codem-dispatch", "aty_dispatch" or "none" (notify on-duty players)
    dispatch = "auto",

    ---"auto", "qbx_vehiclekeys", "qb-vehiclekeys", "Renewed-Vehiclekeys", "wasabi_carlock", "MrNewbVehicleKeys",
    ---"vehicles_keys", "cd_garage" or "none"
    vehicleKeys = "auto",

    ---"auto", "ox_fuel", "LegacyFuel", "cdn-fuel", "Renewed-Fuel", "lc_fuel", "rcore_fuel" or "native"
    fuel = "auto",

    ---"auto", "wasabi_ambulance", "wasabi_ambulance_v2", "osp_ambulance", "p-ambulancejob", "tk_ambulancejob",
    ---"qbx_medical", "qb-ambulancejob", "esx_ambulancejob" or "none"
    medical = "auto",

    ---"auto", "lb-phone", "qs-smartphone-pro", "gksphone", "yseries", "17mov_Phone" or "none" (framework notify)
    phone = "auto",

    ---"auto", "illenium-appearance", "fivem-appearance", "qb-clothing", "skinchanger" or "none"
    appearance = "auto",

    ---Show temporary stashes in the consumer resource's own loot window instead of the inventory's stash UI.
    lootWindow = false,

    ---"auto", "wasabi_notify", "okokNotify", "lation_ui", "brutal_notify", "mythic_notify", "ox_lib"
    ---or "framework" (QBCore, Qbox or ESX notifications; ox_lib when standalone)
    notify = "auto",

    ---"auto", "lation_ui", "wasabi_uikit", "progressbar" (QBCore), "esx_progressbar" or "ox_lib"
    progress = "auto",

    ---ox_lib and wasabi_uikit progress style: "bar" or "circle"
    progressStyle = "bar",

    ---"auto", "lation_ui", "okokTextUI", "jg-textui", "cd_drawtextui", "esx_textui", "qb-core" or "ox_lib"
    textUI = "auto",

    ---"auto", "lation_ui", "wasabi_uikit", "qb-menu" or "ox_lib"
    menu = "auto",

    ---"auto", "lation_ui", "wasabi_uikit", "qb-input" or "ox_lib"
    input = "auto",

    ---"auto", "discord", "fmsdk" or "ox_lib". "auto" picks discord when pebble_bridge:logWebhook is set.
    log = "auto",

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
