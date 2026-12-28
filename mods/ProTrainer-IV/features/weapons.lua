local function selectedWeapon()
    return TrainerState.giveWeaponList[TrainerState.giveWeaponIndex]
end

local AMMO_MUZZLE_HEIGHT = 0.4

local AMMO_MUZZLE_DIST = 2.5

local AMMO_AIM_CONVERGE = 60.0

local AMMO_CAR_SPAWN_DIST = 9.0

local AMMO_PROJECTILE_SPEED = 85.0
local AMMO_CAR_SPEED = 80.0

local AMMO_MAX_RANGE = 130.0
local AMMO_MAX_LIFETIME_MS = 5000

local AMMO_HIT_RADIUS = 2.5

local AMMO_SUBSTEP = 1.5

local AMMO_ARM_DIST = 6.0

local AMMO_MAX_PROJECTILES = 12

local AMMO_MIN_FIREARM_ID = 7

local resolvedModelCache = {}
local function resolveModel(names)
    local key = names[1]
    local cached = resolvedModelCache[key]
    if cached ~= nil then return cached ~= false and cached or nil end
    for _, name in ipairs(names) do
        local hash = GetHashKey(name)
        if IsModelInCdimage(hash) == true then
            resolvedModelCache[key] = hash
            return hash
        end
    end
    resolvedModelCache[key] = false
    return nil
end

local requestedModels = {}
local function ensureModelLoaded(hash)
    if not hash then return false end
    if not requestedModels[hash] then
        requestedModels[hash] = true
        RequestModel(hash)
    end
    return HasModelLoaded(hash) == true
end

local AMMO_ROCKET_MODELS = { "CJ_rocket", "W_GRENADE_prop", "CJ_PROP_GRENADE" }
local AMMO_GRENADE_MODELS = { "W_GRENADE_prop", "CJ_PROP_GRENADE", "CJ_rocket" }

local AMMO_ROT_OFFSET = { pitch = 0.0, roll = 0.0, yaw = 0.0 }

local function projectileRotation(dx, dy, dz)
    local yaw = math.deg(math.atan(-dx, dy)) % 360.0
    local pitch = math.deg(math.asin(math.max(-1.0, math.min(1.0, dz))))
    return pitch + AMMO_ROT_OFFSET.pitch, AMMO_ROT_OFFSET.roll, yaw + AMMO_ROT_OFFSET.yaw
end

local function getAimRay()

    local cam = GetGameCam()
    if not cam or cam == 0 then return nil end

    local cx, cy, cz = GetCamPos(cam)
    if type(cx) ~= "number" then return nil end
    local rx, _, rz = GetCamRot(cam)
    if type(rz) ~= "number" then return nil end

    local pitch = math.rad(type(rx) == "number" and rx or 0.0)
    local head = math.rad(rz)
    local cosP = math.cos(pitch)
    return cx, cy, cz, -math.sin(head) * cosP, math.cos(head) * cosP, math.sin(pitch), rz
end

local function getFiringVector(ped)
    local cx, cy, cz, dx, dy, dz, heading = getAimRay()
    if not cx then return nil end

    local px, py, pz = GetCharCoordinates(ped)
    if type(px) ~= "number" then return nil end
    local ox, oy, oz = px, py, pz + AMMO_MUZZLE_HEIGHT

    local vx = (cx + dx * AMMO_AIM_CONVERGE) - ox
    local vy = (cy + dy * AMMO_AIM_CONVERGE) - oy
    local vz = (cz + dz * AMMO_AIM_CONVERGE) - oz
    local len = math.sqrt(vx * vx + vy * vy + vz * vz)
    if len < 0.001 then return nil end
    vx, vy, vz = vx / len, vy / len, vz / len

    return ox + vx * AMMO_MUZZLE_DIST, oy + vy * AMMO_MUZZLE_DIST, oz + vz * AMMO_MUZZLE_DIST,
           vx, vy, vz, heading
end

local projectiles = {}
local lastProjectileTickMs = nil

local function entityHitAt(x, y, z, ownPed, ownCar)

    local car = GetClosestCar(x, y, z, AMMO_HIT_RADIUS, 0, 70)
    if car and car ~= 0 and car ~= ownCar then return true end

    local found, other = GetClosestChar(x, y, z, AMMO_HIT_RADIUS, 1, 1)
    if found and other and other ~= 0 and other ~= ownPed then return true end

    return false
end

local function destroyProjectile(p)
    if p.handle and p.handle ~= 0 then

        DeleteObject(p.handle)
    end
    p.dead = true
end

local function updateProjectiles()
    if #projectiles == 0 then
        lastProjectileTickMs = nil
        return
    end

    local now = Script.TimeMs()
    local dt = lastProjectileTickMs and ((now - lastProjectileTickMs) / 1000.0) or 0.0
    lastProjectileTickMs = now
    if dt > 0.1 then dt = 0.1 end

    local ownPed = getPlayerPed()
    local ownCar = nil
    if ownPed then
        local car = GetCarCharIsUsing(ownPed)
        if car and car ~= 0 then ownCar = car end
    end

    for i = #projectiles, 1, -1 do
        local p = projectiles[i]
        local travel = p.speed * dt
        local steps = math.max(1, math.ceil(travel / AMMO_SUBSTEP))
        local stepLen = travel / steps
        local impactX, impactY, impactZ

        for _ = 1, steps do
            p.x = p.x + p.dx * stepLen
            p.y = p.y + p.dy * stepLen
            p.z = p.z + p.dz * stepLen
            p.travelled = p.travelled + stepLen

            if p.travelled >= AMMO_ARM_DIST then
                local _, groundZ = GetGroundZFor3dCoord(p.x, p.y, p.z)
                if type(groundZ) == "number" and groundZ ~= 0.0 and p.z <= groundZ then
                    impactX, impactY, impactZ = p.x, p.y, groundZ
                    break
                end

                if not p.ignoreEntities and entityHitAt(p.x, p.y, p.z, ownPed, ownCar) then
                    impactX, impactY, impactZ = p.x, p.y, p.z
                    break
                end
            end

            if p.travelled >= AMMO_MAX_RANGE then break end
        end

        if impactX then

            destroyProjectile(p)
            if p.onImpact then p.onImpact(impactX, impactY, impactZ) end
            table.remove(projectiles, i)
        elseif p.travelled >= AMMO_MAX_RANGE or (now - p.bornMs) > AMMO_MAX_LIFETIME_MS then

            local ex, ey, ez = p.x, p.y, p.z
            destroyProjectile(p)
            if p.onExpire then p.onExpire(ex, ey, ez) end
            table.remove(projectiles, i)
        else
            SetObjectCoordinates(p.handle, p.x, p.y, p.z)
        end
    end
end

function clearAmmoProjectiles()
    for i = #projectiles, 1, -1 do
        destroyProjectile(projectiles[i])
        table.remove(projectiles, i)
    end
    lastProjectileTickMs = nil
end

local function launchObjectProjectile(ped, models, opts)
    if #projectiles >= AMMO_MAX_PROJECTILES then return end

    local x, y, z, dx, dy, dz = getFiringVector(ped)
    if not x then return end

    local model = resolveModel(models)

    if not ensureModelLoaded(model) then return end

    local obj = CreateObject(model, x, y, z, true)
    if not obj or obj == 0 then return end

    SetObjectCollision(obj, false)
    SetObjectDynamic(obj, false)

    local rotP, rotR, rotY = projectileRotation(dx, dy, dz)
    SetObjectRotation(obj, rotP, rotR, rotY)

    table.insert(projectiles, {
        handle = obj,
        x = x, y = y, z = z,
        dx = dx, dy = dy, dz = dz,
        speed = AMMO_PROJECTILE_SPEED,
        travelled = 0.0,
        bornMs = Script.TimeMs(),
        onImpact = opts.onImpact,
        onExpire = opts.onExpire,
        ignoreEntities = opts.ignoreEntities,
    })
end

local ammoVehicleBusy = false

local function vehicleSpawnPoint(ped, dx, dy)
    local px, py, pz = GetCharCoordinates(ped)
    if type(px) ~= "number" then return nil end

    local hlen = math.sqrt(dx * dx + dy * dy)
    local hx, hy = 0.0, 1.0
    if hlen > 0.001 then hx, hy = dx / hlen, dy / hlen end

    local x = px + hx * AMMO_CAR_SPAWN_DIST
    local y = py + hy * AMMO_CAR_SPAWN_DIST
    local z = pz + 1.0

    local _, groundZ = GetGroundZFor3dCoord(x, y, pz + 3.0)
    if type(groundZ) == "number" and groundZ ~= 0.0 then z = groundZ + 1.0 end
    return x, y, z
end

local function launchVehicleProjectile(ped)
    if ammoVehicleBusy then return end

    local _, _, _, dx, dy, dz, heading = getFiringVector(ped)
    if not dx then return end

    local modelName = AMMO_VEHICLE_LIST and AMMO_VEHICLE_LIST[TrainerState.ammoVehicleIndex]
    if not modelName then return end
    local model = resolveModel({ modelName })
    if not model then
        Console.Print("[ProTrainer-IV] munition vehicule : " .. modelName .. " absent de cette installation")
        return
    end

    if ensureModelLoaded(model) then
        local x, y, z = vehicleSpawnPoint(ped, dx, dy)
        if not x then return end

        local car = CreateCar(model, x, y, z, true)
        if car and car ~= 0 then
            SetCarHeading(car, heading)

            SetCarOnGroundProperly(car)
            SetCarForwardSpeed(car, AMMO_CAR_SPEED)

            if dz > 0.05 then
                ApplyForceToCar(car, 3, 0.0, 0.0, dz * AMMO_CAR_SPEED, 0.0, 0.0, 0.0, 0, 0, 1, 1)
            end

            MarkCarAsNoLongerNeeded(car)
        end
        return
    end

    ammoVehicleBusy = true
    Thread.Create(function()
        local waited = 0
        while not HasModelLoaded(model) do
            waited = waited + 1
            if waited > 300 then break end
            Thread.Wait(0)
        end
        ammoVehicleBusy = false
    end)
end

AMMO_VEHICLE_LIST = {
    "TAXI", "INFERNUS", "POLICE", "BUS", "FIRETRUK", "PACKER", "PHANTOM", "ANNIHILATOR",
}

local function teleportTo(x, y, z)
    local ped = getPlayerPed()
    if not ped then return end

    local groundZ = z
    local _, found = GetGroundZFor3dCoord(x, y, z + 3.0)
    if type(found) == "number" and found ~= 0.0 then groundZ = found end

    local car = GetCarCharIsUsing(ped)
    if car and car ~= 0 then

        SetCarCoordinatesNoOffset(car, x, y, groundZ + 1.0)
        SetCarOnGroundProperly(car)
    else
        SetCharCoordinatesNoOffset(ped, x, y, groundZ + 1.0)
    end
end

local function teleportAimNow(ped)
    local x, y, z, dx, dy, dz = getFiringVector(ped)
    if not x then return end

    local travelled = 0.0
    while travelled < AMMO_MAX_RANGE do
        x, y, z = x + dx * AMMO_SUBSTEP, y + dy * AMMO_SUBSTEP, z + dz * AMMO_SUBSTEP
        travelled = travelled + AMMO_SUBSTEP

        if travelled >= AMMO_ARM_DIST then
            local _, groundZ = GetGroundZFor3dCoord(x, y, z)
            if type(groundZ) == "number" and groundZ ~= 0.0 and z <= groundZ then
                teleportTo(x, y, groundZ)
                return
            end
        end
    end

    teleportTo(x, y, z)
end

AMMO_TYPE_LIST = {
    { name = "Normal", cooldownMs = 0 },
    { name = "Rocket", cooldownMs = 300, fire = function(ped)
        launchObjectProjectile(ped, AMMO_ROCKET_MODELS, { onImpact = function(x, y, z)
            AddExplosion(x, y, z, 2, 1.0, true, false, 1.5)
        end })
    end },
    { name = "Grenade", cooldownMs = 250, fire = function(ped)
        launchObjectProjectile(ped, AMMO_GRENADE_MODELS, { onImpact = function(x, y, z)
            AddExplosion(x, y, z, 0, 1.0, true, false, 1.0)
        end })
    end },
    { name = "Hi-Octane", cooldownMs = 600, fire = function(ped)
        launchObjectProjectile(ped, AMMO_ROCKET_MODELS, { onImpact = function(x, y, z)
            AddExplosion(x, y, z, 3, 2.0, true, false, 2.0)
        end })
    end },
    { name = "Fire", cooldownMs = 300, fire = function(ped)
        launchObjectProjectile(ped, AMMO_ROCKET_MODELS, { onImpact = function(x, y, z)
            StartScriptFire(x, y, z, 25, 1)
        end })
    end },
    { name = "Vehicle", cooldownMs = 400, fire = launchVehicleProjectile },

    { name = "Teleport", cooldownMs = 200, fire = teleportAimNow },
}

local function preloadAmmoType(index)
    local ammo = AMMO_TYPE_LIST[index]
    if not ammo or not ammo.fire then return end
    if ammo.name == "Vehicle" then
        local modelName = AMMO_VEHICLE_LIST[TrainerState.ammoVehicleIndex]
        if modelName then ensureModelLoaded(resolveModel({ modelName })) end
        return
    end

    if ammo.name == "Teleport" then return end
    ensureModelLoaded(resolveModel(AMMO_ROCKET_MODELS))
    ensureModelLoaded(resolveModel(AMMO_GRENADE_MODELS))
end

local ammoLastFireMs = nil

function handleAmmoType()
    updateProjectiles()

    local ammo = AMMO_TYPE_LIST[TrainerState.ammoTypeIndex]
    if not ammo or not ammo.fire then
        ammoLastFireMs = nil
        return
    end

    local ped = getPlayerPed()
    if not ped then return end

    if not IsCharShooting(ped) then return end

    local now = Script.TimeMs()
    if ammoLastFireMs and (now - ammoLastFireMs) < ammo.cooldownMs then return end

    local _, weapon = GetCurrentCharWeapon(ped)
    if type(weapon) ~= "number" or weapon < AMMO_MIN_FIREARM_ID then return end

    ammoLastFireMs = now
    ammo.fire(ped)
end

local function buildWeaponCategoryMenu(group)
    local menu = { title = group.category, items = {} }
    table.insert(menu.items, { name = "Give all (" .. group.category .. ")", action = function()
        local ped = getPlayerPed()
        if not ped then return end
        for _, w in ipairs(group.weapons) do
            if not w.risky then GiveWeaponToChar(ped, w.id, 9999, false) end
        end
    end })
    for _, w in ipairs(group.weapons) do
        table.insert(menu.items, { name = w.name, action = function()
            local ped = getPlayerPed()
            if ped then GiveWeaponToChar(ped, w.id, 9999, true) end
        end })
    end
    return menu
end

giveWeaponsMenu = { title = "GIVE WEAPONS", items = {} }
for _, group in ipairs(WEAPON_CATALOG) do
    table.insert(giveWeaponsMenu.items,
        { name = group.category, subMenu = buildWeaponCategoryMenu(group) })
end

weaponMenu = {
    title = "WEAPON",
    items = {
        { name = "Give Weapons", subMenu = giveWeaponsMenu },
        stateToggle("Infinite Ammo", "infiniteAmmo"),
        selector({
            name = "Set Ammo",
            values = { 100, 500, 1000, 9999 },
            state = TrainerState, key = "ammoIndex",
            onApply = function(v)
                local ped = getPlayerPed()
                if not ped then return end

                local current = GetCurrentCharWeapon(ped)
                if type(current) == "number" and current > 0 then SetCharAmmo(ped, current, v) end
            end,
        }),

        selector({
            name = "Ammo Type",
            values = AMMO_TYPE_LIST,
            state = TrainerState, key = "ammoTypeIndex",
            format = function(a) return a.name end,
            applyOnChange = true,
            onApply = function() preloadAmmoType(TrainerState.ammoTypeIndex) end,
        }),
        selector({
            name = "Ammo Vehicle",
            values = AMMO_VEHICLE_LIST,
            state = TrainerState, key = "ammoVehicleIndex",
            applyOnChange = true,
            onApply = function(name) ensureModelLoaded(resolveModel({ name })) end,
        }),
        { name = "Give All Weapons (safe)", action = function()
            local ped = getPlayerPed()
            if not ped then return end
            for _, group in ipairs(WEAPON_CATALOG) do
                for _, w in ipairs(group.weapons) do
                    if not w.risky then GiveWeaponToChar(ped, w.id, 9999, false) end
                end
            end
        end },
        { name = "Remove All Weapons", action = function()
            local ped = getPlayerPed()
            if ped then RemoveAllCharWeapons(ped) end
        end },
    },
}
