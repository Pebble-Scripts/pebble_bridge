---No framework: license identifiers, ace groups, no money, jobs or metadata.

---@type table<string, true>
local warned = {}

---@param feature string
local function warnUnsupported(feature)
    if warned[feature] then return end

    warned[feature] = true
    lib.print.warn(("%s is not available without a framework"):format(feature))
end

---@type FrameworkBridge
local framework = {}

function framework.getIdentifier(src)
    return GetPlayerIdentifierByType(src --[[@as string]], "license")
end

function framework.getSourceByIdentifier(identifier)
    local players = GetPlayers()
    for i = 1, #players do
        if GetPlayerIdentifierByType(players[i], "license") == identifier then
            return tonumber(players[i])
        end
    end
end

function framework.getName(src)
    return GetPlayerName(src)
end

function framework.hasGroup(src, group)
    return IsPlayerAceAllowed(src --[[@as string]], ("group.%s"):format(group))
end

function framework.notify(src, message, notifyType)
    TriggerClientEvent("ox_lib:notify", src, { description = message, type = notifyType })
end

function framework.getMoney()
    warnUnsupported("money")
    return 0
end

function framework.addMoney()
    warnUnsupported("money")
    return false
end

function framework.removeMoney()
    warnUnsupported("money")
    return false
end

function framework.getJob()
    return nil
end

function framework.getGang()
    return nil
end

function framework.getMetadata()
    warnUnsupported("player metadata")
end

function framework.setMetadata()
    warnUnsupported("player metadata")
end

---ox_inventory can report item use without a framework through its usingItem hook.
function framework.registerUsableItem(name, callback)
    if GetResourceState("ox_inventory") ~= "started" then
        warnUnsupported("usable items")
        return
    end

    local function onUsing(payload)
        callback(payload.source, { name = payload.item.name, slot = payload.item.slot, metadata = payload.item.metadata })
    end

    exports.ox_inventory:registerHook("usingItem", onUsing, { itemFilter = { [name] = true } })
end

function framework.onPlayerLoaded(callback)
    local function onJoining()
        callback(source --[[@as number]])
    end

    AddEventHandler("playerJoining", onJoining)
end

function framework.onPlayerUnloaded(callback)
    local function onDropped()
        callback(source --[[@as number]])
    end

    AddEventHandler("playerDropped", onDropped)
end

return framework
