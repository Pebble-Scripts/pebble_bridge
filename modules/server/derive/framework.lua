---Adds the job and gang helpers every server framework bridge shares.

---@param value string|string[]
---@return table<string, true>
local function toSet(value)
    if type(value) == "string" then return { [value] = true } end

    local set = {}
    for i = 1, #value do set[value[i]] = true end
    return set
end

---@param entry BridgeJob|BridgeGang|nil
---@param names table<string, true>
---@param minGrade? integer
---@return boolean
local function matches(entry, names, minGrade)
    return entry ~= nil and names[entry.name] == true and entry.grade >= (minGrade or 0)
end

---@param framework FrameworkBridge
---@return FrameworkBridge
local function deriveFramework(framework)
    ---@param jobs string|string[]
    ---@param onDutyOnly boolean
    ---@return number[]
    local function collectPlayers(jobs, onDutyOnly)
        local names = toSet(jobs)
        local players = GetPlayers()
        local found = {}
        local size = 0

        for i = 1, #players do
            local src = tonumber(players[i]) --[[@as number]]
            local job = framework.getJob(src)
            if matches(job, names) and (not onDutyOnly or job.onDuty) then
                size += 1
                found[size] = src
            end
        end

        return found
    end

    ---Kept on Framework for 1.0 callers; the Notify bridge decides how it looks.
    function framework.notify(src, message, notifyType)
        PebbleBridge.Notify.notify(src, { message = message, type = notifyType })
    end

    function framework.hasJob(src, jobs, minGrade)
        return matches(framework.getJob(src), toSet(jobs), minGrade)
    end

    function framework.hasJobOnDuty(src, jobs, minGrade)
        local job = framework.getJob(src)
        return matches(job, toSet(jobs), minGrade) and job.onDuty
    end

    function framework.hasGang(src, gangs, minGrade)
        return matches(framework.getGang(src), toSet(gangs), minGrade)
    end

    function framework.getPlayersWithJob(jobs)
        return collectPlayers(jobs, false)
    end

    function framework.getPlayersOnDuty(jobs)
        return collectPlayers(jobs, true)
    end

    return framework
end

return deriveFramework
