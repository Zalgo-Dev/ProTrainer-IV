local SPAWN_SETTLE_TICKS = 10

function findExtraGroup(modelName, extraId)
    local groups = modelName and TrainerState.vehicleExtraGroups[modelName]
    if not groups then return nil end
    for _, group in ipairs(groups) do
        for _, e in ipairs(group.extras) do
            if e == extraId then return group end
        end
    end
    return nil
end

function applyExtraGroupDefaults(car, modelName)
    local groups = modelName and TrainerState.vehicleExtraGroups[modelName]
    if not groups then return end
    for _, group in ipairs(groups) do
        for i, extraId in ipairs(group.extras) do
            TurnOffVehicleExtra(car, extraId, i ~= 1)
        end
    end
end

local SPAWN_LOAD_TIMEOUT_TICKS = 600

local function spawnFailed(modelName, why)
    local msg = "spawn " .. tostring(modelName) .. " impossible : " .. why
    Log.Print("[vehicle] " .. msg)
    Console.Print("[ProTrainer-IV] " .. msg)
end

function requestSpawnSelectedVehicle(modelName)
    Thread.Create(function()
        local model = GetHashKey(modelName)

        if not IsModelInCdimage(model) then
            spawnFailed(modelName, "modele absent des archives du jeu (EFLC ou mod non installe)")
            return
        end

        local ped = getPlayerPed()
        if not ped then return end

        local x, y, z = GetOffsetFromCharInWorldCoords(ped, 0.0, 5.0, 0.0)
        local heading = GetCharHeading(ped)

        RequestModel(model)

        local waited = 0
        while not HasModelLoaded(model) do
            waited = waited + 1
            if waited > SPAWN_LOAD_TIMEOUT_TICKS then
                spawnFailed(modelName, "streaming du modele jamais termine apres " ..
                            SPAWN_LOAD_TIMEOUT_TICKS .. " ticks")
                MarkModelAsNoLongerNeeded(model)
                return
            end
            Thread.Wait(0)
        end

        for _ = 1, SPAWN_SETTLE_TICKS do
            Thread.Wait(0)
        end

        local car = CreateCar(model, x, y, z, true)
        if not car or car == 0 then
            spawnFailed(modelName, "CreateCar n'a rien rendu (voir LuaModLoader.log " ..
                        "pour un eventuel plantage SEH du natif)")
        end
        if car and car ~= 0 then
            TrainerState.lastSpawnedVehicleModel = modelName
            applyExtraGroupDefaults(car, modelName)
            SetCarHeading(car, heading)
            SetCarOnGroundProperly(car)
            SetVehicleDirtLevel(car, 0.0)
            WashVehicleTextures(car, 255)
            WarpCharIntoCar(ped, car)

            MarkCarAsNoLongerNeeded(car)
        end

        MarkModelAsNoLongerNeeded(model)
    end)
end

function requestDeleteCurrentVehicle()
    local ped = getPlayerPed()
    if not ped then return end
    local car = GetCarCharIsUsing(ped)
    if not car or car == 0 then return end

    MarkCarAsNoLongerNeeded(car)
    DeleteCar(car)
end

extrasMenu = {
    title = "VEHICLE EXTRAS",
    items = {}
}

for i = 1, 9 do
    local function carExtra()
        local ped = getPlayerPed()
        if not ped then return nil end
        local car = GetCarCharIsUsing(ped)
        if not car or car == 0 then return nil end
        return car
    end

    table.insert(extrasMenu.items, {
        name = function()
            local group = findExtraGroup(TrainerState.lastSpawnedVehicleModel, i)
            return (group and ("[" .. group.name .. "] ") or "") .. "Extra " .. i
        end,

        rightText = function()
            local car = carExtra()
            if not car then return "N/A" end
            local on = IsVehicleExtraTurnedOn(car, i)
            if on == nil then return "N/A" end
            return on and "ON" or "OFF"
        end,
        rightColor = function()
            local car = carExtra()
            if not car then return nil end
            local on = IsVehicleExtraTurnedOn(car, i)
            if on == nil then return nil end
            return on and COLOR_ON or COLOR_OFF
        end,
        action = function()
            local car = carExtra()
            if not car then return end
            local on = IsVehicleExtraTurnedOn(car, i)
            if on == nil then return end

            local group = findExtraGroup(TrainerState.lastSpawnedVehicleModel, i)
            if group and not on then

                for _, otherId in ipairs(group.extras) do
                    if otherId ~= i then TurnOffVehicleExtra(car, otherId, true) end
                end
            end
            TurnOffVehicleExtra(car, i, on)
        end,
    })
end

function requestLoadSavedVehicle(slot)
    Thread.Create(function()
        local model = slot.modelHash
        if not IsModelInCdimage(model) then return end

        RequestModel(model)
        while not HasModelLoaded(model) do
            Thread.Wait(0)
        end
        for _ = 1, SPAWN_SETTLE_TICKS do
            Thread.Wait(0)
        end

        local car = CreateCar(model, slot.x, slot.y, slot.z, true)
        if car and car ~= 0 then
            SetCarHeading(car, slot.heading)
            SetCarOnGroundProperly(car)
            ChangeCarColour(car, slot.c1, slot.c2)
            SetCarLivery(car, slot.livery)
            local ped = getPlayerPed()
            if ped then WarpCharIntoCar(ped, car) end
            MarkCarAsNoLongerNeeded(car)
        end
        MarkModelAsNoLongerNeeded(model)
    end)
end

savedVehiclesMenu = {
    title = "SAVED VEHICLES",
    items = {
        {
            name = "Slot",
            rightText = function()
                local count = #TrainerState.savedVehicles
                if count == 0 then return "< - >" end
                if TrainerState.savedVehicleIndex > count then
                    TrainerState.savedVehicleIndex = count
                end
                return "< " .. TrainerState.savedVehicleIndex .. "/" .. count .. " >"
            end,
            onLeft = function()
                local n = #TrainerState.savedVehicles
                if n == 0 then return end
                TrainerState.savedVehicleIndex = ((TrainerState.savedVehicleIndex - 2) % n) + 1
            end,
            onRight = function()
                local n = #TrainerState.savedVehicles
                if n == 0 then return end
                TrainerState.savedVehicleIndex = (TrainerState.savedVehicleIndex % n) + 1
            end,
        },
        {
            name = "Save Current Vehicle",
            action = function()
                local ped = getPlayerPed()
                if not ped then return end
                local car = GetCarCharIsUsing(ped)
                if not car or car == 0 then return end

                local model = GetCarModel(car)
                local x, y, z = GetCarCoordinates(car)
                local heading = GetCarHeading(car)
                local c1, c2 = GetCarColours(car)
                local livery = GetCarLivery(car)
                if type(model) ~= "number" or type(x) ~= "number" then return end

                table.insert(TrainerState.savedVehicles, {
                    modelHash = model,
                    c1 = type(c1) == "number" and c1 or 0,
                    c2 = type(c2) == "number" and c2 or 0,
                    livery = type(livery) == "number" and livery or 0,
                    x = x, y = y, z = z,
                    heading = type(heading) == "number" and heading or 0.0,
                })
                TrainerState.savedVehicleIndex = #TrainerState.savedVehicles
                persistSavedVehicles()
            end,
        },
        {
            name = "Load Selected Slot",
            action = function()
                local slot = TrainerState.savedVehicles[TrainerState.savedVehicleIndex]
                if slot then requestLoadSavedVehicle(slot) end
            end,
        },
        {
            name = "Delete Selected Slot",
            action = function()
                if #TrainerState.savedVehicles == 0 then return end
                table.remove(TrainerState.savedVehicles, TrainerState.savedVehicleIndex)
                if TrainerState.savedVehicleIndex > #TrainerState.savedVehicles then
                    TrainerState.savedVehicleIndex = #TrainerState.savedVehicles
                end
                if TrainerState.savedVehicleIndex < 1 then TrainerState.savedVehicleIndex = 1 end
                persistSavedVehicles()
            end,
        },
    },
}

local function currentCar()
    local ped = getPlayerPed()
    if not ped then return nil end
    local car = GetCarCharIsUsing(ped)
    if not car or car == 0 then return nil end
    return car
end

local function onCar(fn)
    return function()
        local car = currentCar()
        if car then fn(car) end
    end
end

local COLOUR_VALUES = {}
for i = 0, 133 do COLOUR_VALUES[i + 1] = i end
local LIVERY_VALUES = { 0, 1, 2, 3 }
local DIRT_VALUES = {}
for i = 0, 15 do DIRT_VALUES[i + 1] = i end

local function applyColours()
    local car = currentCar()
    if car then
        ChangeCarColour(car,
            COLOUR_VALUES[TrainerState.primaryColourIndex],
            COLOUR_VALUES[TrainerState.secondaryColourIndex])
    end
end

local function applyExtraColours()
    local car = currentCar()
    if car then
        SetExtraCarColours(car,
            COLOUR_VALUES[TrainerState.extraColourAIndex],
            COLOUR_VALUES[TrainerState.extraColourBIndex])
    end
end

vehicleAppearanceMenu = {
    title = "APPEARANCE",
    items = {
        { name = "Vehicle Extras", subMenu = extrasMenu },
        selector({
            name = "Primary Colour", values = COLOUR_VALUES,
            state = TrainerState, key = "primaryColourIndex",
            onApply = applyColours, applyOnChange = true,
        }),
        selector({
            name = "Secondary Colour", values = COLOUR_VALUES,
            state = TrainerState, key = "secondaryColourIndex",
            onApply = applyColours, applyOnChange = true,
        }),

        selector({
            name = "Extra Colour A", values = COLOUR_VALUES,
            state = TrainerState, key = "extraColourAIndex",
            onApply = applyExtraColours, applyOnChange = true,
        }),
        selector({
            name = "Extra Colour B", values = COLOUR_VALUES,
            state = TrainerState, key = "extraColourBIndex",
            onApply = applyExtraColours, applyOnChange = true,
        }),
        selector({
            name = "Livery", values = LIVERY_VALUES,
            state = TrainerState, key = "liveryIndex",
            onApply = function(v)
                local car = currentCar()
                if car then SetCarLivery(car, v) end
            end,
            applyOnChange = true,
        }),
        selector({
            name = "Dirt Level", values = DIRT_VALUES,
            state = TrainerState, key = "dirtIndex",
            onApply = function(v)
                local car = currentCar()
                if car then SetVehicleDirtLevel(car, v * 1.0) end
            end,
            applyOnChange = true,
        }),
        { name = "Random Colours", action = onCar(function(car)
            TrainerState.primaryColourIndex = math.random(1, #COLOUR_VALUES)
            TrainerState.secondaryColourIndex = math.random(1, #COLOUR_VALUES)
            applyColours()
        end) },
        { name = "Clean Vehicle", action = onCar(function(car)
            TrainerState.dirtIndex = 1
            SetVehicleDirtLevel(car, 0.0)
            WashVehicleTextures(car, 255)
        end) },
    },
}

vehicleMenu = {
    title = "VEHICLE",
    items = {
        { name = "Appearance", subMenu = vehicleAppearanceMenu },
        { name = "Saved Vehicles", subMenu = savedVehiclesMenu },
        stateToggle("God Mode (Vehicle)", "vehicleGodMode"),
        stateToggle("Invisibility (Vehicle)", "invisibleCar"),
        stateToggle("Freeze Vehicle", "vehicleFrozen"),

        toggle("Engine",
            function() return TrainerState.engineOn end,
            function(v)
                TrainerState.engineOn = v
                local car = currentCar()
                if car then SetCarEngineOn(car, v, true) end
            end),
        toggle("Lock Doors",
            function() return TrainerState.vehicleDoorsLocked end,
            function(v)
                TrainerState.vehicleDoorsLocked = v
                local car = currentCar()

                if car then LockCarDoors(car, v and 1 or 0) end
            end),
        toggle("Cruise Control",
            function() return TrainerState.cruiseControl end,
            function(v)
                TrainerState.cruiseControl = v
                if v then
                    local car = currentCar()
                    if car then
                        local speed = GetCarSpeed(car)
                        TrainerState.cruiseControlSpeed =
                            type(speed) == "number" and speed or 20.0
                    end
                end
            end),
        { name = "Fix Vehicle", action = onCar(function(car)
            FixCar(car)
            TrainerState.dirtIndex = 1
            WashVehicleTextures(car, 255)
        end) },

        { name = "Flip Vehicle", action = onCar(function(car)
            SetCarOnGroundProperly(car)
        end) },
        { name = "Open All Doors", action = onCar(function(car)
            for i = 0, 5 do ControlCarDoor(car, i, 0, 1.0) end
        end) },
        { name = "Close All Doors", action = onCar(function(car)
            for i = 0, 5 do ControlCarDoor(car, i, 0, 0.0) end
        end) },

        { name = "Speed Boost", action = onCar(function(car)
            local speed = GetCarSpeed(car)
            SetCarForwardSpeed(car, (type(speed) == "number" and speed or 0.0) + 25.0)
        end) },
        { name = "Vehicle Jump", action = onCar(function(car)
            ApplyForceToCar(car, 3, 0.0, 0.0, 15.0, 0.0, 0.0, 0.0, 0, 1, 1, 1)
        end) },
        { name = "Steal Nearest Vehicle", action = function()
            local ped = getPlayerPed()
            if not ped then return end
            local x, y, z = GetCharCoordinates(ped)
            if type(x) ~= "number" then return end

            local car = GetClosestCar(x, y, z, 30.0, 0, 70)
            if car and car ~= 0 then
                if IsCarUpsidedown(car) then SetCarOnGroundProperly(car) end

                WarpCharIntoCar(ped, car)
            end
        end },
        { name = "Delete Vehicle", action = function() requestDeleteCurrentVehicle() end },
        { name = "Explode Vehicle", action = onCar(function(car)
            ExplodeCar(car, true, false)
        end) },
    },
}
