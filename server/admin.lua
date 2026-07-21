-- Admin panel NUI callback'leri. Her biri Bridge.HasPermission ile TEKRAR
-- kontrol ediliyor -- NUI'nin sadece admin komutuyla açılması yeterli güven
-- değil (savunma derinliği: modifiye client doğrudan event tetikleyebilir).

local function requireAdmin(source)
    return Bridge.HasPermission(source, Config.Admin.permission)
end

lib.callback.register(FDWH.Callbacks.AdminListUnits, function(source)
    if not requireAdmin(source) then return {} end
    local rows = {}
    for _, unit in pairs(Units.GetAll()) do
        rows[#rows + 1] = Units.ToAdminRow(unit)
    end
    table.sort(rows, function(a, b) return a.id < b.id end)
    return rows
end)

lib.callback.register(FDWH.Callbacks.AdminCreateUnit, function(source, payload)
    if not requireAdmin(source) then return false, 'no_permission' end
    if type(payload) ~= 'table' or type(payload.coords) ~= 'table' then return false, 'invalid_payload' end
    payload.coords = vector3(payload.coords.x, payload.coords.y, payload.coords.z)
    return Units.Create(source, payload)
end)

lib.callback.register(FDWH.Callbacks.AdminUpdateUnit, function(source, unitId, fields)
    if not requireAdmin(source) then return false, 'no_permission' end
    return Units.Update(source, unitId, fields or {})
end)

lib.callback.register(FDWH.Callbacks.AdminDeleteUnit, function(source, unitId)
    if not requireAdmin(source) then return false, 'no_permission' end
    return Units.Delete(source, unitId)
end)

lib.callback.register(FDWH.Callbacks.AdminTeleportPreview, function(source, unitId)
    if not requireAdmin(source) then return false, 'no_permission' end
    local unit = Units.Get(unitId)
    if not unit then return false, 'not_found' end
    TriggerClientEvent('fd-warehouse:client:previewTeleport', source, unit.coords, unit.heading)
    return true
end)

lib.callback.register(FDWH.Callbacks.AdminResetPassword, function(source, unitId)
    if not requireAdmin(source) then return false, 'no_permission' end
    return Keypad.ResetPassword(source, unitId)
end)
