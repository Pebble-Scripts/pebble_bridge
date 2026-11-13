--[[
    pebble_bridge: shared framework, inventory and target bridge for Pebble Scripts resources.
    Load it in a consumer after ox_lib:

        shared_scripts { "@ox_lib/init.lua", "@pebble_bridge/init.lua" }

    Modules run inside the consumer's own Lua runtime, so target options, inventory hooks and
    net events belong to the consumer resource.
]]

---@alias NotifyType "inform"|"success"|"error"

---@class FrameworkBridge
---@field getIdentifier fun(src: number): string?
---@field getName fun(src: number): string
---@field hasGroup fun(src: number, group: string): boolean
---@field notify fun(src: number, message: string, notifyType: NotifyType)

---@class LootItem
---@field name string
---@field count integer
---@field metadata? table
---@field rarity? string FIXED, COMMON, UNCOMMON, RARE, EPIC or LEGENDARY; only the loot window reads it.

---@class ItemInfo
---@field name string
---@field label string
---@field weight number Grams.
---@field image? string NUI-loadable url.

---@class TempStashOptions
---@field label string
---@field slots integer
---@field maxWeight number Grams.
---@field items LootItem[]

---@class InventoryBridge
---@field getItem fun(name: string): ItemInfo?
---@field getAllItems fun(): table<string, ItemInfo>
---@field count fun(src: number, name: string, metadata?: table): integer
---@field addItem fun(inventory: number|string, name: string, count: integer, metadata?: table): boolean
---@field removeItem fun(inventory: number|string, name: string, count: integer, slot?: integer): boolean
---@field createTempStash fun(options: TempStashOptions): string
---@field openStash fun(src: number, stashId: string)
---@field closeStash fun(src: number)
---@field getStashItems fun(stashId: string): LootItem[]
---@field deleteStash fun(stashId: string)
---@field onStashEmptied fun(stashId: string, callback: fun())
---@field removeStashWatcher fun(stashId: string)
---@field usesLootWindow? boolean True when stashes open in the consumer's own loot window.

---@class ClientFrameworkBridge
---@field onPlayerLoaded fun(callback: fun())
---@field onPlayerUnloaded fun(callback: fun())
---@field isPlayerLoaded fun(): boolean
---@field canInteract fun(): boolean

---@class TargetOption
---@field name string
---@field label string
---@field icon? string Font Awesome icon name without prefix, e.g. "box-open".
---@field distance number
---@field canInteract? fun(entity: integer): boolean
---@field onSelect fun(entity: integer)

---@class TargetBox
---@field coords vector3
---@field length number
---@field width number
---@field heading number
---@field minZ number
---@field maxZ number

---@class TargetBridge
---@field addLocalEntity fun(entity: integer, options: TargetOption[])
---@field removeLocalEntity fun(entity: integer, names: string[])
---@field addModels fun(models: integer[], options: TargetOption[])
---@field removeModels fun(models: integer[], names: string[])
---@field addGlobalPed fun(options: TargetOption[])
---@field removeGlobalPed fun(names: string[])
---@field addBox fun(id: string, box: TargetBox, options: TargetOption[])
---@field removeBox fun(id: string)

---@class PebbleBridgeSettings
---@field framework string
---@field inventory string
---@field target string
---@field lootWindow boolean
---@field debug boolean
---@field lootWindowSearchSeconds table<string, number>
---@field messages table<string, string>

---@class PebbleBridge
---@field name string Resource name of pebble_bridge.
---@field version string
---@field resource string Resource that loaded the bridge.
---@field context "server"|"client"
---@field settings PebbleBridgeSettings
---@field frameworkName string Resolved on first access.
---@field inventoryName string? Resolved on first access.
---@field targetName string Client only; resolved on first access.
---@field Framework FrameworkBridge|ClientFrameworkBridge Server or client bridge, loaded on first access.
---@field Inventory InventoryBridge Server only, loaded on first access.
---@field Target TargetBridge Client only, loaded on first access.

local BRIDGE_NAME = debug.getinfo(1, "S").source:match("^@@([^/]+)/.+")
local RESOURCE_NAME = GetCurrentResourceName()

if RESOURCE_NAME == BRIDGE_NAME then return end
if PebbleBridge and PebbleBridge.name == BRIDGE_NAME then return end

assert(GetResourceState(BRIDGE_NAME) == "started", ("^1%s must be started before %s.^0"):format(BRIDGE_NAME, RESOURCE_NAME))
assert(lib, ("^1%s needs @ox_lib/init.lua loaded before @%s/init.lua.^0"):format(RESOURCE_NAME, BRIDGE_NAME))

local IS_SERVER = IsDuplicityVersion()
local CONTEXT = IS_SERVER and "server" or "client"

local FRAMEWORKS = { "qbx_core", "qb-core", "es_extended" }
-- codem-inventoryv2 also answers to ox_inventory exports, so it must be detected first.
local INVENTORIES = {
    "codem-inventoryv2",
    "ox_inventory",
    "tgiann-inventory",
    "qs-inventory",
    "qb-inventory",
    "ps-inventory",
    "codem-inventory",
}
local TARGETS = { "ox_target", "qb-target" }

---@type table<string, any>
local modules = {}

---@param path string Path inside pebble_bridge without extension, e.g. "modules/server/inventory/builtin".
---@return string? chunk
local function readFile(path)
    return LoadResourceFile(BRIDGE_NAME, ("%s.lua"):format(path))
end

---@param path string
---@param chunk string
---@return any
local function runChunk(path, chunk)
    local fn, err = load(chunk, ("@@%s/%s.lua"):format(BRIDGE_NAME, path))
    assert(fn, ("^1error loading %s/%s.lua: %s^0"):format(BRIDGE_NAME, path, err))
    return fn()
end

---@return PebbleBridgeSettings
local function loadSettings()
    local chunk = readFile("config")
    assert(chunk, ("^1%s/config.lua is missing^0"):format(BRIDGE_NAME))

    local config = runChunk("config", chunk) --[[@as table]]

    return {
        framework = GetConvar("pebble_bridge:framework", config.framework),
        inventory = GetConvar("pebble_bridge:inventory", config.inventory),
        target = GetConvar("pebble_bridge:target", config.target),
        lootWindow = GetConvar("pebble_bridge:lootWindow", tostring(config.lootWindow)) == "true",
        debug = GetConvar("pebble_bridge:debug", tostring(config.debug)) == "true",
        lootWindowSearchSeconds = config.lootWindowSearchSeconds,
        messages = config.messages,
    }
end

---@param version string
---@return integer major, integer minor, integer patch
local function parseVersion(version)
    local major, minor, patch = version:match("^(%d+)%.(%d+)%.(%d+)")
    assert(major, ("invalid version '%s', expected major.minor.patch"):format(version))
    return tonumber(major) --[[@as integer]], tonumber(minor) --[[@as integer]], tonumber(patch) --[[@as integer]]
end

---@param configured string
---@param candidates string[]
---@param fallback? string
---@return string?
local function resolveResource(configured, candidates, fallback)
    if configured ~= "auto" then return configured end

    for i = 1, #candidates do
        if GetResourceState(candidates[i]) == "started" then
            return candidates[i]
        end
    end

    return fallback
end

PebbleBridge = {
    name = BRIDGE_NAME,
    version = GetResourceMetadata(BRIDGE_NAME, "version", 0),
    resource = RESOURCE_NAME,
    context = CONTEXT,
    settings = loadSettings(),
}

---Loads a pebble_bridge module once per consumer and returns what it returns.
---@param path string Module path under modules/, e.g. "server/inventory/oxstyle".
---@return any
function PebbleBridge.loadModule(path)
    local cached = modules[path]
    if cached ~= nil then return cached end

    local file = ("modules/%s"):format(path)
    local chunk = readFile(file)
    assert(chunk, ("^1%s has no module '%s'^0"):format(BRIDGE_NAME, path))

    local result = runChunk(file, chunk)
    modules[path] = result == nil and true or result
    return modules[path]
end

---Returns true when pebble_bridge ships this module.
---@param path string Module path under modules/.
---@return boolean
function PebbleBridge.hasModule(path)
    return readFile(("modules/%s"):format(path)) ~= nil
end

---Fails loudly unless the running pebble_bridge has the same major version and is at least minVersion.
---@param minVersion string e.g. "1.0.0"
function PebbleBridge.require(minVersion)
    local major, minor, patch = parseVersion(PebbleBridge.version)
    local needMajor, needMinor, needPatch = parseVersion(minVersion)

    local compatible = major == needMajor
        and (minor > needMinor or (minor == needMinor and patch >= needPatch))

    assert(compatible, ("^1%s needs %s %d.x (%s or newer), found %s^0")
        :format(RESOURCE_NAME, BRIDGE_NAME, needMajor, minVersion, PebbleBridge.version))
end

---@type table<string, fun(): any>
local resolvers = {}

function resolvers.frameworkName()
    return resolveResource(PebbleBridge.settings.framework, FRAMEWORKS, "standalone")
end

function resolvers.inventoryName()
    return resolveResource(PebbleBridge.settings.inventory, INVENTORIES)
end

function resolvers.Framework()
    local name = PebbleBridge.frameworkName
    local path = ("%s/framework/%s"):format(CONTEXT, name)
    assert(PebbleBridge.hasModule(path), ("^1unsupported framework '%s'^0"):format(name))
    return PebbleBridge.loadModule(path)
end

if IS_SERVER then
    function resolvers.Inventory()
        local name = PebbleBridge.inventoryName
        assert(name, ("^1%s needs a supported inventory; set pebble_bridge:inventory^0"):format(RESOURCE_NAME))

        local path = ("server/inventory/%s"):format(name)
        assert(PebbleBridge.hasModule(path), ("^1unsupported inventory '%s'^0"):format(name))

        local inventory = PebbleBridge.loadModule(path) --[[@as InventoryBridge]]
        if PebbleBridge.settings.lootWindow and not inventory.usesLootWindow then
            inventory = PebbleBridge.loadModule("server/inventory/builtin")(inventory)
        end

        lib.print.info(("framework: %s, inventory: %s"):format(PebbleBridge.frameworkName, name))
        return inventory
    end
else
    function resolvers.targetName()
        return resolveResource(PebbleBridge.settings.target, TARGETS, "textui")
    end

    function resolvers.Target()
        local name = PebbleBridge.targetName
        local path = ("client/target/%s"):format(name)
        assert(PebbleBridge.hasModule(path), ("^1unsupported target '%s'^0"):format(name))
        return PebbleBridge.loadModule(path)
    end
end

---@param self PebbleBridge
---@param key string
---@return any
local function resolveField(self, key)
    local resolver = resolvers[key]
    if not resolver then return nil end

    local value = resolver()
    rawset(self, key, value)
    return value
end

setmetatable(PebbleBridge, { __index = resolveField })

-- Client inventory helpers register net events the server bridge triggers, so they load up front.
if not IS_SERVER then
    local inventoryName = PebbleBridge.inventoryName
    local path = inventoryName and ("client/inventory/%s"):format(inventoryName)
    if path and PebbleBridge.hasModule(path) then
        PebbleBridge.loadModule(path)
    end
end
