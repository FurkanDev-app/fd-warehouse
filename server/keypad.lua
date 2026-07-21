Keypad = {}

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

    if entered == unit.password then
        local ok, err = Instances.EnterUnit(source, unitId)
        if not ok then
            Bridge.Notify(source, 'Giriş başarısız: ' .. tostring(err), 'error')
        end
    else
        Bridge.Notify(source, 'Yanlış şifre.', 'error')
    end
end)
