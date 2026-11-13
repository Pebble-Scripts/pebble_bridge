---Fills defaults so every dispatch module can rely on a complete alert.

local DEFAULT_DURATION = 5
local DEFAULT_CODE = "10-90"
local DEFAULT_BLIP = { sprite = 161, colour = 1, scale = 1.0 }

---@param alert DispatchAlert
---@return DispatchAlert
local function normalizeAlert(alert)
    assert(type(alert.jobs) == "table" and #alert.jobs > 0, "dispatch alert needs at least one job")
    assert(alert.coords and alert.title, "dispatch alert needs coords and a title")

    local blip = alert.blip or DEFAULT_BLIP
    return {
        jobs = alert.jobs,
        coords = alert.coords,
        title = alert.title,
        message = alert.message or alert.title,
        code = alert.code or DEFAULT_CODE,
        duration = alert.duration or DEFAULT_DURATION,
        priority = alert.priority == true,
        blip = {
            sprite = blip.sprite or DEFAULT_BLIP.sprite,
            colour = blip.colour or DEFAULT_BLIP.colour,
            scale = blip.scale or DEFAULT_BLIP.scale,
            text = blip.text or alert.title,
            flash = blip.flash or alert.priority == true,
        },
    }
end

return normalizeAlert
