-- Dünyadaki depo giriş kapıları: entrance prop + ox_target "Enter Storage"/"Kirala".
-- Mesafe bazlı streaming: onlarca/yüzlerce depo olabileceğinden hepsini
-- her zaman spawn etmek yerine sadece yakındakiler (StreamRadius) fiziksel
-- olarak var olur; uzaklaşınca despawn edilir.

Entrances = {}       -- Entrances[unitId] = { entity, keypad, coords, heading, streetLabel } (sadece spawn edilmişler)
EntranceRows = {}    -- EntranceRows[unitId] = row (TÜM depolar, spawn edilmiş olsun olmasın; status/price dahil)

local STREAM_RADIUS = 80.0
local DESPAWN_RADIUS = 110.0 -- histerezis: spawn/despawn sınırında titremeyi önler

-- Sahiplik durumuna göre kapıdaki tek etkileşim seçeneğini oluşturur.
-- Sunucu (Instances.EnterUnit / Economy.PurchaseUnit) her durumda yetkiyi
-- tekrar doğruluyor -- burası sadece doğru etiketi/eylemi göstermek için.
local function buildEntranceOption(row)
    if row.status == 'for_sale' then
        return {
            name = 'fdwh_entrance_' .. row.id,
            label = ('Kirala / Satın Al ($%d)'):format(row.price or 0),
            icon = 'fa-solid fa-cart-shopping',
            distance = 2.5,
            onSelect = function()
                local confirmed = lib.alertDialog({
                    header = 'Depoyu Kirala',
                    content = ('Bu depoyu $%d karşılığında kiralamak/satın almak istiyor musun?'):format(row.price or 0),
                    centered = true,
                    cancel = true,
                })
                if confirmed == 'confirm' then
                    TriggerServerEvent(FDWH.Events.PurchaseUnit, row.id)
                end
            end,
        }
    elseif row.status == 'auction' then
        return {
            name = 'fdwh_entrance_' .. row.id,
            label = 'Mezatta',
            icon = 'fa-solid fa-gavel',
            distance = 2.5,
            onSelect = function()
                lib.notify({ description = 'Bu depo mezatta, ilgili sistemden takip et.', type = 'inform' })
            end,
        }
    end
    return {
        name = 'fdwh_entrance_' .. row.id,
        label = 'Depoya Gir',
        icon = 'fa-solid fa-warehouse',
        distance = 2.5,
        onSelect = function()
            TriggerServerEvent(FDWH.Events.EnterUnit, row.id)
        end,
    }
end

-- Keypad, dünyadaki giriş kapısının yanına (instance'a hiç girmeden erişilebilir
-- şekilde) kalıcı olarak spawn edilir -- sahip olmayan biri de doğru kodu
-- girerek buradan içeri girebilmeli. Instance içindeki void alanına koymak
-- (ilk tasarımdaki hata) erişimi imkansız kılardı: içeri girebilmek için
-- zaten kod bilmen gerekirdi ama keypad'e ulaşmak için önce içeride olman
-- gerekirdi.
local function spawnEntrance(row)
    if Entrances[row.id] then return end
    local model = Config.Interior.entrancePropModel
    lib.requestModel(model)
    local coords = row.coords
    local entity = CreateObject(model, coords.x, coords.y, coords.z, false, false, false)
    SetEntityHeading(entity, row.heading or 0.0)
    FreezeEntityPosition(entity, true)
    SetEntityAsMissionEntity(entity, true, true)

    exports.ox_target:addLocalEntity(entity, { buildEntranceOption(row) })

    lib.requestModel(Config.Interior.keypadPropModel)
    local off = Config.Interior.entranceKeypadOffset
    local keypadCoords = GetOffsetFromEntityInWorldCoords(entity, off.x, off.y, off.z)
    local keypad = CreateObject(Config.Interior.keypadPropModel, keypadCoords.x, keypadCoords.y, keypadCoords.z, false, false, false)
    SetEntityHeading(keypad, (row.heading or 0.0))
    FreezeEntityPosition(keypad, true)
    SetEntityAsMissionEntity(keypad, true, true)
    RegisterKeypadEntity(keypad, row.id)

    Entrances[row.id] = { entity = entity, keypad = keypad, coords = coords, heading = row.heading, streetLabel = row.streetLabel }
end

local function despawnEntrance(unitId)
    local e = Entrances[unitId]
    if not e then return end
    exports.ox_target:removeLocalEntity(e.entity)
    if DoesEntityExist(e.entity) then DeleteEntity(e.entity) end
    if e.keypad then
        DestroyKeypadDui(unitId) -- activeLoops[unitId]'i de false yapıp raycast-click loop'unu durdurur
        if DoesEntityExist(e.keypad) then DeleteEntity(e.keypad) end
    end
    Entrances[unitId] = nil
end

-- unit tamamen silindiğinde (admin:deleteUnit) hem spawn edilmişse kaldır
-- hem de bir daha streaming'e girmesin diye kayıttan da sil.
local function removeEntrance(unitId)
    despawnEntrance(unitId)
    EntranceRows[unitId] = nil
end

-- Sahiplik/durum değiştiğinde (satın alma, süre dolumu, mezat ataması) aynı
-- event tekrar gelir -- zaten spawn edilmiş bir kapı varsa etiketi güncel
-- tutmak için target'ı yeniden kaydeder (prop'u yeniden oluşturmadan).
RegisterNetEvent(FDWH.Events.SpawnEntrances, function(rows)
    for _, row in ipairs(rows) do
        EntranceRows[row.id] = row
        local e = Entrances[row.id]
        if e then
            exports.ox_target:removeLocalEntity(e.entity)
            exports.ox_target:addLocalEntity(e.entity, { buildEntranceOption(row) })
        end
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

CreateThread(function()
    while true do
        Wait(2000)
        local playerCoords = GetEntityCoords(PlayerPedId())
        for unitId, row in pairs(EntranceRows) do
            local dist = #(playerCoords - row.coords)
            if not Entrances[unitId] and dist <= STREAM_RADIUS then
                spawnEntrance(row)
            elseif Entrances[unitId] and dist > DESPAWN_RADIUS then
                despawnEntrance(unitId)
            end
        end
    end
end)
