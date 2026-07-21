-- Dünyadaki depo giriş kapıları: entrance prop + ox_target "Enter Storage".

Entrances = {}

local function spawnEntrance(row)
    if Entrances[row.id] then return end
    local model = Config.Interior.entrancePropModel
    lib.requestModel(model)
    local coords = row.coords or vector3(row.x, row.y, row.z)
    local entity = CreateObject(model, coords.x, coords.y, coords.z, false, false, false)
    SetEntityHeading(entity, row.heading or 0.0)
    FreezeEntityPosition(entity, true)
    SetEntityAsMissionEntity(entity, true, true)

    exports.ox_target:addLocalEntity(entity, {
        {
            name = 'fdwh_enter_' .. row.id,
            label = 'Depoya Gir',
            icon = 'fa-solid fa-warehouse',
            distance = 2.5,
            onSelect = function()
                TriggerServerEvent(FDWH.Events.EnterUnit, row.id)
            end,
        },
        {
            name = 'fdwh_keypad_' .. row.id,
            label = 'Şifre Gir',
            icon = 'fa-solid fa-keyboard',
            distance = 2.5,
            onSelect = function()
                OpenKeypad(row.id, entity)
            end,
        },
    })

    Entrances[row.id] = { entity = entity, coords = coords, heading = row.heading, streetLabel = row.streetLabel }
end

local function removeEntrance(unitId)
    local e = Entrances[unitId]
    if not e then return end
    exports.ox_target:removeLocalEntity(e.entity)
    if DoesEntityExist(e.entity) then DeleteEntity(e.entity) end
    Entrances[unitId] = nil
end

RegisterNetEvent(FDWH.Events.SpawnEntrances, function(rows)
    for _, row in ipairs(rows) do
        spawnEntrance(row)
    end
end)

RegisterNetEvent('fd-warehouse:client:removeEntrance', function(unitId)
    removeEntrance(unitId)
end)

RegisterNetEvent('fd-warehouse:client:previewTeleport', function(coords, heading)
    DoScreenFadeOut(300)
    Wait(350)
    SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z + 1.0, false, false, false, false)
    SetEntityHeading(PlayerPedId(), heading or 0.0)
    Wait(200)
    DoScreenFadeIn(300)
end)
