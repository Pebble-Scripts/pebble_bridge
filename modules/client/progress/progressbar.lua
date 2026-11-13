---The QBCore progressbar resource: callback based, so the call waits on a promise.

---@type ProgressBridge
local progress = {}

---@param prop? table
---@return table?
local function toQBProp(prop)
    local first = prop and (prop.model and prop or prop[1])
    if not first then return nil end
    return { model = first.model, bone = first.bone, coords = first.pos, rotation = first.rot }
end

function progress.start(options)
    local disable = options.disable or {}
    local anim = options.anim or {}
    local done = promise.new()

    local function onFinish(cancelled)
        done:resolve(not cancelled)
    end

    exports.progressbar:Progress({
        name = ("%s_%s"):format(PebbleBridge.resource, options.label),
        duration = options.duration,
        label = options.label,
        useWhileDead = options.useWhileDead == true,
        canCancel = options.canCancel ~= false,
        controlDisables = {
            disableMovement = disable.move == true,
            disableCarMovement = disable.car == true,
            disableMouse = disable.mouse == true,
            disableCombat = disable.combat == true,
        },
        animation = {
            animDict = anim.dict,
            anim = anim.clip,
            flags = anim.flag or 49,
            task = anim.scenario,
        },
        prop = toQBProp(options.prop),
    }, onFinish)

    return Citizen.Await(done) == true
end

function progress.isActive()
    return exports.progressbar:isDoingSomething() == true
end

return progress
