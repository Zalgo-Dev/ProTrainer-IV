PED_MODEL_LIST = {}
for _, entry in ipairs(TrainerState.modelList) do
    if entry.name ~= "PLAYER" then PED_MODEL_LIST[#PED_MODEL_LIST + 1] = entry end
end

local PED_SPAWN_SETTLE_TICKS = 10

local PED_TYPE = 6

function requestSpawnSelectedPed()
    local entry = PED_MODEL_LIST[TrainerState.pedSpawnIndex]
    TrainerState.spawningPedHash = entry.hash or GetHashKey(entry.name)
    if IsModelInCdimage(TrainerState.spawningPedHash) then
        RequestModel(TrainerState.spawningPedHash)
        TrainerState.spawningPedName = entry.name
        TrainerState.spawnPedRequested = true
        TrainerState.pedSpawnRequestTicks = 0
        TrainerState.pedSpawnSettleTicksLeft = nil
    end
end

function handlePedSpawnPolling()
    if not TrainerState.spawnPedRequested then return end

    if HasModelLoaded(TrainerState.spawningPedHash) then
        if TrainerState.pedSpawnSettleTicksLeft == nil then
            TrainerState.pedSpawnSettleTicksLeft = PED_SPAWN_SETTLE_TICKS
        end
        if TrainerState.pedSpawnSettleTicksLeft > 0 then
            TrainerState.pedSpawnSettleTicksLeft = TrainerState.pedSpawnSettleTicksLeft - 1
            return
        end

        local ped = getPlayerPed()
        if ped then
            local x, y, z = GetOffsetFromCharInWorldCoords(ped, 0.0, 3.0, 0.0)

            local found, groundZ = GetGroundZFor3dCoord(x, y, z)
            if found and found ~= 0 and type(groundZ) == "number" and groundZ ~= 0.0 then z = groundZ end
            local newPed = CreateChar(PED_TYPE, TrainerState.spawningPedHash, x, y, z, true)
            if newPed and newPed ~= 0 then
                table.insert(TrainerState.spawnedPeds, { handle = newPed, name = TrainerState.spawningPedName })
                TrainerState.activeSpawnedPedIndex = #TrainerState.spawnedPeds
            end
        end
        MarkModelAsNoLongerNeeded(TrainerState.spawningPedHash)
        TrainerState.spawnPedRequested = false
        TrainerState.pedSpawnSettleTicksLeft = nil
    else
        TrainerState.pedSpawnRequestTicks = TrainerState.pedSpawnRequestTicks + 1
        if TrainerState.pedSpawnRequestTicks > 100 then
            MarkModelAsNoLongerNeeded(TrainerState.spawningPedHash)
            TrainerState.spawnPedRequested = false
            TrainerState.pedSpawnSettleTicksLeft = nil
        else
            RequestModel(TrainerState.spawningPedHash)
        end
    end
end

managePedMenu = {
    title = "MANAGE PED",
    items = {
        {
            name = "Ped",
            rightText = function()
                local n = #TrainerState.spawnedPeds
                if n == 0 then return "< - >" end
                if TrainerState.activeSpawnedPedIndex > n then
                    TrainerState.activeSpawnedPedIndex = n
                end
                local d = TrainerState.spawnedPeds[TrainerState.activeSpawnedPedIndex]
                return "< " .. d.name .. " " .. TrainerState.activeSpawnedPedIndex .. "/" .. n .. " >"
            end,
            onLeft = function()
                local n = #TrainerState.spawnedPeds
                if n == 0 then return end
                TrainerState.activeSpawnedPedIndex = ((TrainerState.activeSpawnedPedIndex - 2) % n) + 1
            end,
            onRight = function()
                local n = #TrainerState.spawnedPeds
                if n == 0 then return end
                TrainerState.activeSpawnedPedIndex = (TrainerState.activeSpawnedPedIndex % n) + 1
            end,
        },
        { name = "Teleport to Ped", action = function()
            local ped = getPlayerPed()
            local d = TrainerState.spawnedPeds[TrainerState.activeSpawnedPedIndex]
            if not ped or not d then return end
            local x, y, z = GetCharCoordinates(d.handle)
            if type(x) == "number" then SetCharCoordinates(ped, x, y, z + 1.0) end
        end },
        { name = "Kill Ped", action = function()
            local d = TrainerState.spawnedPeds[TrainerState.activeSpawnedPedIndex]
            if d then SetCharHealth(d.handle, 0) end
        end },
        { name = "Set Ped on Fire", action = function()
            local d = TrainerState.spawnedPeds[TrainerState.activeSpawnedPedIndex]
            if d then StartCharFire(d.handle) end
        end },
        { name = "Explode Ped", action = function()
            local d = TrainerState.spawnedPeds[TrainerState.activeSpawnedPedIndex]
            if not d then return end
            local x, y, z = GetCharCoordinates(d.handle)
            if type(x) == "number" then AddExplosion(x, y, z, 7, 10.0, true, false, 0.0) end
        end },
        { name = "Delete Ped", action = function()
            local d = TrainerState.spawnedPeds[TrainerState.activeSpawnedPedIndex]
            if not d then return end

            DeleteChar(d.handle)
            table.remove(TrainerState.spawnedPeds, TrainerState.activeSpawnedPedIndex)
            if TrainerState.activeSpawnedPedIndex > #TrainerState.spawnedPeds then
                TrainerState.activeSpawnedPedIndex = #TrainerState.spawnedPeds
            end
            if TrainerState.activeSpawnedPedIndex < 1 then TrainerState.activeSpawnedPedIndex = 1 end
        end },
    },
}

pedMenu = {
    title = "PED",
    items = {
        { name = "Manage Spawned Peds", subMenu = managePedMenu },
        { name = "Kill Nearby Peds", action = function()
            local ped = getPlayerPed()
            if not ped then return end
            local x, y, z = GetCharCoordinates(ped)
            if type(x) ~= "number" then return end

            local done = { [ped] = true }
            for _ = 1, 15 do
                local found, target = GetClosestChar(x, y, z, 40.0, 0, 4)
                if not found then break end
                if type(target) ~= "number" or target == 0 then break end
                if not done[target] then
                    done[target] = true
                    SetCharHealth(target, 0)
                end
            end
        end },
    },
}
