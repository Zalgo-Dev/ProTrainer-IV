local modelAvailableCache = {}
local function isModelAvailable(name)
    if modelAvailableCache[name] ~= nil then return modelAvailableCache[name] end

    local available = IsModelInCdimage(GetHashKey(name)) == true
    modelAvailableCache[name] = available
    return available
end

local function buildVehicleCategoryMenu(categoryName, names)
    local menu = { title = categoryName, items = {} }
    for _, modelName in ipairs(names) do
        table.insert(menu.items, {
            name = modelName,
            action = function() requestSpawnSelectedVehicle(modelName) end,
        })
    end
    return menu
end

vehicleSpawnerCategoriesMenu = { title = "SPAWN VEHICLE", items = {} }
for _, group in ipairs(VEHICLE_CATALOG) do
    local names = {}
    for _, v in ipairs(group.vehicles) do
        if isModelAvailable(v.name) then names[#names + 1] = v.name end
    end
    if #names > 0 then
        table.insert(vehicleSpawnerCategoriesMenu.items,
            { name = group.category, subMenu = buildVehicleCategoryMenu(group.category, names) })
    end
end

local GRID_LOAD_TIMEOUT_TICKS = 600

local function spawnEpisodeGrid(names)
    Thread.Create(function()
        local ped = getPlayerPed()
        if not ped then return end
        local x, y, z = GetCharCoordinates(ped)
        if type(x) ~= "number" then return end
        local heading = GetCharHeading(ped) or 0.0
        local placed = 0
        for i, modelName in ipairs(names) do
            local model = GetHashKey(modelName)
            RequestModel(model)
            local waited = 0
            while not HasModelLoaded(model) and waited < GRID_LOAD_TIMEOUT_TICKS do
                waited = waited + 1
                Thread.Wait(0)
            end
            if HasModelLoaded(model) then
                local col, row = (i - 1) % 6, math.floor((i - 1) / 6)
                local car = CreateCar(model, x - 17.5 + col * 7.0, y + 12.0 + row * 12.0, z + 1.0, true)
                if car and car ~= 0 then
                    SetCarHeading(car, heading)
                    placed = placed + 1
                end
                MarkModelAsNoLongerNeeded(model)
            end
            Thread.Wait(0)
        end
        Console.Print("[ProTrainer-IV] " .. placed .. " / " .. #names .. " vehicules poses")
    end)
end

local function buildEpisodeMenu(group)
    local names = {}
    for _, modelName in ipairs(group.vehicles) do
        if isModelAvailable(modelName) then names[#names + 1] = modelName end
    end
    if #names == 0 then return nil end
    local menu = buildVehicleCategoryMenu(group.category, names)
    table.insert(menu.items, 1, {
        name = "Spawn all (" .. #names .. ", grid for a photo)",
        action = function() spawnEpisodeGrid(names) end,
    })
    return menu
end

for i = #EPISODE_VEHICLES, 1, -1 do
    local menu = buildEpisodeMenu(EPISODE_VEHICLES[i])
    if menu then
        table.insert(vehicleSpawnerCategoriesMenu.items, 1,
            { name = EPISODE_VEHICLES[i].category, subMenu = menu })
    end
end

pedSpawnerMenu = {
    title = "SPAWN PED",
    items = {
        selector({
            name = "Model",
            values = PED_MODEL_LIST,
            state = TrainerState, key = "pedSpawnIndex",
            format = function(e) return e.name end,
            onApply = function() requestSpawnSelectedPed() end,
        }),
        selector({
            name = "Skip 10",
            values = PED_MODEL_LIST, step = 10,
            state = TrainerState, key = "pedSpawnIndex",
            format = function(e) return e.name end,
        }),
        { name = "Spawn", action = function() requestSpawnSelectedPed() end },
    },
}

objectSpawnerMenu = {
    title = "SPAWN OBJECT",
    items = {
        selector({
            name = "Object",
            values = TrainerState.allObjectsList,
            state = TrainerState, key = "selectedObjectIndex",
            onApply = function() requestSpawnSelectedObject() end,
        }),
        selector({
            name = "Skip 100",
            values = TrainerState.allObjectsList, step = 100,
            state = TrainerState, key = "selectedObjectIndex",
        }),
        selector({
            name = "Skip 1000",
            values = TrainerState.allObjectsList, step = 1000,
            state = TrainerState, key = "selectedObjectIndex",
        }),
        { name = "Spawn", action = function() requestSpawnSelectedObject() end },
    },
}

table.insert(vehicleMenu.items, 1, { name = "Spawn Vehicle", subMenu = vehicleSpawnerCategoriesMenu })
table.insert(pedMenu.items,     1, { name = "Spawn Ped",     subMenu = pedSpawnerMenu })
table.insert(objectMenu.items,  1, { name = "Spawn Object",  subMenu = objectSpawnerMenu })
