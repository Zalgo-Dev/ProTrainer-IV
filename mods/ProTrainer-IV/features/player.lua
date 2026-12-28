function requestSpawnSelectedModel()
    local entry = TrainerState.modelList[TrainerState.modelIndex]
    TrainerState.spawningPlayerModelHash = entry.hash or GetHashKey(entry.name)
    if IsModelInCdimage(TrainerState.spawningPlayerModelHash) then
        RequestModel(TrainerState.spawningPlayerModelHash)
        TrainerState.spawnModelRequested = true
        TrainerState.modelRequestTicks = 0
    end
end

function handleModelSpawnPolling()
    if not TrainerState.spawnModelRequested then return end

    if HasModelLoaded(TrainerState.spawningPlayerModelHash) then
        local ped = getPlayerPed()
        local inCar = ped and IsCharInAnyCar(ped)
        if inCar then

            TrainerState.modelRequestTicks = TrainerState.modelRequestTicks + 1
            if TrainerState.modelRequestTicks > 100 then
                MarkModelAsNoLongerNeeded(TrainerState.spawningPlayerModelHash)
                TrainerState.spawnModelRequested = false
            end
            return
        end

        local id = GetPlayerId()
        if id then
            if ped then ClearCharTasksImmediately(ped) end
            ChangePlayerModel(id, TrainerState.spawningPlayerModelHash)
            if ped then

                local x, y, z = GetCharCoordinates(ped)
                if x then
                    SetCharCoordinates(ped, x, y, z + 0.1)
                    SetCharCoordinates(ped, x, y, z)
                end
            end
        end
        MarkModelAsNoLongerNeeded(TrainerState.spawningPlayerModelHash)
        TrainerState.spawnModelRequested = false
    else
        TrainerState.modelRequestTicks = TrainerState.modelRequestTicks + 1
        if TrainerState.modelRequestTicks > 100 then
            MarkModelAsNoLongerNeeded(TrainerState.spawningPlayerModelHash)
            TrainerState.spawnModelRequested = false
        else
            RequestModel(TrainerState.spawningPlayerModelHash)
        end
    end
end

playerMenu = {
    title = "PLAYER",
    items = {
        stateToggle("God Mode", "invincible"),
		stateToggle("Invisibility", "invisibleNiko"),
        stateToggle("AI Ignore Player", "invisibleAI"),
        stateToggle("Never Wanted", "neverWanted"),
        stateToggle("Super Sprint", "superSpeed"),
        stateToggle("Seatbelt", "antiFall"),
        stateToggle("Drunk Mode", "drugged"),
        stateToggle("Freeze Player", "frozen"),
        stateToggle("Noclip", "noclip"),
        selector({
            name = "Wanted Level",
            values = { 0, 1, 2, 3, 4, 5, 6 },
            state = TrainerState, key = "wantedLevelIndex",
            onApply = function(v) setPlayerWanted(v) end,
        }),
        selector({
            name = "Set Money",
            values = { 10000, 50000, 100000, 500000, 1000000, 5000000 },
            state = TrainerState, key = "moneyIndex",
            format = function(v) return v .. " $" end,
            onApply = function(v) setPlayerMoney(v) end,
        }),
        selector({
            name = "Change Model",
            values = TrainerState.modelList,
            state = TrainerState, key = "modelIndex",
            format = function(v) return v.name end,
            onApply = function() requestSpawnSelectedModel() end,
        }),
        { name = "Restore Health & Armor", action = function()
            local ped = getPlayerPed()
            if not ped then return end
            SetCharHealth(ped, 200.0)
            local armour = GetCharArmour(ped)
            if armour and armour < 100 then AddArmourToChar(ped, 100 - armour) end
        end },
        { name = "Clear Wanted Level", action = function()
            clearPlayerWanted()
            TrainerState.wantedLevelIndex = 1
        end },
        { name = "Add Money (+$50k)", action = function() addPlayerMoney(50000) end },
        { name = "Force Ragdoll", action = function()
            local ped = getPlayerPed()
            if ped then

                SwitchPedToRagdoll(ped, 10000, 10000, false, true, true, false)
            end
        end },

        { name = "Skyfall (parachute)", action = function()
            local ped = getPlayerPed()
            if not ped then return end
            Thread.Create(function()

                local chute = GetHashKey("E2_Parachute")
                RequestModel(chute)
                RequestAnims("PARACHUTE")
                local frames = 0
                while (not HasModelLoaded(chute) or not HaveAnimsLoaded("PARACHUTE")) and frames < 300 do
                    Thread.Wait(0)
                    frames = frames + 1
                end
                local x, y, z = GetCharCoordinates(ped)
                if type(x) ~= "number" then return end
                if IsCharInAnyCar(ped) then WarpCharFromCarToCoord(ped, x, y, z) end
                if HasCharGotWeapon(ped, 41) then RemoveWeaponFromChar(ped, 41) end
                SetCurrentCharWeapon(ped, 0, true)

                local packModel = GetHashKey("E2_Para_pack_DYN")
                local function spawnPack()
                    RequestModel(packModel)
                    local f = 0
                    while not HasModelLoaded(packModel) and f < 300 do Thread.Wait(0) f = f + 1 end
                    if not HasModelLoaded(packModel) then return nil end
                    local px, py, pz = GetCharCoordinates(ped)
                    local o = CreateObjectNoOffset(packModel, px, py, pz, true)
                    MarkModelAsNoLongerNeeded(packModel)
                    if not o or o == 0 then return nil end
                    SetObjectDynamic(o, false)
                    SetObjectCollision(o, false)
                    AttachObjectToPed(o, ped, 13985, 0.032, 0.002, 0.0, -0.2, 89.5, -0.5, 1)
                    return o
                end
                local function dropPack(o)
                    if o and DoesObjectExist(o) then DetachObject(o, false) DeleteObject(o) end
                end
                local pack = spawnPack()
                if pack then
                    Thread.Create(function()
                        local started = false
                        local t0 = Script.TimeMs()
                        local function running()
                            local n = GetNumberOfInstancesOfStreamedScript("parachute_player") or 0
                            if n > 0 then started = true end
                            return n > 0
                        end

                        while DoesObjectExist(pack) do
                            Thread.Wait(0)
                            local alive = running()
                            local opened = IsCharPlayingAnim(ped, "PARACHUTE", "Open_chute")
                                or IsCharPlayingAnim(ped, "PARACHUTE", "Hang_Idle")
                            local ended = started and not alive
                            local timedOut = (not started) and (Script.TimeMs() - t0 > 60000)
                            if opened or ended or timedOut or IsCharDead(ped) then
                                dropPack(pack)
                                if not opened then return end
                                break
                            end
                        end

                        for _ = 1, 3 do Thread.Wait(0) end
                        if not running() or IsCharDead(ped) then return end
                        pack = spawnPack()
                        while pack and DoesObjectExist(pack) do
                            Thread.Wait(0)
                            if not running() or IsCharDead(ped) then dropPack(pack) return end
                        end
                    end)
                end
                SetCharCoordinates(ped, x, y, z + 300.0)
                for _ = 1, 5 do Thread.Wait(0) end
                if DoesScriptExist("parachute_player") then
                    TerminateAllScriptsWithThisName("parachute_player")
                    RequestScript("parachute_player")
                    frames = 0
                    while not HasScriptLoaded("parachute_player") and frames < 300 do Thread.Wait(0) frames = frames + 1 end
                    if HasScriptLoaded("parachute_player") then
                        StartNewScript("parachute_player", 512)
                        MarkScriptAsNoLongerNeeded("parachute_player")
                    end
                end
            end)
        end },
        { name = "Explode Player", action = function()
            local ped = getPlayerPed()
            if not ped then return end
            local x, y, z = GetCharCoordinates(ped)
            if type(x) == "number" then AddExplosion(x, y, z, 7, 10.0, true, false, 0.0) end
        end },
    },
}
