---esx_progressbar blocks until the bar finishes or is cancelled. It has no prop support.

---@type ProgressBridge
local progress = {}

local active = false

---@param anim? table
---@return table?
local function toESXAnimation(anim)
    if not anim then return nil end
    if anim.scenario then
        return { type = "Scenario", Scenario = anim.scenario }
    end
    return { type = "anim", dict = anim.dict, lib = anim.clip }
end

function progress.start(options)
    if active then return false end

    local cancelled = false
    local function onCancel()
        cancelled = true
    end

    active = true
    exports.esx_progressbar:Progressbar(options.label, options.duration, {
        FreezePlayer = options.disable and options.disable.move == true,
        animation = toESXAnimation(options.anim),
        onCancel = onCancel,
    })
    active = false
    return not cancelled
end

function progress.isActive()
    return active
end

return progress
