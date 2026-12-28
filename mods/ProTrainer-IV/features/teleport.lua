local function getBlipCoords(blip)
    local x, y, z = GetBlipCoords(blip)
    if type(x) ~= "number" then return nil end
    if x == 0.0 and y == 0.0 and z == 0.0 then return nil end
    return x, y, z
end

local function playerVehicle(ped)
    local car = GetCarCharIsUsing(ped)
    if not car or car == 0 then return nil end
    return car
end

local function placeEntity(ped, car, x, y, z)
    if car then
        SetCarCoordinatesNoOffset(car, x, y, z)
    else
        SetCharCoordinatesNoOffset(ped, x, y, z)
    end
end

local PROBE_FROM_Z = 1000.0

local DROP_ALTITUDE = 250.0

local CAR_NODE_MAX_DIST = 50.0

local function streamAt(x, y)
    RequestCollisionAtPosn(x, y, 0.0)
    LoadAllObjectsNow()
end

local function probeGroundZ(x, y)
    local ok, gz = GetGroundZFor3dCoord(x, y, PROBE_FROM_Z)
    if ok and ok ~= 0 and type(gz) == "number" and gz ~= 0.0 then return gz end
    return nil
end

local function teleportToGround(ped, x, y, z)
    Thread.Create(function()
        local car = playerVehicle(ped)

        if z and z ~= 0.0 then
            streamAt(x, y)
            placeEntity(ped, car, x, y, z)
            return
        end

        streamAt(x, y)
        local groundZ = probeGroundZ(x, y)

        local ox, oy, oz = GetCharCoordinates(ped)
        if not groundZ then
            placeEntity(ped, car, x, y, DROP_ALTITUDE)
            streamAt(x, y)
            Thread.Wait(0)
            groundZ = probeGroundZ(x, y)
        end

        if not groundZ then

            placeEntity(ped, car, ox, oy, oz)
            Console.Print("[ProTrainer-IV] sol introuvable en (" ..
                string.format("%.1f, %.1f", x, y) .. ") -- teleport annule")
            return
        end

        local tx, ty, tz = x, y, groundZ + 1.0
        if car then

            local found, nx, ny, nz = GetClosestCarNode(x, y, groundZ)
            if found and found ~= 0 and type(nx) == "number" then

                local d = math.sqrt((nx - x) ^ 2 + (ny - y) ^ 2)
                if d <= CAR_NODE_MAX_DIST then
                    tx, ty, tz = nx, ny, nz + 1.0
                end
            end
        end

        placeEntity(ped, car, tx, ty, tz)
    end)
end

savedLocationsMenu = {
    title = "SAVED LOCATIONS",
    items = {
        {
            name = "Slot",
            rightText = function()
                local count = #TrainerState.savedLocations
                if count == 0 then return "< - >" end
                if TrainerState.savedLocationIndex > count then
                    TrainerState.savedLocationIndex = count
                end
                return "< " .. TrainerState.savedLocations[TrainerState.savedLocationIndex].name .. " >"
            end,
            onLeft = function()
                local n = #TrainerState.savedLocations
                if n == 0 then return end
                TrainerState.savedLocationIndex = ((TrainerState.savedLocationIndex - 2) % n) + 1
            end,
            onRight = function()
                local n = #TrainerState.savedLocations
                if n == 0 then return end
                TrainerState.savedLocationIndex = (TrainerState.savedLocationIndex % n) + 1
            end,
        },
        { name = "Teleport to Slot", action = function()
            local ped = getPlayerPed()
            local loc = TrainerState.savedLocations[TrainerState.savedLocationIndex]
            if not ped or not loc then return end
            teleportToGround(ped, loc.x, loc.y, loc.z)
        end },
        { name = "Save Current Location", action = function()
            local ped = getPlayerPed()
            if not ped then return end
            local x, y, z = GetCharCoordinates(ped)
            if type(x) ~= "number" then return end
            table.insert(TrainerState.savedLocations, {
                name = "Location " .. (#TrainerState.savedLocations + 1),
                x = x, y = y, z = z,
            })
            TrainerState.savedLocationIndex = #TrainerState.savedLocations
            persistSavedLocations()
        end },
        { name = "Delete Selected Slot", action = function()
            if #TrainerState.savedLocations == 0 then return end
            table.remove(TrainerState.savedLocations, TrainerState.savedLocationIndex)
            if TrainerState.savedLocationIndex > #TrainerState.savedLocations then
                TrainerState.savedLocationIndex = #TrainerState.savedLocations
            end
            if TrainerState.savedLocationIndex < 1 then TrainerState.savedLocationIndex = 1 end
            persistSavedLocations()
        end },
    },
}

teleportMenu = {
    title = "TELEPORT",
    items = {
        { name = "Saved Locations", subMenu = savedLocationsMenu },
        { name = "Teleport to Waypoint", action = function()
            local ped = getPlayerPed()
            if not ped then return end
            local blip = GetFirstBlipInfoId(8)
            if not blip or blip == 0 then
                Console.Print("[ProTrainer-IV] aucun waypoint place sur la carte")
                return
            end
            local x, y, z = getBlipCoords(blip)
            if not x then
                Console.Print("[ProTrainer-IV] le waypoint ne porte aucune coordonnee " ..
                    "-- abandon plutot que de teleporter au hasard")
                return
            end
            teleportToGround(ped, x, y, z)
        end },
        { name = "Teleport Forward (20m)", action = function()
            local ped = getPlayerPed()
            if not ped then return end
            local x, y, z = GetOffsetFromCharInWorldCoords(ped, 0.0, 20.0, 0.0)
            if type(x) == "number" then SetCharCoordinates(ped, x, y, z) end
        end },
    },
}
