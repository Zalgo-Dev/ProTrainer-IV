local function applyPersistentToggles()
    local ped = getPlayerPed()
    if not ped then return end

    local car = GetCarCharIsUsing(ped)
    if car == 0 then car = nil end

    SetCharInvincible(ped, TrainerState.invincible)

    FreezeCharPosition(ped, TrainerState.frozen)

    if TrainerState.netForceLowWanted then

        local n = GetNumberOfPlayers()
        if n then
            for i = 0, n - 1 do
                ClearWantedLevel(i)
            end
        end
    end

    if TrainerState.infiniteAmmo then
        for i = 1, 20 do
            if HasCharGotWeapon(ped, i) then
                SetCharAmmo(ped, i, 9999)
            end
        end
    end

    SetPedDensityMultiplier(TrainerState.noPeds and 0.0 or 1.0)
    SetParkedCarDensityMultiplier(TrainerState.noCars and 0.0 or 1.0)
    SetRandomCarDensityMultiplier(TrainerState.noCars and 0.0 or 1.0)
    DisplayHud(not TrainerState.hideHud)
    DisplayRadar(not TrainerState.hideHud)

    if TrainerState.neverWanted then

        setPlayerWanted(0)
    end

    local pid = GetPlayerId()
    if pid then
        SetEveryoneIgnorePlayer(pid, TrainerState.invisibleAI)
        SetPoliceIgnorePlayer(pid, TrainerState.invisibleAI)
        SetPlayerInvisibleToAi(TrainerState.invisibleAI)
    end

    SetCharMoveAnimSpeedMultiplier(ped, TrainerState.superSpeed and 2.5 or 1.0)

    SetCharCanBeKnockedOffBike(ped, not TrainerState.antiFall)
    SetCharCantBeDraggedOut(ped, TrainerState.antiFall)
    SetCharWillFlyThroughWindscreen(ped, not TrainerState.antiFall)

    SetPedIsDrunk(ped, TrainerState.drugged)

    SetCharVisible(ped, not TrainerState.invisibleNiko)

    if car then
        SetCarVisible(car, not TrainerState.invisibleCar)
        if TrainerState.vehicleGodMode then
            SetCarProofs(car, true, true, true, true, true)
            SetCanBurstCarTyres(car, false)
            SetCarHealth(car, 1000)

            SetCarStrong(car, true)
            SetVehicleDeformationMult(car, 0.0)
        end
        FreezeCarPosition(car, TrainerState.vehicleFrozen)
        if TrainerState.cruiseControl then
            SetCarForwardSpeed(car, TrainerState.cruiseControlSpeed)
        end
    end
end

local function getCamAngles()
    local cam = GetGameCam()
    if not cam or cam == 0 then return nil, nil end
    local rx, _, rz = GetCamRot(cam)
    if type(rz) ~= "number" then return nil, nil end
    return rz, (type(rx) == "number" and rx or 0.0)
end

local function getCamHeading()
    local heading = getCamAngles()
    return heading
end

local function handleNoclip()
    if not TrainerState.noclip then
        if TrainerState.wasNoclip then
            local ped = getPlayerPed()
            if ped then
                SetCharCollision(ped, true)
                FreezeCharPosition(ped, false)
                local car = GetCarCharIsUsing(ped)
                if car and car ~= 0 then
                    SetCarCollision(car, true)
                    FreezeCarPosition(car, false)
                end
            end
            TrainerState.wasNoclip = false
        end

        TrainerState.noclipFwd, TrainerState.noclipRight, TrainerState.noclipUp = 0.0, 0.0, 0.0
        TrainerState.lastNoclipTickMs = nil
        return
    end
    TrainerState.wasNoclip = true

    local ped = getPlayerPed()
    if not ped then return end

    local ent = ped
    local isCar = false
    local car = GetCarCharIsUsing(ped)
    if car and car ~= 0 then
        ent = car
        isCar = true
    end

    if isCar then
        SetCarCollision(ent, false)
        FreezeCarPosition(ent, true)
    else
        SetCharCollision(ent, false)
        FreezeCharPosition(ent, true)
    end

    local x, y, z
    if isCar then
        x, y, z = GetCarCoordinates(ent)
    else
        x, y, z = GetCharCoordinates(ent)
    end
    if type(x) ~= "number" then return end

    local nowMs = Script.TimeMs()
    local dt = TrainerState.lastNoclipTickMs and ((nowMs - TrainerState.lastNoclipTickMs) / 1000.0) or 0.0
    TrainerState.lastNoclipTickMs = nowMs
    local dtClamped = math.min(dt, 0.1)

    local NOCLIP_SPEED_NORMAL = 18.0
    local NOCLIP_SPEED_FAST   = 60.0

    local NOCLIP_SMOOTH_TAU   = 0.07

    local NOCLIP_PITCH_SIGN   = 1.0

    local speedPerSec = NOCLIP_SPEED_NORMAL
    if Input.IsKeyDown(0x10) or Input.IsKeyDown(0xA0) then
        speedPerSec = NOCLIP_SPEED_FAST
    end
    local speed = speedPerSec * dtClamped

    local camHeading, camPitch = getCamAngles()
    if isCar then camHeading = nil end
    if camHeading then
        SetCharHeading(ent, camHeading)
    end

    local inFwd, inRight, inUp = 0.0, 0.0, 0.0
    if Input.IsKeyDown(0x5A) then inFwd = inFwd + 1.0 end
    if Input.IsKeyDown(0x53) then inFwd = inFwd - 1.0 end
    if camHeading then
        if Input.IsKeyDown(0x51) then inRight = inRight - 1.0 end
        if Input.IsKeyDown(0x44) then inRight = inRight + 1.0 end
    end
    if Input.IsKeyDown(0x20) then inUp = inUp + 1.0 end
    if Input.IsKeyDown(0x11) or Input.IsKeyDown(0xA2) then inUp = inUp - 1.0 end

    local mag = math.sqrt(inFwd * inFwd + inRight * inRight)
    if mag > 1.0 then
        inFwd, inRight = inFwd / mag, inRight / mag
    end

    local k = 1.0 - math.exp(-dtClamped / NOCLIP_SMOOTH_TAU)
    TrainerState.noclipFwd   = (TrainerState.noclipFwd   or 0.0) + (inFwd   - (TrainerState.noclipFwd   or 0.0)) * k
    TrainerState.noclipRight = (TrainerState.noclipRight or 0.0) + (inRight - (TrainerState.noclipRight or 0.0)) * k
    TrainerState.noclipUp    = (TrainerState.noclipUp    or 0.0) + (inUp    - (TrainerState.noclipUp    or 0.0)) * k

    local fwd, right, up = TrainerState.noclipFwd, TrainerState.noclipRight, TrainerState.noclipUp

    if math.abs(fwd) < 0.001 then fwd = 0.0 end
    if math.abs(right) < 0.001 then right = 0.0 end
    if math.abs(up) < 0.001 then up = 0.0 end

    local cosP, sinP = 1.0, 0.0
    if camHeading and camPitch then
        local pitchRad = math.rad(camPitch * NOCLIP_PITCH_SIGN)
        cosP, sinP = math.cos(pitchRad), math.sin(pitchRad)

        if cosP < 0.0 then cosP = 0.0 end
    end

    local moveX = right * speed
    local moveY = fwd * speed * cosP
    local moveZ = up * speed + fwd * speed * sinP

    local NOCLIP_TURN_DEG_PER_SEC = 120.0
    if not camHeading then
        local turn = 0.0
        if Input.IsKeyDown(0x51) then turn = NOCLIP_TURN_DEG_PER_SEC * dtClamped
        elseif Input.IsKeyDown(0x44) then turn = -NOCLIP_TURN_DEG_PER_SEC * dtClamped end

        if turn ~= 0.0 then
            local heading = isCar and GetCarHeading(ent) or GetCharHeading(ent)
            if type(heading) == "number" then
                local newHeading = (heading + turn) % 360.0
                if newHeading < 0.0 then newHeading = newHeading + 360.0 end
                if isCar then
                    SetCarHeading(ent, newHeading)
                else
                    SetCharHeading(ent, newHeading)
                end
            end
        end
    end

    local nx, ny, nz = x, y, z
    local moved = false
    if moveX ~= 0.0 or moveY ~= 0.0 then
        moved = true
        if isCar then
            local ox, oy = GetOffsetFromCarInWorldCoords(ent, moveX, moveY, 0.0)
            if type(ox) == "number" then nx, ny = ox, oy end
        else
            local ox, oy = GetOffsetFromCharInWorldCoords(ent, moveX, moveY, 0.0)
            nx, ny = ox, oy
        end
    end

    if moveZ ~= 0.0 then
        moved = true
        nz = nz + moveZ
    end

    if moved then

        if isCar then
            SetCarCoordinatesNoOffset(ent, nx, ny, nz)
        else
            SetCharCoordinatesNoOffset(ent, nx, ny, nz)
        end
    end
end

Thread.Create(function()
    while true do
        handleInput()
        drawMenu()

        applyPersistentToggles()
        handleNoclip()
        if handleAmmoType then handleAmmoType() end

        if handleObjectSpawnPolling then handleObjectSpawnPolling() end
        if handleModelSpawnPolling then handleModelSpawnPolling() end
        if handlePedSpawnPolling then handlePedSpawnPolling() end
        Thread.Wait(0)
    end
end)

function onUnload()
    if TrainerState.menuOpen then Input.SetMenuOpen(false) end

    if Input.SetMouseCapture then Input.SetMouseCapture(false) end

    if clearAmmoProjectiles then clearAmmoProjectiles() end
    if TrainerState.noclip then
        TrainerState.noclip = false
        handleNoclip()
    end
    local ped = getPlayerPed()
    if ped then

        local car = GetCarCharIsUsing(ped)
        if car == 0 then car = nil end

        SetCharInvincible(ped, false)
        SetCharMoveAnimSpeedMultiplier(ped, 1.0)
        SetCharCanBeKnockedOffBike(ped, true)
        SetCharCantBeDraggedOut(ped, false)
        SetCharWillFlyThroughWindscreen(ped, true)
        SetPedIsDrunk(ped, false)
        SetCharVisible(ped, true)
        FreezeCharPosition(ped, false)
        TrainerState.frozen = false

        if car then
            SetCarVisible(car, true)
            FreezeCarPosition(car, false)
            LockCarDoors(car, 0)
        end
    end
    TrainerState.vehicleFrozen = false
    TrainerState.vehicleDoorsLocked = false
    TrainerState.cruiseControl = false

    SetPedDensityMultiplier(1.0)
    SetParkedCarDensityMultiplier(1.0)
    SetRandomCarDensityMultiplier(1.0)
    DisplayHud(true)
    DisplayRadar(true)
    TrainerState.noPeds = false
    TrainerState.noCars = false
    TrainerState.hideHud = false

    local pid = GetPlayerId()
    if pid then
        SetEveryoneIgnorePlayer(pid, false)
        SetPoliceIgnorePlayer(pid, false)
        SetPlayerInvisibleToAi(false)
        NetworkSetTalkerProximity(40.0)
    end

    if TrainerState.netSpectateActive then
        SetInSpectatorMode(0)
        TrainerState.netSpectateActive = false
    end
    if TrainerState.netSyncWeatherTime then
        SetSyncWeatherAndGameTime(0)
        TrainerState.netSyncWeatherTime = false
    end
end

Log.Print("ProTrainer-IV : mod menu loaded (F4)")
