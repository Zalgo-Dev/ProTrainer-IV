local VERSION = "1.2"

infoMenu = {
    title = "CREDIT & INFO",
    items = {
        { name = "ProTrainer-IV", rightText = "v" .. VERSION },
        { name = "Runs on", rightText = "LuaModLoader" },
        {

            name = "Natives Ready",
            rightText = function() return getPlayerPed() and "YES" or "NO" end,
            rightColor = function() return getPlayerPed() and COLOR_ON or COLOR_OFF end,
        },
        {
            name = "Network Session",
            rightText = function() return isInNetworkSession() and "YES" or "NO" end,
            rightColor = function() return isInNetworkSession() and COLOR_ON or COLOR_OFF end,
        },
        { name = "Open / Close", rightText = "F4 / LB+B" },
        { name = "Navigate", rightText = "Arrows / D-Pad" },
        { name = "Select / Back", rightText = "Enter / Backspace" },
        { name = "Noclip Move", rightText = "ZQSD Space Ctrl" },
    },
}
