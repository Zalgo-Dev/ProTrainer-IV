TrainerState = {
    menuOpen                 = false,

    invincible               = false,
    neverWanted              = false,
    invisibleAI              = false,
    invisibleNiko            = false,
    superSpeed               = false,
    antiFall                 = false,
    drugged                  = false,
    noclip                   = false,
    frozen                   = false,

    wantedLevelIndex         = 1,
    moneyIndex               = 3,
    modelIndex               = 1,
    spawnModelRequested      = false,
    spawningPlayerModelHash  = nil,
    modelRequestTicks        = 0,

    modelList                = {
        { name = "PLAYER" }, { name = "M_Y_COP" }, { name = "M_Y_SWAT" },
        { name = "M_Y_THIEF" }, { name = "F_Y_STRIPPER" }, { name = "M_M_FATCOP_01" },
        { name = "M_M_FATBALDGUY_01" }, { name = "M_Y_ARMYMEN_01" }, { name = "M_Y_STROOPER" },
        { name = "M_Y_PIMP" }, { name = "M_Y_STREET_01" }, { name = "M_Y_STREET_04" },
        { name = "M_Y_GANG_ALB_01" }, { name = "M_Y_GANG_RUS_01" }, { name = "M_Y_GANG_ITALIAN_01" },
        { name = "M_Y_GANG_MEX_01" }, { name = "M_Y_GANG_JAM_01" }, { name = "M_Y_GANG_HIL_01" },
        { name = "M_Y_GANG_IRISH_01" }, { name = "M_Y_GANG_KOR_01" }, { name = "M_Y_GANG_KOR_LT" },
        { name = "M_Y_MOB_01" }, { name = "F_Y_STREET_02" }, { name = "F_Y_SHOP_HI_01" },
        { name = "M_Y_BUSINESS_01" }, { name = "M_Y_DOWNTOWN_01" }, { name = "M_O_STREET_01" },
        { name = "F_O_STREET_01" }, { name = "M_Y_CONSTRUCT_01" }, { name = "M_Y_FIREMAN_01" },
        { name = "M_Y_PARAMEDIC_01" }, { name = "M_Y_TAXI_01" }, { name = "M_Y_DELIVERY_01" },

        { name = "Brucie",          hash = 2564987168 },
        { name = "Roman",           hash = 2302238665 },
        { name = "Little Jacob",    hash = 1487004273 },
        { name = "Mallorie",        hash = 3254679890 },
        { name = "Bernie",          hash = 1500493064 },
        { name = "Dwayne",          hash = 3677703193 },
        { name = "Michelle",        hash = 3214308084 },
        { name = "Packie",          hash = 1690783035 },
        { name = "Kate",            hash = 3521216458 },
        { name = "Badman",          hash = 1495769888 },
        { name = "Dimitri",         hash = 237497537 },
        { name = "Faustin",         hash = 57218969 },
        { name = "Francis",         hash = 1710545037 },
        { name = "French Tom",      hash = 1424670436 },
        { name = "Manny",           hash = 1445589009 },
        { name = "Phil",            hash = 2468508362 },
        { name = "Playboy X",       hash = 1794146792 },
        { name = "Ricky",           hash = 3707643164 },
        { name = "Jimmy",           hash = 3928546068 },
        { name = "Ray",             hash = 954215094 },
    },

    infiniteAmmo             = false,
    giveWeaponIndex          = 1,
    ammoIndex                = 4,

    ammoTypeIndex            = 1,
    ammoVehicleIndex         = 1,

    giveWeaponList           = {
        { name = "Unarmed",        id = 0 },
        { name = "Baseball Bat",   id = 1 },
        { name = "Pool Cue",       id = 2 },
        { name = "Knife",          id = 3 },
        { name = "Grenades",       id = 4 },
        { name = "Molotovs",       id = 5 },
        { name = "Pistol",         id = 7 },
        { name = "Desert Eagle",   id = 9 },
        { name = "Shotgun",        id = 10 },
        { name = "Combat Shotgun", id = 11 },
        { name = "Micro Uzi",      id = 12 },
        { name = "MP5",            id = 13 },
        { name = "AK-47",          id = 14 },
        { name = "M4",             id = 15 },
        { name = "Sniper Rifle",   id = 16 },
        { name = "Combat Sniper",  id = 17 },
        { name = "RPG",            id = 18 },
    },

    invisibleCar             = false,
    vehicleGodMode           = false,
    vehicleIndex             = 1,
    pendingDeleteCar         = nil,

    vehicleList              = {
        "ADMIRAL", "AIRTUG", "AMBULANCE", "BANSHEE", "BENSON", "BIFF", "BLISTA", "BOBCAT",
        "BOXVILLE", "BUCCANEER", "BURRITO", "BURRITO2", "BUS", "CABBY", "CAVALCADE", "CHAVOS",
        "COGNOSCENTI", "COMET", "COQUETTE", "DF8", "DILETTANTE", "DUKES", "E109", "EMPEROR",
        "EMPEROR2", "ESPERANTO", "FACTION", "FBI", "FELTZER", "FEROCI", "FEROCI2", "FIRETRUK",
        "FLATBED", "FORTUNE", "FORKLIFT", "FUTO", "FXT", "HABANERO", "HAKUMAI", "HUNTLEY",
        "INFERNUS", "INGOT", "INTRUDER", "LANDSTALKER", "LOKUS", "MANANA", "MARBELLA", "MERIT",
        "MINIVAN", "MOONBEAM", "MRTASTY", "MULE", "NOOSE", "NSTOCKADE", "ORACLE", "PACKER",
        "PATRIOT", "PERENNIAL", "PERENNIAL2", "PEYOTE", "PHANTOM", "PINNACLE", "PMP600", "POLICE",
        "POLICE2", "POLPATRIOT", "PONY", "PREMIER", "PRES", "PRIMO", "PSTOCKADE", "RANCHER",
        "REBLA", "RIPLEY", "ROMERO", "ROM", "RUINER", "SABRE", "SABRE2", "SABREGT", "SCHAFTER",
        "SENTINEL", "SOLAIR", "SPEEDO", "STALION", "STEED", "STOCKADE", "STRATUM", "STRETCH",
        "SULTAN", "SULTANRS", "SUPERGT", "TAXI", "TAXI2", "TRASH", "TURISMO", "URANUS", "VIGERO",
        "VIGERO2", "VINCENT", "VIRGO", "VOODOO", "WASHINGTON", "WILLARD", "YANKEE", "BOBBER",
        "FAGGIO", "HELLFURY", "NRG900", "PCJ", "SANCHEZ", "ZOMBIEB", "ANNIHILATOR", "MAVERICK",
        "POLMAV", "TOURMAV", "DINGHY", "JETMAX", "MARQUIS", "PREDATOR", "REEFER", "SQUALO",
        "TUGA", "TROPIC",
        "WOLFSBANE", "HEXER", "LYCAN", "NIGHTBLADE", "REVENANT", "DIABOLUS", "DAEMON", "ANGEL",
    },

    lastSpawnedVehicleModel  = nil,

    vehicleExtraGroups       = {},

    primaryColourIndex       = 1,
    secondaryColourIndex     = 1,
    extraColourAIndex        = 1,
    extraColourBIndex        = 1,
    liveryIndex              = 1,
    dirtIndex                = 1,
    vehicleFrozen            = false,
    vehicleDoorsLocked       = false,

    engineOn                 = true,
    cruiseControl            = false,
    cruiseControlSpeed       = 0.0,

    pedSpawnIndex            = 1,
    spawnedPeds              = {},
    activeSpawnedPedIndex    = 1,
    spawnPedRequested        = false,
    spawningPedHash          = nil,
    spawningPedName          = nil,
    pedSpawnRequestTicks     = 0,

    allObjectsList           = {},
    selectedObjectIndex      = 1,
    spawnedObjects           = {},
    activeSpawnedObjectIndex = 1,
    spawnObjectRequested     = false,
    spawningObjectHash       = nil,
    spawningObjectName       = nil,
    objectSpawnRequestTicks  = 0,

    netForceLowWanted        = false,
    netShowNames             = false,
    netSpectateActive        = false,
    netSyncWeatherTime       = false,

    weatherIndex             = 1,

    weatherList              = {
        { name = "Extra Sunny",   id = 0 },
        { name = "Sunny",         id = 1 },
        { name = "Sunny Windy",   id = 2 },
        { name = "Cloudy",        id = 3 },
        { name = "Raining",       id = 4 },
        { name = "Drizzle",       id = 5 },
        { name = "Foggy",         id = 6 },
        { name = "Lightning",     id = 7 },
        { name = "Extra Sunny 2", id = 8 },
    },
    timeIndex                = 1,
    timeList                 = {
        { name = "Noon",     h = 12, m = 0 },
        { name = "Evening",  h = 20, m = 0 },
        { name = "Midnight", h = 0,  m = 0 },
        { name = "Dawn",     h = 6,  m = 0 },
    },
    noPeds                   = false,
    noCars                   = false,
    hideHud                  = false,
    radioIndex               = 1,
    radioList                = {
        "The Vibe 98.8", "LRR 97.8 Liberty Rock Radio", "JNR Jazz Nation Radio 108.5", "Massive B",
        "K109 The Studio", "WKTT Radio", "LCHC", "The Journey", "Fusion FM", "The Beat 102.7",
        "Radio Broker", "Vladivostok FM", "Public Liberty Radio", "San Juan Sounds", "Electro-Choc",
        "The Classics 104.1", "IF99 - International Funk", "Tuff Gong", "Independence FM", "Integrity 2.0",
    },

    savedLocations           = {},

    savedVehicles            = {},
    savedVehicleIndex        = 1,
    savedLocationIndex       = 1,

    cursor                   = 1,
    currentMenu              = nil,
    menuHistory              = {},
    cursorHistory            = {},

    edges                    = {},

    settings = {
        menuX     = DEFAULT_MENU_X,
        menuY     = DEFAULT_MENU_Y,
        menuW     = DEFAULT_MENU_W,
        bgAlpha   = DEFAULT_BG_ALPHA,
        mouse     = DEFAULT_MOUSE,
    },
}

local objPath = MOD_DIR and (MOD_DIR .. "\\data\\all_objects.txt") or "/data/all_objects.txt"
local f = io.open(objPath, "r")
if f then
    for line in f:lines() do
        table.insert(TrainerState.allObjectsList, line)
    end
    f:close()
end
if #TrainerState.allObjectsList == 0 then
    table.insert(TrainerState.allObjectsList, "testPhysBox")
end

SAVED_VEHICLES_PATH = MOD_DIR and (MOD_DIR .. "\\data\\saved_vehicles.txt") or "/data/saved_vehicles.txt"
SAVED_LOCATIONS_PATH = MOD_DIR and (MOD_DIR .. "\\data\\saved_locations.txt") or "/data/saved_locations.txt"

local vf = io.open(SAVED_VEHICLES_PATH, "r")
if vf then
    for line in vf:lines() do

        local modelHash, c1, c2, livery, x, y, z, heading = line:match(
            "^([^,]*),([^,]*),([^,]*),([^,]*),([^,]*),([^,]*),([^,]*),([^,]*)$")
        if modelHash and tonumber(modelHash) then
            table.insert(TrainerState.savedVehicles, {
                modelHash = tonumber(modelHash),
                c1 = tonumber(c1) or 0,
                c2 = tonumber(c2) or 0,
                livery = tonumber(livery) or 0,
                x = tonumber(x),
                y = tonumber(y),
                z = tonumber(z),
                heading = tonumber(heading) or 0.0,
            })
        end
    end
    vf:close()
end

local lf = io.open(SAVED_LOCATIONS_PATH, "r")
if lf then
    for line in lf:lines() do
        local name, x, y, z = line:match("^([^,]*),([^,]*),([^,]*),([^,]*)$")
        if name then
            table.insert(TrainerState.savedLocations, {
                name = name, x = tonumber(x), y = tonumber(y), z = tonumber(z),
            })
        end
    end
    lf:close()
end

function persistSavedVehicles()
    local f = io.open(SAVED_VEHICLES_PATH, "w")
    if not f then return end
    for _, v in ipairs(TrainerState.savedVehicles) do
        f:write(string.format("%d,%d,%d,%d,%f,%f,%f,%f\n",
            v.modelHash, v.c1, v.c2, v.livery, v.x, v.y, v.z, v.heading))
    end
    f:close()
end

function persistSavedLocations()
    local f = io.open(SAVED_LOCATIONS_PATH, "w")
    if not f then return end
    for _, l in ipairs(TrainerState.savedLocations) do
        f:write(string.format("%s,%f,%f,%f\n", l.name, l.x, l.y, l.z))
    end
    f:close()
end

SETTINGS_PATH = MOD_DIR and (MOD_DIR .. "\\data\\settings.txt") or "/data/settings.txt"

local function clampNumber(v, lo, hi)
    if type(v) ~= "number" then return nil end
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local SETTING_PARSERS = {
    menuX   = function(v) return clampNumber(tonumber(v), 0, 4096) end,
    menuY   = function(v) return clampNumber(tonumber(v), 0, 4096) end,
    menuW   = function(v) return clampNumber(tonumber(v), 200, 600) end,
    bgAlpha = function(v)
        local n = clampNumber(tonumber(v), 40, 255)
        return n and math.floor(n) or nil
    end,
    mouse     = function(v) return clampNumber(tonumber(v), 0, 1) end,
}

local sf = io.open(SETTINGS_PATH, "r")
if sf then
    for line in sf:lines() do
        local key, value = line:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
        local parse = key and SETTING_PARSERS[key]
        if parse then
            local parsed = parse(value)
            if parsed ~= nil then TrainerState.settings[key] = parsed end
        end
    end
    sf:close()
end

function persistSettings()
    local f = io.open(SETTINGS_PATH, "w")
    if not f then return end

    local keys = { "menuX", "menuY", "menuW", "bgAlpha", "mouse" }
    for _, key in ipairs(keys) do
        f:write(key .. "=" .. tostring(TrainerState.settings[key]) .. "\n")
    end
    f:close()
end
