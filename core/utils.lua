function getPlayerPed()
    local id = GetPlayerId()
    if not id then return nil end
    local ped = GetPlayerChar(id)
    if not ped or ped == 0 then return nil end
    return ped
end

function getPlayerMoney(playerId)
    local id = playerId or GetPlayerId()
    if not id then return nil end
    return StoreScore(id)
end

function addPlayerMoney(amount, playerId)
    local id = playerId or GetPlayerId()
    if not id then return false end
    AddScore(id, amount)
    return true
end

function setPlayerMoney(amount, playerId)
    local id = playerId or GetPlayerId()
    if not id then return false end
    local current = getPlayerMoney(id)
    if not current then
        Log.Print("[utils] setPlayerMoney : STORE_SCORE indisponible, abandon")
        return false
    end
    local delta = amount - current
    if delta ~= 0 then AddScore(id, delta) end
    return true
end

function getPlayerWanted(playerId)
    local id = playerId or GetPlayerId()
    if not id then return nil end
    return StoreWantedLevel(id)
end

function setPlayerWanted(level, playerId)
    local id = playerId or GetPlayerId()
    if not id then return false end
    AlterWantedLevel(id, level)
    ApplyWantedLevelChangeNow(id)
    return true
end

function clearPlayerWanted(playerId)
    local id = playerId or GetPlayerId()
    if not id then return false end
    ClearWantedLevel(id)
    ApplyWantedLevelChangeNow(id)
    return true
end

function forEachConnectedPlayer(fn)
    for i = 0, 31 do
        if IsNetworkPlayerActive(i) then fn(i) end
    end
end

local SESSION_RECHECK_MS = 1000
local inSession, sessionCheckedAtMs = false, nil

function isInNetworkSession()
    local now = Script.TimeMs()
    if sessionCheckedAtMs and (now - sessionCheckedAtMs) < SESSION_RECHECK_MS then
        return inSession
    end
    sessionCheckedAtMs = now

    inSession = false
    if not IsNetworkSession() then return false end
    for i = 0, 31 do
        if IsNetworkPlayerActive(i) then
            inSession = true
            break
        end
    end
    return inSession
end

function toggle(name, get, set)
    return {
        name = name,
        rightText = function() return get() and "ON" or "OFF" end,
        rightColor = function() return get() and COLOR_ON or COLOR_OFF end,
        action = function() set(not get()) end,
    }
end

function stateToggle(name, key)
    return toggle(name,
        function() return TrainerState[key] end,
        function(v) TrainerState[key] = v end)
end

function selector(opts)
    local step = opts.step or 1
    local function list()
        return type(opts.values) == "function" and opts.values() or opts.values
    end
    local function move(delta)
        local values = list()
        local n = #values
        if n == 0 then return end

        opts.state[opts.key] = ((opts.state[opts.key] + delta - 1) % n) + 1
        if opts.applyOnChange and opts.onApply then
            opts.onApply(values[opts.state[opts.key]])
        end
    end
    return {
        name = opts.name,
        rightText = function()
            local values = list()
            local n = #values
            if n == 0 then return "< - >" end
            local i = opts.state[opts.key]
            if i > n or i < 1 then
                i = ((i - 1) % n) + 1
                opts.state[opts.key] = i
            end
            local v = values[i]
            return "< " .. (opts.format and opts.format(v) or tostring(v)) .. " >"
        end,
        onLeft = function() move(-step) end,
        onRight = function() move(step) end,
        action = function()
            local values = list()
            if opts.onApply and #values > 0 then
                opts.onApply(values[opts.state[opts.key]])
            end
        end,
    }
end
