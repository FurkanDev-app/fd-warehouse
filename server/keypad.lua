Keypad = {}

-- Keypad artık gerçek bir erişim yolu (sahip olmayan biri doğru kodu bilerek
-- girebiliyor), 4 haneli kod uzayı küçük (10000 olasılık) -- basit bir
-- deneme sınırlaması olmadan script ile hızlı brute-force denenebilir.
local MAX_ATTEMPTS = 5
local LOCKOUT_MS = 30000
local attempts = {} -- attempts[source] = { [unitId] = { count, lockedUntil } }

local function isLocked(source, unitId)
    local entry = attempts[source] and attempts[source][unitId]
    return entry and entry.lockedUntil and GetGameTimer() < entry.lockedUntil
end

local function registerFailure(source, unitId)
    attempts[source] = attempts[source] or {}
    local entry = attempts[source][unitId] or { count = 0 }
    entry.count = entry.count + 1
    if entry.count >= MAX_ATTEMPTS then
        entry.lockedUntil = GetGameTimer() + LOCKOUT_MS
        entry.count = 0
    end
    attempts[source][unitId] = entry
end

local function clearAttempts(source, unitId)
    if attempts[source] then attempts[source][unitId] = nil end
end

AddEventHandler('playerDropped', function()
    attempts[source] = nil
end)

function Keypad.SetPassword(source, unitId, newCode, changedBy)
    if not Utils.IsValidCode(newCode) then return false, 'invalid_code' end
    local unit = Units.Get(unitId)
    if not unit then return false, 'not_found' end

    local identifier = Bridge.GetIdentifier(source)
    if changedBy == 'owner' and unit.owner ~= identifier then return false, 'not_owner' end
    if changedBy == 'admin' and not Bridge.HasPermission(source, Config.Admin.permission) then return false, 'no_permission' end

    local oldCode = unit.password
    DB.SetPassword(unitId, newCode)
    DB.LogPassword(unitId, identifier or 'admin', oldCode, newCode, changedBy)
    Units.cache[unitId].password = newCode
    Bridge.Notify(source, 'Şifre güncellendi.', 'success')
    return true
end

function Keypad.ResetPassword(adminSource, unitId)
    if not Bridge.HasPermission(adminSource, Config.Admin.permission) then return false, 'no_permission' end
    local unit = Units.Get(unitId)
    if not unit then return false, 'not_found' end
    local newCode = Utils.RandomCode()
    DB.SetPassword(unitId, newCode)
    DB.LogPassword(unitId, Bridge.GetIdentifier(adminSource) or 'admin', unit.password, newCode, 'admin')
    Units.cache[unitId].password = newCode
    return true, newCode
end

RegisterNetEvent(FDWH.Events.SubmitKeypadCode, function(unitId, entered)
    local source = source
    if not Utils.IsValidCode(entered) then
        Bridge.Notify(source, 'Geçersiz kod.', 'error')
        return
    end
    local unit = Units.Get(unitId)
    if not unit then return end

    if isLocked(source, unitId) then
        Bridge.Notify(source, 'Çok fazla yanlış deneme, biraz bekle.', 'error')
        return
    end

    if entered == unit.password then
        clearAttempts(source, unitId)
        local ok, err = Instances.EnterUnit(source, unitId, true)
        if not ok then
            Bridge.Notify(source, 'Giriş başarısız: ' .. tostring(err), 'error')
        end
    else
        registerFailure(source, unitId)
        Bridge.Notify(source, 'Yanlış şifre.', 'error')
    end
end)
