local adminPanelOpen = false

local function openAdminPanel()
    if adminPanelOpen then return end
    adminPanelOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'openAdmin' })
end

local function closeAdminPanel()
    if not adminPanelOpen then return end
    adminPanelOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'closeAdmin' })
end

RegisterCommand(Config.Admin.openCommand, function()
    openAdminPanel()
end, false)

if Config.Admin.openKeybind then
    RegisterKeyMapping(Config.Admin.openCommand, 'Depo Yönetim Panelini Aç', 'keyboard', Config.Admin.openKeybind)
end

RegisterNUICallback('admin:close', function(_, cb)
    closeAdminPanel()
    cb('ok')
end)

RegisterNUICallback('admin:listUnits', function(_, cb)
    local ok, rows = pcall(function() return lib.callback.await(FDWH.Callbacks.AdminListUnits, false) end)
    cb(ok and rows or {})
end)

RegisterNUICallback('admin:createUnit', function(data, cb)
    local ok, unitId, err = pcall(function() return lib.callback.await(FDWH.Callbacks.AdminCreateUnit, false, data) end)
    cb({ ok = ok and unitId and true or false, id = unitId, error = err })
end)

RegisterNUICallback('admin:updateUnit', function(data, cb)
    local ok, res, err = pcall(function() return lib.callback.await(FDWH.Callbacks.AdminUpdateUnit, false, data.id, data.fields) end)
    cb({ ok = ok and res or false, error = err })
end)

RegisterNUICallback('admin:deleteUnit', function(data, cb)
    local ok, res, err = pcall(function() return lib.callback.await(FDWH.Callbacks.AdminDeleteUnit, false, data.id) end)
    cb({ ok = ok and res or false, error = err })
end)

RegisterNUICallback('admin:teleportPreview', function(data, cb)
    local ok, res = pcall(function() return lib.callback.await(FDWH.Callbacks.AdminTeleportPreview, false, data.id) end)
    cb({ ok = ok and res or false })
end)

RegisterNUICallback('admin:resetPassword', function(data, cb)
    local ok, res, newCode = pcall(function() return lib.callback.await(FDWH.Callbacks.AdminResetPassword, false, data.id) end)
    cb({ ok = ok and res or false, code = newCode })
end)

RegisterNetEvent(FDWH.Events.UnitsUpdated, function(rows)
    if adminPanelOpen then
        SendNUIMessage({ action = 'unitsUpdated', rows = rows })
    end
end)
