---Medical resources publish death through player state bags under different keys; this reads all of them.

---@param src number
---@return boolean
local function isDeadByState(src)
    local state = Player(src).state
    local dead = state.dead

    return state.isDead == true
        or dead == true or dead == "dead" or dead == "laststand"
        or state.laststand == true
        or state.inLastStand == true
end

return isDeadByState
