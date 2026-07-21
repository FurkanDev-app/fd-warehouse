-- Instance içi (void'deki) interior prop yaşam döngüsü: spawn/despawn + teleport.

InteriorEntities = {} -- InteriorEntities[unitId] = { shelves = {}, laptop = entity, keypad = entity }
CurrentUnitId = nil

local function spawnInterior(unitId, voidCoords)
    if InteriorEntities[unitId] then return end
    local entry = { shelves = {} }

    lib.requestModel(Config.Interior.shelfPropModel)
    for shelfIndex, shelfCfg in ipairs(Config.Shelves) do
        local pos = voidCoords + shelfCfg.coords
        local entity = CreateObject(Config.Interior.shelfPropModel, pos.x, pos.y, pos.z, false, false, false)
        SetEntityHeading(entity, shelfCfg.heading or 0.0)
        FreezeEntityPosition(entity, true)
        SetEntityAsMissionEntity(entity, true, true)
        RegisterShelfTarget(entity, unitId, shelfIndex)
        entry.shelves[shelfIndex] = entity
    end

    lib.requestModel(Config.Interior.laptopPropModel)
    local laptopPos = voidCoords + Config.Interior.laptopCoords
    entry.laptop = CreateObject(Config.Interior.laptopPropModel, laptopPos.x, laptopPos.y, laptopPos.z, false, false, false)
    SetEntityHeading(entry.laptop, Config.Interior.laptopHeading or 0.0)
    FreezeEntityPosition(entry.laptop, true)
    SetEntityAsMissionEntity(entry.laptop, true, true)
    RegisterLaptopTarget(entry.laptop, unitId)

    lib.requestModel(Config.Interior.keypadPropModel)
    local keypadPos = voidCoords + Config.Interior.keypadOffset
    entry.keypad = CreateObject(Config.Interior.keypadPropModel, keypadPos.x, keypadPos.y, keypadPos.z, false, false, false)
    FreezeEntityPosition(entry.keypad, true)
    SetEntityAsMissionEntity(entry.keypad, true, true)
    RegisterKeypadEntity(entry.keypad, unitId)

    InteriorEntities[unitId] = entry
end

local function despawnInterior(unitId)
    local entry = InteriorEntities[unitId]
    if not entry then return end
    for _, entity in pairs(entry.shelves) do
        exports.ox_target:removeLocalEntity(entity)
        if DoesEntityExist(entity) then DeleteEntity(entity) end
    end
    if entry.laptop then
        exports.ox_target:removeLocalEntity(entry.laptop)
        DestroyLaptopDui(unitId)
        if DoesEntityExist(entry.laptop) then DeleteEntity(entry.laptop) end
    end
    if entry.keypad then
        DestroyKeypadDui(unitId)
        if DoesEntityExist(entry.keypad) then DeleteEntity(entry.keypad) end
    end
    InteriorEntities[unitId] = nil
end

RegisterNetEvent(FDWH.Events.SpawnInterior, function(unitId, voidCoords)
    spawnInterior(unitId, voidCoords)
end)

RegisterNetEvent(FDWH.Events.DespawnInterior, function(unitId)
    despawnInterior(unitId)
end)

RegisterNetEvent(FDWH.Events.TeleportIn, function(voidCoords, unitId)
    local ped = PlayerPedId()
    DoScreenFadeOut(300)
    Wait(350)
    SetEntityCoordsNoOffset(ped, voidCoords.x, voidCoords.y, voidCoords.z + 1.0, false, false, false)
    FreezeEntityPosition(ped, true)
    RequestCollisionAtCoord(voidCoords.x, voidCoords.y, voidCoords.z)
    Wait(300)
    FreezeEntityPosition(ped, false)
    CurrentUnitId = unitId
    DoScreenFadeIn(300)
end)

RegisterNetEvent(FDWH.Events.TeleportOut, function(exitCoords, exitHeading)
    local ped = PlayerPedId()
    DoScreenFadeOut(300)
    Wait(350)
    SetEntityCoordsNoOffset(ped, exitCoords.x, exitCoords.y, exitCoords.z + 1.0, false, false, false)
    SetEntityHeading(ped, exitHeading or 0.0)
    CurrentUnitId = nil
    Wait(200)
    DoScreenFadeIn(300)
end)
