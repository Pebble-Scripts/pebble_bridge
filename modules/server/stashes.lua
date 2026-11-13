---Helpers for inventories that keep loot stashes in their own database table.

local STASH_PREFIX = ("%s_stash_"):format(PebbleBridge.resource)

---@param prefix string
---@return string
local function toLikePattern(prefix)
    return (prefix:gsub("[\\%%_]", "\\%0")) .. "%"
end

---@class StashPurgeOptions
---@field table string
---@field column string

---Deletes stashes this consumer created before a restart.
---@param options StashPurgeOptions
local function purgeLeftovers(options)
    if GetResourceState("oxmysql") ~= "started" then
        lib.print.warn(("oxmysql is not started; old loot stashes in `%s` were not purged"):format(options.table))
        return
    end

    local function onPurged(_, err)
        if err then
            lib.print.warn(("could not purge old loot stashes from `%s`: %s"):format(options.table, err))
        end
    end

    local query = ("DELETE FROM `%s` WHERE `%s` LIKE ?"):format(options.table, options.column)
    exports.oxmysql:update(query, { toLikePattern(STASH_PREFIX) }, onPurged, PebbleBridge.resource, true)
end

return {
    prefix = STASH_PREFIX,
    purgeLeftovers = purgeLeftovers,
}
