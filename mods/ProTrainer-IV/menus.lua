local multiplayerItem = { name = "MULTIPLAYER", subMenu = buildPlayersMenu }

local settingsItem = { name = "SETTINGS", subMenu = settingsMenu }

mainMenuDef = {
    title = ROOT_TITLE,
    items = {
        { name = "PLAYER",        subMenu = playerMenu },
        { name = "VEHICLE",       subMenu = vehicleMenu },
        { name = "WEAPON",        subMenu = weaponMenu },
        { name = "TELEPORT",      subMenu = teleportMenu },
        { name = "WORLD",         subMenu = worldMenu },
        { name = "PED",           subMenu = pedMenu },
        { name = "OBJECT",        subMenu = objectMenu },
        { name = "MISC",          subMenu = miscMenu },
        settingsItem,
        { name = "CREDIT & INFO", subMenu = infoMenu },
    },
}

function mainMenuDef:update()
    local items = self.items

    local pos
    for i, item in ipairs(items) do
        if item == multiplayerItem then
            pos = i
            break
        end
    end

    local wanted = isInNetworkSession()
    if wanted == (pos ~= nil) then return end

    if wanted then
        local at = #items + 1
        for i, item in ipairs(items) do
            if item == settingsItem then
                at = i
                break
            end
        end
        table.insert(items, at, multiplayerItem)
        if TrainerState.cursor >= at then
            TrainerState.cursor = TrainerState.cursor + 1
        end
    else
        table.remove(items, pos)
        if TrainerState.cursor > pos then
            TrainerState.cursor = TrainerState.cursor - 1
        end
    end
end
