--[[
    pebble_bridge: shared framework, inventory, target and service bridge for Pebble Scripts resources.
    Load it in a consumer after ox_lib:

        shared_scripts { "@ox_lib/init.lua", "@pebble_bridge/init.lua" }

    Modules run inside the consumer's own Lua runtime, so target options, inventory hooks and
    net events belong to the consumer resource. Interfaces are documented in types.lua.
]]

local BRIDGE_NAME = debug.getinfo(1, "S").source:match("^@@([^/]+)/.+")
local RESOURCE_NAME = GetCurrentResourceName()

if RESOURCE_NAME == BRIDGE_NAME then return end
if PebbleBridge and PebbleBridge.name == BRIDGE_NAME then return end

assert(GetResourceState(BRIDGE_NAME) == "started", ("^1%s must be started before %s.^0"):format(BRIDGE_NAME, RESOURCE_NAME))
assert(lib, ("^1%s needs @ox_lib/init.lua loaded before @%s/init.lua.^0"):format(RESOURCE_NAME, BRIDGE_NAME))

local IS_SERVER = IsDuplicityVersion()
local CONTEXT = IS_SERVER and "server" or "client"

---@class BridgeCategory
---@field field string PebbleBridge field holding the loaded bridge.
---@field setting string Settings key and convar suffix; lowercased, also the folder under modules/<side>/.
---@field candidates string[] Resources checked in order when the setting is "auto".
---@field fallback? string Module used when no candidate is started.
---@field detect? fun(): string? Checked before the candidates when the setting is "auto".
---@field server boolean
---@field client boolean

---A Discord webhook in the convars means the owner wants Discord logs.
---@return string?
local function detectLogProvider()
    return PebbleBridge.settings.logWebhook ~= "" and "discord" or nil
end

-- Detection order matters where resources overlap, e.g. codem-inventoryv2 also answers to ox_inventory exports.
---@type BridgeCategory[]
local CATEGORIES = {
    {
        field = "Framework", setting = "framework", server = true, client = true, fallback = "standalone",
        candidates = { "qbx_core", "qb-core", "es_extended" },
    },
    {
        field = "Inventory", setting = "inventory", server = true, client = false,
        candidates = {
            "codem-inventoryv2", "ox_inventory", "tgiann-inventory", "qs-inventory",
            "qb-inventory", "ps-inventory", "codem-inventory",
        },
    },
    {
        field = "Target", setting = "target", server = false, client = true, fallback = "textui",
        candidates = { "ox_target", "qb-target", "sleepless_interact" },
    },
    {
        field = "Dispatch", setting = "dispatch", server = true, client = false, fallback = "none",
        candidates = {
            "ps-dispatch", "cd_dispatch", "qs-dispatch", "rcore_dispatch", "core_dispatch",
            "lb-tablet", "tk_dispatch", "origen_police", "codem-dispatch", "aty_dispatch",
        },
    },
    {
        field = "VehicleKeys", setting = "vehicleKeys", server = true, client = false, fallback = "none",
        candidates = {
            "qbx_vehiclekeys", "qb-vehiclekeys", "Renewed-Vehiclekeys", "wasabi_carlock",
            "MrNewbVehicleKeys", "vehicles_keys", "cd_garage",
        },
    },
    {
        field = "Fuel", setting = "fuel", server = true, client = true, fallback = "native",
        candidates = { "ox_fuel", "LegacyFuel", "cdn-fuel", "Renewed-Fuel", "lc_fuel", "rcore_fuel" },
    },
    {
        field = "Medical", setting = "medical", server = true, client = true, fallback = "none",
        candidates = {
            "wasabi_ambulance", "wasabi_ambulance_v2", "osp_ambulance", "p-ambulancejob", "tk_ambulancejob",
            "qbx_medical", "qb-ambulancejob", "esx_ambulancejob",
        },
    },
    {
        field = "Phone", setting = "phone", server = true, client = false, fallback = "none",
        candidates = { "lb-phone", "qs-smartphone-pro", "gksphone", "yseries", "17mov_Phone" },
    },
    {
        field = "Appearance", setting = "appearance", server = false, client = true, fallback = "none",
        candidates = { "illenium-appearance", "fivem-appearance", "qb-clothing", "skinchanger" },
    },
    {
        field = "Notify", setting = "notify", server = true, client = true, fallback = "framework",
        candidates = { "wasabi_notify", "okokNotify", "lation_ui", "brutal_notify", "mythic_notify" },
    },
    {
        field = "Progress", setting = "progress", server = false, client = true, fallback = "ox_lib",
        candidates = { "lation_ui", "wasabi_uikit", "progressbar", "esx_progressbar" },
    },
    {
        field = "TextUI", setting = "textUI", server = false, client = true, fallback = "ox_lib",
        candidates = { "lation_ui", "okokTextUI", "jg-textui", "cd_drawtextui", "esx_textui", "qb-core" },
    },
    {
        field = "Menu", setting = "menu", server = false, client = true, fallback = "ox_lib",
        candidates = { "lation_ui", "wasabi_uikit", "qb-menu" },
    },
    {
        field = "Input", setting = "input", server = false, client = true, fallback = "ox_lib",
        candidates = { "lation_ui", "wasabi_uikit", "qb-input" },
    },
    {
        field = "Log", setting = "log", server = true, client = false, fallback = "ox_lib",
        candidates = { "fmsdk" },
        detect = detectLogProvider,
    },
}

---@type table<string, any>
local modules = {}

---@param path string Path inside pebble_bridge without extension.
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

---@param key string
---@param fallback any
---@return string
local function getSetting(key, fallback)
    return GetConvar(("pebble_bridge:%s"):format(key), tostring(fallback))
end

---@return PebbleBridgeSettings
local function loadSettings()
    local chunk = readFile("config")
    assert(chunk, ("^1%s/config.lua is missing^0"):format(BRIDGE_NAME))

    local config = runChunk("config", chunk) --[[@as table]]
    local settings = {
        lootWindow = getSetting("lootWindow", config.lootWindow) == "true",
        debug = getSetting("debug", config.debug) == "true",
        progressStyle = getSetting("progressStyle", config.progressStyle or "bar"),
        logWebhook = getSetting("logWebhook", ""),
        lootWindowSearchSeconds = config.lootWindowSearchSeconds,
        messages = config.messages,
    }

    for i = 1, #CATEGORIES do
        local key = CATEGORIES[i].setting
        settings[key] = getSetting(key, config[key] or "auto")
    end

    return settings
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
---@param minVersion string e.g. "1.1.0"
function PebbleBridge.require(minVersion)
    local major, minor, patch = parseVersion(PebbleBridge.version)
    local needMajor, needMinor, needPatch = parseVersion(minVersion)

    local compatible = major == needMajor
        and (minor > needMinor or (minor == needMinor and patch >= needPatch))

    assert(compatible, ("^1%s needs %s %d.x (%s or newer), found %s^0")
        :format(RESOURCE_NAME, BRIDGE_NAME, needMajor, minVersion, PebbleBridge.version))
end

---@param category BridgeCategory
---@return string?
local function resolveName(category)
    local configured = PebbleBridge.settings[category.setting]
    local detected = configured == "auto" and category.detect and category.detect()
    if detected then return detected end

    return resolveResource(PebbleBridge.settings[category.setting], category.candidates, category.fallback)
end

---Picks the provider's module for this side, or the side's shared "default" module for that category.
---@param category BridgeCategory
---@param name string
---@return string
local function findModulePath(category, name)
    local folder = category.setting:lower()
    local path = ("%s/%s/%s"):format(CONTEXT, folder, name:lower())
    if PebbleBridge.hasModule(path) then return path end

    local defaultPath = ("%s/%s/default"):format(CONTEXT, folder)
    assert(PebbleBridge.hasModule(defaultPath), ("^1unsupported %s '%s'^0"):format(category.setting, name))
    return defaultPath
end

---@param category BridgeCategory
---@return any
local function loadCategory(category)
    local name = PebbleBridge[("%sName"):format(category.setting)]
    assert(name, ("^1%s needs a supported %s; set pebble_bridge:%s^0"):format(RESOURCE_NAME, category.setting, category.setting))

    local bridge = PebbleBridge.loadModule(findModulePath(category, name))

    local derivePath = ("%s/derive/%s"):format(CONTEXT, category.setting:lower())
    if PebbleBridge.hasModule(derivePath) then
        bridge = PebbleBridge.loadModule(derivePath)(bridge)
    end

    return bridge
end

---@type table<string, fun(): any>
local resolvers = {}

---@param category BridgeCategory
local function addResolvers(category)
    local function resolveCategoryName()
        return resolveName(category)
    end

    local function resolveCategory()
        return loadCategory(category)
    end

    resolvers[("%sName"):format(category.setting)] = resolveCategoryName
    if category[CONTEXT] then
        resolvers[category.field] = resolveCategory
    end
end

for i = 1, #CATEGORIES do
    addResolvers(CATEGORIES[i])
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

-- Net events the server side of the bridge triggers on clients must exist before they arrive.
if not IS_SERVER then
    PebbleBridge.loadModule("client/handlers")
end
