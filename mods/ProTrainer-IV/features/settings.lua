local MOVE_STEP = 10

local function clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function bump(key, delta, lo, hi)
    TrainerState.settings[key] = clamp(TrainerState.settings[key] + delta, lo, hi)
    persistSettings()
end

local function slider(name, key, step, lo, hi)
    return {
        name = name,
        rightText = function() return "< " .. TrainerState.settings[key] .. " >" end,
        onLeft  = function() bump(key, -step, lo, hi) end,
        onRight = function() bump(key,  step, lo, hi) end,
    }
end

local function toggle(name, key)
    return {
        name = name,
        rightText  = function() return TrainerState.settings[key] == 1 and "ON" or "OFF" end,
        rightColor = function() return TrainerState.settings[key] == 1 and COLOR_ON or COLOR_OFF end,
        action = function()
            TrainerState.settings[key] = (TrainerState.settings[key] == 1) and 0 or 1
            persistSettings()
        end,
    }
end

settingsMenu = {
    title = "SETTINGS",
    items = {

        slider("Position X", "menuX", MOVE_STEP, 0, 1280),
        slider("Position Y", "menuY", MOVE_STEP, 0, 720),
        slider("Width", "menuW", MOVE_STEP, 200, 500),
        slider("Background Alpha", "bgAlpha", 5, 40, 255),
        toggle("Mouse Control", "mouse"),
        { name = "Reset to Defaults", action = function()
            TrainerState.settings.menuX     = DEFAULT_MENU_X
            TrainerState.settings.menuY     = DEFAULT_MENU_Y
            TrainerState.settings.menuW     = DEFAULT_MENU_W
            TrainerState.settings.bgAlpha   = DEFAULT_BG_ALPHA
            TrainerState.settings.mouse     = DEFAULT_MOUSE
            persistSettings()
        end },
    },
}
