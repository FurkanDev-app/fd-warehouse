local function bootstrap()
    Units.Load()
    Economy.StartExpirySweep()
    print(('^2[fd-warehouse]^0 %d depo yüklendi, framework: %s'):format(
        (function() local n = 0 for _ in pairs(Units.GetAll()) do n = n + 1 end return n end)(),
        Config.Framework
    ))
end

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    CreateThread(bootstrap)
end)

-- Yeni bağlanan/spawn olan oyuncuya sadece dünyada entrance spawn etmek için
-- gereken minimum veriyi gönderir (şifre/owner gibi hassas alanlar yok).
RegisterNetEvent(FDWH.Events.RequestUnits, function()
    local source = source
    local rows = {}
    for _, unit in pairs(Units.GetAll()) do
        rows[#rows + 1] = Units.ToEntranceRow(unit)
    end
    TriggerClientEvent(FDWH.Events.SpawnEntrances, source, rows)
end)

RegisterNetEvent(FDWH.Events.EnterUnit, function(unitId)
    local source = source
    local ok, err = Instances.EnterUnit(source, unitId)
    if not ok then
        Bridge.Notify(source, 'Giriş başarısız: ' .. tostring(err), 'error')
    end
end)
