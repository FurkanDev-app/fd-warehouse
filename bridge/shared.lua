-- Framework-agnostic Bridge sözleşmesi.
-- bridge/{esx,qb,qbx}.lua dosyalarının HER BİRİ bu global tabloyu doldurur,
-- ama sadece Config.Framework ile eşleşen dosya kendini guard'dan geçirip
-- gerçek fonksiyonları atar (bkz. her dosyanın başındaki early-return).
--
-- Sözleşme: server/*.lua ve client/*.lua dosyalarının HİÇBİRİ doğrudan
-- ESX / QBCore / exports.qbx_core / exports.qb-core referansı içermemeli,
-- sadece Bridge.* çağırmalı.

Bridge = Bridge or {}

-- Varsayılan no-op'lar: hiçbir framework dosyası eşleşmezse (yanlış config)
-- sunucu hatasız ama işlevsiz açılır, log ile uyarır.
local function warnMissing(name)
    return function(...)
        print(('^1[fd-warehouse] Bridge.%s çağrıldı ama Config.Framework (%s) için bridge dosyası eşleşmedi!^0')
            :format(name, tostring(Config.Framework)))
        return nil
    end
end

for _, fn in ipairs({
    'GetPlayer', 'GetIdentifier', 'GetPlayerName', 'Notify',
    'HasMoney', 'RemoveMoney', 'AddMoney',
    'GetJob', 'IsAdmin', 'HasPermission',
    'OnPlayerLoaded', 'OnPlayerUnload',
}) do
    Bridge[fn] = Bridge[fn] or warnMissing(fn)
end
