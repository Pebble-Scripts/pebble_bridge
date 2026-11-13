---@param stashId string
---@param data { label: string, maxweight: number, slots: integer }
local function openStash(stashId, data)
    TriggerServerEvent("inventory:server:OpenInventory", "stash", stashId, data)
    TriggerEvent("inventory:client:SetCurrentStash", stashId)
end

RegisterNetEvent(("%s:client:qsOpenStash"):format(PebbleBridge.resource), openStash)
