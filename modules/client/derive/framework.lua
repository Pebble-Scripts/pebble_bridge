---Adds the job helpers every client framework bridge shares.

---@param value string|string[]
---@return table<string, true>
local function toSet(value)
    if type(value) == "string" then return { [value] = true } end

    local set = {}
    for i = 1, #value do set[value[i]] = true end
    return set
end

---@param framework ClientFrameworkBridge
---@return ClientFrameworkBridge
local function deriveFramework(framework)
    function framework.hasJob(jobs, minGrade)
        local job = framework.getJob()
        return job ~= nil and toSet(jobs)[job.name] == true and job.grade >= (minGrade or 0)
    end

    function framework.hasJobOnDuty(jobs, minGrade)
        return framework.hasJob(jobs, minGrade) and framework.getJob().onDuty
    end

    return framework
end

return deriveFramework
