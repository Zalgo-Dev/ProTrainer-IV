local OBJECT_SPAWN_SETTLE_TICKS = 10

function requestSpawnSelectedObject()
    TrainerState.spawningObjectHash = GetHashKey(TrainerState.allObjectsList[TrainerState.selectedObjectIndex])
    if IsModelInCdimage(TrainerState.spawningObjectHash) then
        RequestModel(TrainerState.spawningObjectHash)
        TrainerState.spawningObjectName = TrainerState.allObjectsList[TrainerState.selectedObjectIndex]
        TrainerState.spawnObjectRequested = true
        TrainerState.objectSpawnRequestTicks = 0
        TrainerState.objectSpawnSettleTicksLeft = nil
    end
end

function handleObjectSpawnPolling()
    if not TrainerState.spawnObjectRequested then return end

    if HasModelLoaded(TrainerState.spawningObjectHash) then
        if TrainerState.objectSpawnSettleTicksLeft == nil then
            TrainerState.objectSpawnSettleTicksLeft = OBJECT_SPAWN_SETTLE_TICKS
        end
        if TrainerState.objectSpawnSettleTicksLeft > 0 then
            TrainerState.objectSpawnSettleTicksLeft = TrainerState.objectSpawnSettleTicksLeft - 1
            return
        end

        local ped = getPlayerPed()
        if ped then
            local x, y, z = GetOffsetFromCharInWorldCoords(ped, 0.0, 5.0, 0.0)

            local found, groundZ = GetGroundZFor3dCoord(x, y, z)
            if found and found ~= 0 and type(groundZ) == "number" and groundZ ~= 0.0 then z = groundZ end

            local obj = CreateObject(TrainerState.spawningObjectHash, x, y, z, true)
            if obj and obj ~= 0 then
                SetObjectCollision(obj, true)
                SetObjectDynamic(obj, true)
                table.insert(TrainerState.spawnedObjects, { handle = obj, name = TrainerState.spawningObjectName, pitch = 0.0, roll = 0.0, yaw = 0.0 })
                TrainerState.activeSpawnedObjectIndex = #TrainerState.spawnedObjects
            end
        end
        MarkModelAsNoLongerNeeded(TrainerState.spawningObjectHash)
        TrainerState.spawnObjectRequested = false
        TrainerState.objectSpawnSettleTicksLeft = nil
    else
        TrainerState.objectSpawnRequestTicks = TrainerState.objectSpawnRequestTicks + 1
        if TrainerState.objectSpawnRequestTicks > 100 then
            MarkModelAsNoLongerNeeded(TrainerState.spawningObjectHash)
            TrainerState.spawnObjectRequested = false
            TrainerState.objectSpawnSettleTicksLeft = nil
        else
            RequestModel(TrainerState.spawningObjectHash)
        end
    end
end

local function axisItem(label, index)
    local function obj()
        return TrainerState.spawnedObjects[TrainerState.activeSpawnedObjectIndex]
    end
    local function move(delta)
        local d = obj()
        if not d then return end
        local x, y, z = GetObjectCoordinates(d.handle)
        if type(x) ~= "number" then return end
        local c = { x, y, z }
        c[index] = c[index] + delta
        SetObjectCoordinates(d.handle, c[1], c[2], c[3])
    end
    return {
        name = label,
        rightText = function()
            local d = obj()
            if not d then return "< - >" end
            local x, y, z = GetObjectCoordinates(d.handle)
            if type(x) ~= "number" then return "< - >" end
            return string.format("< %.2f >", ({ x, y, z })[index])
        end,
        onLeft = function() move(-0.5) end,
        onRight = function() move(0.5) end,
    }
end

local function rotItem(label, key)
    local function obj()
        return TrainerState.spawnedObjects[TrainerState.activeSpawnedObjectIndex]
    end
    local function turn(delta)
        local d = obj()
        if not d then return end
        d[key] = (d[key] + delta) % 360.0
        SetObjectRotation(d.handle, d.pitch, d.roll, d.yaw)
    end
    return {
        name = label,
        rightText = function()
            local d = obj()
            if not d then return "< - >" end
            return string.format("< %.1f >", d[key])
        end,
        onLeft = function() turn(-5.0) end,
        onRight = function() turn(5.0) end,
    }
end

manageObjectMenu = {
    title = "MANAGE OBJECT",
    items = {
        {
            name = "Object",
            rightText = function()
                local n = #TrainerState.spawnedObjects
                if n == 0 then return "< - >" end
                if TrainerState.activeSpawnedObjectIndex > n then
                    TrainerState.activeSpawnedObjectIndex = n
                end
                local d = TrainerState.spawnedObjects[TrainerState.activeSpawnedObjectIndex]
                return "< " .. d.name .. " " .. TrainerState.activeSpawnedObjectIndex .. "/" .. n .. " >"
            end,
            onLeft = function()
                local n = #TrainerState.spawnedObjects
                if n == 0 then return end
                TrainerState.activeSpawnedObjectIndex = ((TrainerState.activeSpawnedObjectIndex - 2) % n) + 1
            end,
            onRight = function()
                local n = #TrainerState.spawnedObjects
                if n == 0 then return end
                TrainerState.activeSpawnedObjectIndex = (TrainerState.activeSpawnedObjectIndex % n) + 1
            end,
        },
        axisItem("Position X", 1),
        axisItem("Position Y", 2),
        axisItem("Position Z", 3),
        rotItem("Pitch", "pitch"),
        rotItem("Roll", "roll"),
        rotItem("Yaw", "yaw"),
        { name = "Teleport to Object", action = function()
            local ped = getPlayerPed()
            local d = TrainerState.spawnedObjects[TrainerState.activeSpawnedObjectIndex]
            if not ped or not d then return end
            local x, y, z = GetObjectCoordinates(d.handle)
            if type(x) == "number" then SetCharCoordinates(ped, x, y, z + 1.0) end
        end },
        { name = "Delete Object", action = function()
            local d = TrainerState.spawnedObjects[TrainerState.activeSpawnedObjectIndex]
            if not d then return end

            DeleteObject(d.handle)
            table.remove(TrainerState.spawnedObjects, TrainerState.activeSpawnedObjectIndex)
            if TrainerState.activeSpawnedObjectIndex > #TrainerState.spawnedObjects then
                TrainerState.activeSpawnedObjectIndex = #TrainerState.spawnedObjects
            end
            if TrainerState.activeSpawnedObjectIndex < 1 then TrainerState.activeSpawnedObjectIndex = 1 end
        end },
    },
}

objectMenu = {
    title = "OBJECT",
    items = {
        { name = "Manage Spawned Objects", subMenu = manageObjectMenu },
    },
}
