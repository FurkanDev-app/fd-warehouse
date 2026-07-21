-- Routing bucket + void-offset instance izolasyonu.
-- Instances[unitId] = { occupants = {source, ...}, spawned = boolean }

Instances = {}
local state = {}

function Instances.GetOccupants(unitId)
    local inst = state[unitId]
    return inst and inst.occupants or {}
end

-- Her giriş yolunun (ox_target "Enter Storage" VE keypad şifre doğrulaması)
-- aktığı tek server-authoritative fonksiyon.
-- viaKeypad=true: çağıran taraf (server/keypad.lua) 4 haneli kodu zaten
-- unit.password'e karşı doğruladı -- doğru kodu bilen sahibi olmayan biri
-- de (misafir, ortak, kilit açan hırsız) girebilmeli. Diğer tüm kontroller
-- (durum, kira süresi) her koşulda geçerli kalır.
function Instances.EnterUnit(source, unitId, viaKeypad)
    local unit = Units.Get(unitId)
    if not unit then return false, 'not_found' end

    local identifier = Bridge.GetIdentifier(source)
    if unit.status == 'for_sale' or unit.status == 'auction' then
        return false, 'not_owned'
    end
    if not viaKeypad and unit.owner ~= identifier and not Bridge.HasPermission(source, Config.Admin.permission) then
        return false, 'not_owner'
    end
    if unit.economyMode == 'rent' and unit.rentExpire then
        local expireTs = Instances.ParseMySqlDate(unit.rentExpire)
        if expireTs and expireTs < os.time() then
            return false, 'rent_expired'
        end
    end

    local bucket = Utils.RoutingBucketFor(unitId)
    SetPlayerRoutingBucket(source, bucket)

    local inst = state[unitId]
    if not inst then
        inst = { occupants = {}, spawned = false }
        state[unitId] = inst
    end

    local voidCoords = Utils.VoidCoordsFor(unitId)
    if not inst.spawned then
        TriggerClientEvent(FDWH.Events.SpawnInterior, source, unitId, voidCoords)
        inst.spawned = true
    end

    table.insert(inst.occupants, source)
    TriggerClientEvent(FDWH.Events.TeleportIn, source, voidCoords, unitId)
    Units.BroadcastUpdate()
    return true
end

function Instances.LeaveUnit(source, exitCoords, exitHeading)
    for unitId, inst in pairs(state) do
        for i, occSource in ipairs(inst.occupants) do
            if occSource == source then
                table.remove(inst.occupants, i)
                SetPlayerRoutingBucket(source, 0)
                TriggerClientEvent(FDWH.Events.TeleportOut, source, exitCoords, exitHeading)
                if #inst.occupants == 0 then
                    TriggerClientEvent(FDWH.Events.DespawnInterior, source, unitId)
                    inst.spawned = false
                end
                Units.BroadcastUpdate()
                return true
            end
        end
    end
    return false
end

-- Admin unit'i silerken veya kira süresi dolup grace period bittiğinde
-- içerideki herkesi zorla çıkarır.
function Instances.ForceEvict(unitId, reason)
    local inst = state[unitId]
    if not inst then return end
    local unit = Units.Get(unitId)
    local exitCoords = unit and unit.coords or vector3(0.0, 0.0, 72.0)
    local exitHeading = unit and unit.heading or 0.0
    for _, source in ipairs(Utils.ShallowCopy(inst.occupants)) do
        Bridge.Notify(source, 'Depo kapatıldı: ' .. reason, 'error')
        Instances.LeaveUnit(source, exitCoords, exitHeading)
    end
end

function Instances.ParseMySqlDate(value)
    if type(value) ~= 'string' then return nil end
    local y, mo, d, h, mi, s = value:match('(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)')
    if not y then return nil end
    return os.time({ year = tonumber(y), month = tonumber(mo), day = tonumber(d), hour = tonumber(h), min = tonumber(mi), sec = tonumber(s) })
end

AddEventHandler('playerDropped', function()
    Instances.LeaveUnit(source)
end)
