---Client net events the server side of the bridge triggers. Loaded up front so they exist before the server uses them.

local REVIVE_HEALTH = 200

---@param event string
---@return string
local function scopeEvent(event)
    return ("%s:%s"):format(PebbleBridge.resource, event)
end

---@param netId integer
---@param amount number
local function onSetFuel(netId, amount)
    local vehicle = NetToVeh(netId)
    if vehicle == 0 then return end

    PebbleBridge.Fuel.set(vehicle, amount)
end

---@param coords vector3
---@param blipData DispatchBlip
---@param minutes number
local function onDispatchBlip(coords, blipData, minutes)
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, blipData.sprite)
    SetBlipColour(blip, blipData.colour)
    SetBlipScale(blip, blipData.scale + 0.0)
    SetBlipFlashes(blip, blipData.flash == true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentSubstringPlayerName(blipData.text)
    EndTextCommandSetBlipName(blip)

    local function removeBlip()
        RemoveBlip(blip)
    end

    SetTimeout(math.floor(minutes * 60000), removeBlip)
end

---@param options NotifyOptions
local function onNotify(options)
    PebbleBridge.Notify.notify(options)
end

---Fallback revive for servers without a medical resource.
local function onRevive()
    local coords = GetEntityCoords(cache.ped)
    NetworkResurrectLocalPlayer(coords.x, coords.y, coords.z, GetEntityHeading(cache.ped), 0, false)
    SetEntityHealth(cache.ped, REVIVE_HEALTH)
    ClearPedBloodDamage(cache.ped)
end

RegisterNetEvent(scopeEvent("client:setFuel"), onSetFuel)
RegisterNetEvent(scopeEvent("client:dispatchBlip"), onDispatchBlip)
RegisterNetEvent(scopeEvent("client:revive"), onRevive)
RegisterNetEvent(scopeEvent("client:notify"), onNotify)

local inventoryName = PebbleBridge.inventoryName
local inventoryHelper = inventoryName and ("client/inventory/%s"):format(inventoryName)
if inventoryHelper and PebbleBridge.hasModule(inventoryHelper) then
    PebbleBridge.loadModule(inventoryHelper)
end
