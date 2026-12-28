miscMenu = {
    title = "MISC",
    items = {
        stateToggle("Hide HUD & Radar", "hideHud"),
        selector({
            name = "Radio",
            values = TrainerState.radioList,
            state = TrainerState, key = "radioIndex",
            onApply = function()
                RetuneRadioToStationIndex(TrainerState.radioIndex - 1)
            end,
        }),
    },
}
