local function addBlipForChar(pChar)
    local blip = AddBlipForChar(pChar)
    if type(blip) ~= "number" or blip == 0 then return nil end
    return blip
end

local function resurrectPlayer(pid, x, y, z)
    ResurrectNetworkPlayer(pid, x, y, z, 0.0)
end

function buildPlayerSubMenu(pName)

    local function getPid()
        for i = 0, 31 do
            if IsNetworkPlayerActive(i) and GetPlayerName(i) == pName then return i end
        end
        return -1
    end

    local function onChar(fn)
        return function()
            local pid = getPid()
            if pid == -1 then return end
            local pChar = GetPlayerChar(pid)
            if pChar and pChar ~= 0 then fn(pChar, pid) end
        end
    end

    local function onPid(fn)
        return function()
            local pid = getPid()
            if pid ~= -1 then fn(pid) end
        end
    end

    return {
        title = pName,
        items = {
            {
                name = "Connected",
                rightText = function() return getPid() ~= -1 and "YES" or "NO" end,
                rightColor = function() return getPid() ~= -1 and COLOR_ON or COLOR_OFF end,
            },
            { name = "Teleport To Player", action = onChar(function(pChar)
                local myPed = getPlayerPed()
                if not myPed then return end
                local x, y, z = GetCharCoordinates(pChar)
                if type(x) == "number" then SetCharCoordinates(myPed, x, y, z + 1.0) end
            end) },
            { name = "God Mode On", action = onChar(function(pChar) SetCharInvincible(pChar, true) end) },
            { name = "Give $50k", action = onPid(function(pid) AddScore(pid, 50000) end) },
            { name = "Clear Wanted Level", action = onPid(function(pid) clearPlayerWanted(pid) end) },
            { name = "Resurrect Player", action = onChar(function(pChar, pid)
                local x, y, z = GetCharCoordinates(pChar)
                if type(x) == "number" then resurrectPlayer(pid, x, y, z) end
            end) },
            { name = "Strip Weapons", action = onChar(function(pChar) RemoveAllCharWeapons(pChar) end) },
            { name = "Max Wanted Level", action = onPid(function(pid) setPlayerWanted(6, pid) end) },
            { name = "Force Invisible", action = onChar(function(pChar) SetCharVisible(pChar, false) end) },
            { name = "Mute Player", action = onPid(function(pid) NetworkSetPlayerMuted(pid, true) end) },
            { name = "Unmute Player", action = onPid(function(pid) NetworkSetPlayerMuted(pid, false) end) },
            { name = "Eject From Car", action = onChar(function(pChar)
                local car = GetCarCharIsUsing(pChar)
                if car and car ~= 0 then TaskLeaveCarImmediately(pChar, car) end
            end) },
            { name = "Explode Car", action = onChar(function(pChar)
                local car = GetCarCharIsUsing(pChar)
                if car and car ~= 0 then ExplodeCar(car, true, false) end
            end) },
            { name = "Set On Fire", action = onChar(function(pChar) StartCharFire(pChar) end) },
            { name = "Explode Player", action = onChar(function(pChar)
                local x, y, z = GetCharCoordinates(pChar)
                if type(x) == "number" then AddExplosion(x, y, z, 7, 10.0, true, false, 0.0) end
            end) },
            { name = "Kick Player", action = onPid(function(pid) NetworkKickPlayer(pid, true) end) },
        },
    }
end

local subMenuCache = {}

local function playerSubMenu(pName)
    local menu = subMenuCache[pName]
    if not menu then
        menu = buildPlayerSubMenu(pName)
        subMenuCache[pName] = menu
    end
    return menu
end

function buildPlayersMenu()
    local staticItems = {
        {
            name = "In Session",
            rightText = function() return IsNetworkSession() and "YES" or "NO" end,
            rightColor = function() return IsNetworkSession() and COLOR_ON or COLOR_OFF end,
        },
        {
            name = "Am I Host",
            rightText = function() return IsThisMachineTheServer() and "YES" or "NO" end,
            rightColor = function() return IsThisMachineTheServer() and COLOR_ON or COLOR_OFF end,
        },
        {
            name = "My Name",
            rightText = function() return GetPlayerName(GetPlayerId()) end,
        },
        {
            name = "My Score",
            rightText = function()

                local score = GetGamerNetworkScore(GetPlayerId(), 0, 0)
                return type(score) == "number" and tostring(score) or "N/A"
            end,
        },

        toggle("Player Names",
            function() return TrainerState.netShowNames end,
            function(v)
                TrainerState.netShowNames = v
                DisplayPlayerNames(v and 1 or 0)
            end),
        stateToggle("Force Low Wanted (All)", "netForceLowWanted"),
        toggle("Spectator Mode",
            function() return TrainerState.netSpectateActive end,
            function(v)
                TrainerState.netSpectateActive = v
                SetInSpectatorMode(v and 1 or 0)
            end),
        toggle("Sync Weather & Time",
            function() return TrainerState.netSyncWeatherTime end,
            function(v)
                TrainerState.netSyncWeatherTime = v
                SetSyncWeatherAndGameTime(v and 1 or 0)
            end),
        { name = "Show All Player Blips", action = function()
            forEachConnectedPlayer(function(i)
                local pChar = GetPlayerChar(i)
                if not pChar or pChar == 0 then return end
                local blip = addBlipForChar(pChar)
                if not blip then return end
                ChangeBlipSprite(blip, 280)
                ChangeBlipColour(blip, i)
                ChangeBlipScale(blip, 1.0)
                ChangeBlipNameFromAscii(blip, GetPlayerName(i))
                SetBlipAsFriendly(blip, true)
            end)
        end },
        { name = "Explode All Players", action = function()
            local myId = GetPlayerId()
            forEachConnectedPlayer(function(i)
                if i == myId then return end
                local pChar = GetPlayerChar(i)
                if pChar and pChar ~= 0 then
                    local x, y, z = GetCharCoordinates(pChar)
                    if type(x) == "number" then AddExplosion(x, y, z, 7, 10.0, true, false, 0.0) end
                end
            end)
        end },
        { name = "Set All Players On Fire", action = function()
            local myId = GetPlayerId()
            forEachConnectedPlayer(function(i)
                if i == myId then return end
                local pChar = GetPlayerChar(i)
                if pChar and pChar ~= 0 then StartCharFire(pChar) end
            end)
        end },
        { name = "Leave Network Game", action = function() NetworkLeaveGame() end },
    }

    local STATIC_COUNT = #staticItems

    local playersMenu = { title = "MULTIPLAYER", items = staticItems }

    playersMenu.update = function(self)
        local items = self.items

        local currentName
        if TrainerState.cursor > STATIC_COUNT and items[TrainerState.cursor] then
            currentName = items[TrainerState.cursor].pName
        end

        for i = #items, STATIC_COUNT + 1, -1 do
            items[i] = nil
        end

        local seenNames = {}
        for i = 0, 31 do
            if IsNetworkPlayerActive(i) then
                local pName = GetPlayerName(i)
                if pName and pName ~= "**Invalid**" and pName ~= "Invalid" and pName ~= "invalid"
                   and not seenNames[pName] then
                    seenNames[pName] = true
                    local slot = i
                    items[#items + 1] = {
                        pName = pName,
                        name = function() return "[" .. slot .. "] " .. GetPlayerName(slot) end,
                        subMenu = playerSubMenu(pName),
                    }
                end
            end
        end

        if currentName then
            for i = STATIC_COUNT + 1, #items do
                if items[i].pName == currentName then
                    TrainerState.cursor = i
                    break
                end
            end
        end
    end

    playersMenu:update()

    return playersMenu
end
