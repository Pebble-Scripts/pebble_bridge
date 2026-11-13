---@type MedicalBridge
local medical = {}

function medical.isDead(src)
    if src == nil or src == cache.serverId then
        return exports.osp_ambulance:isDead() == true
    end

    local data = exports.osp_ambulance:GetAmbulanceData(src)
    return data ~= nil and (data.isDead == true or data.inLastStand == true)
end

function medical.revive()
    error("Medical.revive is server only")
end

return medical
