-- Public API. Auction export'ları, kullanıcının kendi mezat scripti için
-- entegrasyon yüzeyidir -- mezat mantığının kendisi bu resource'un kapsamı
-- dışında, sadece bu 5 fonksiyon üzerinden konuşuyoruz.

exports(FDWH.Exports.GetUnit, function(unitId)
    return Units.Get(unitId)
end)

exports(FDWH.Exports.GetAllUnits, function()
    return Units.GetAll()
end)

exports(FDWH.Exports.GetUnitsByOwner, function(identifier)
    return Units.GetByOwner(identifier)
end)

-- economy_mode == 'auction' ve sahibi olmayan tüm unit'leri döner.
exports(FDWH.Exports.GetAuctionableUnits, function()
    local out = {}
    for _, unit in pairs(Units.GetAll()) do
        if unit.economyMode == 'auction' and unit.owner == nil then
            out[#out + 1] = {
                id = unit.id,
                price = unit.price,
                weightTier = unit.weightTier,
                streetLabel = unit.streetLabel,
                coords = unit.coords,
            }
        end
    end
    return out
end)

-- Mezat scripti bir unit'i satışa/mezata çıkarmaya karar verdiğinde çağırır.
exports(FDWH.Exports.MarkUnitForAuction, function(unitId, reservePrice)
    local unit = Units.Get(unitId)
    if not unit then return false, 'not_found' end
    if unit.owner ~= nil then return false, 'already_owned' end
    DB.UpdateUnit(unitId, { economy_mode = 'auction', status = 'auction', price = reservePrice or unit.price })
    Units.cache[unitId] = Units.Normalize(DB.GetUnit(unitId))
    Units.BroadcastEntranceUpdate(unitId)
    Units.BroadcastUpdate()
    return true
end)

-- Mezat sonuçlandığında kazananı atamak için mezat scripti çağırır.
-- durationDays: nil = kalıcı (owned tarzı), sayı = kira süresi (auction "temporary lease")
exports(FDWH.Exports.AssignOwner, function(unitId, identifier, source, durationDays)
    local unit = Units.Get(unitId)
    if not unit then return false, 'not_found' end

    local rentExpire = nil
    if durationDays then
        rentExpire = os.date('!%Y-%m-%d %H:%M:%S', os.time() + durationDays * 86400)
    end

    DB.SetOwner(unitId, identifier, rentExpire, 'offline')
    DB.LogRent(unitId, identifier, 'auction_assign', 0, rentExpire)
    Units.cache[unitId] = Units.Normalize(DB.GetUnit(unitId))

    if source then
        Bridge.Notify(source, 'Mezatı kazandınız, depo artık sizin.', 'success')
    end
    Units.BroadcastEntranceUpdate(unitId)
    Units.BroadcastUpdate()
    return true
end)

-- Mezat iptal edilirse unit'i havuza geri döndürür.
exports(FDWH.Exports.ReleaseUnit, function(unitId)
    local unit = Units.Get(unitId)
    if not unit then return false, 'not_found' end
    Instances.ForceEvict(unitId, 'Mezat iptal edildi')
    DB.SetOwner(unitId, nil, nil, unit.economyMode == 'auction' and 'auction' or 'for_sale')
    DB.LogRent(unitId, unit.owner or 'system', 'release', 0, nil)
    Units.cache[unitId] = Units.Normalize(DB.GetUnit(unitId))
    Units.BroadcastEntranceUpdate(unitId)
    Units.BroadcastUpdate()
    return true
end)
