---@type ClientFrameworkBridge
local framework = {}

function framework.onPlayerLoaded(callback)
    RegisterNetEvent("QBCore:Client:OnPlayerLoaded", callback)
end

function framework.onPlayerUnloaded(callback)
    RegisterNetEvent("qbx_core:client:playerLoggedOut", callback)
end

function framework.isPlayerLoaded()
    return LocalPlayer.state.isLoggedIn == true
end

function framework.canInteract()
    local metadata = exports.qbx_core:GetPlayerData().metadata
    return not metadata.isdead and not metadata.inlaststand and not metadata.ishandcuffed
end

return framework
