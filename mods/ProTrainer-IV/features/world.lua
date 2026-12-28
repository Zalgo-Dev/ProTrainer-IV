worldMenu = {
    title = "WORLD",
    items = {
        stateToggle("No Peds", "noPeds"),
        stateToggle("No Cars", "noCars"),
        selector({
            name = "Weather",
            values = TrainerState.weatherList,
            state = TrainerState, key = "weatherIndex",
            format = function(w) return w.name end,
            onApply = function(w) ForceWeatherNow(w.id) end,
        }),
        selector({
            name = "Time",
            values = TrainerState.timeList,
            state = TrainerState, key = "timeIndex",
            format = function(t) return t.name end,
            onApply = function(t) SetTimeOfDay(t.h, t.m) end,
        }),
        { name = "Clear Area (100m)", action = function()
            local ped = getPlayerPed()
            if not ped then return end
            local x, y, z = GetCharCoordinates(ped)
            if type(x) ~= "number" then return end
            ClearAreaOfCars(x, y, z, 100.0)
            ClearAreaOfChars(x, y, z, 100.0)
        end },

        { name = "Clear Everything Around (200m)", action = function()
            local ped = getPlayerPed()
            if not ped then return end
            local x, y, z = GetCharCoordinates(ped)
            if type(x) ~= "number" then return end
            ClearWantedLevel(0)
            SetPoliceIgnorePlayer(0, true)
            SetEveryoneIgnorePlayer(0, true)
            ClearAreaOfCars(x, y, z, 200.0)
            ClearAreaOfChars(x, y, z, 200.0)
            ClearAreaOfCops(x, y, z, 300.0)
            ClearAreaOfObjects(x, y, z, 200.0)
            ClearArea(x, y, z, 200.0, true)
            Console.Print("[ProTrainer-IV] zone nettoyee, la police ignore le joueur")
        end },
    },
}
