Economy = {}

function Economy.PurchaseUnit(source, unitId)
    local unit = Units.Get(unitId)
    if not unit then return false, 'not_found' end
    if unit.owner ~= nil then return false, 'already_owned' end
    if unit.economyMode == 'auction' then return false, 'auction_only' end

    -- unit.price her zaman depoya özgü, admin panelinde görünen gerçek fiyat
    -- (Config.Economy.OwnedPrice/RentPrice sadece Units.Create'te varsayılan
    -- değer olarak kullanılır) -- burada global sabiti değil onu kullan.
    local price = unit.price
    if not Bridge.RemoveMoney(source, price, Config.Economy.Account, 'fd-warehouse:purchase') then
        return false, 'not_enough_money'
    end

    local identifier = Bridge.GetIdentifier(source)
    local rentExpire = nil
    if unit.economyMode == 'rent' then
        rentExpire = os.date('!%Y-%m-%d %H:%M:%S', os.time() + Config.Economy.RentDurationDays * 86400)
    end

    DB.SetOwner(unitId, identifier, rentExpire, 'offline')
    DB.LogRent(unitId, identifier, unit.economyMode == 'rent' and 'rent' or 'purchase', price, rentExpire)
    Units.cache[unitId] = Units.Normalize(DB.GetUnit(unitId))
    Bridge.Notify(source, 'Depo satın alındı.', 'success')
    Units.BroadcastEntranceUpdate(unitId)
    Units.BroadcastUpdate()
    return true
end

RegisterNetEvent(FDWH.Events.PurchaseUnit, function(unitId)
    local source = source
    local ok, err = Economy.PurchaseUnit(source, unitId)
    if not ok then
        Bridge.Notify(source, 'Satın alma başarısız: ' .. tostring(err), 'error')
    end
end)

function Economy.RenewRent(source, unitId)
    local unit = Units.Get(unitId)
    if not unit then return false, 'not_found' end
    local identifier = Bridge.GetIdentifier(source)
    if unit.owner ~= identifier then return false, 'not_owner' end
    if unit.economyMode ~= 'rent' then return false, 'not_rentable' end

    if not Bridge.RemoveMoney(source, Config.Economy.RentPrice, Config.Economy.Account, 'fd-warehouse:renew') then
        return false, 'not_enough_money'
    end

    local base = os.time()
    local currentExpire = Instances.ParseMySqlDate(unit.rentExpire)
    if currentExpire and currentExpire > base then base = currentExpire end
    local newExpire = os.date('!%Y-%m-%d %H:%M:%S', base + Config.Economy.RentDurationDays * 86400)

    DB.UpdateUnit(unitId, { rent_expire = newExpire })
    DB.LogRent(unitId, identifier, 'renew', Config.Economy.RentPrice, newExpire)
    Units.cache[unitId].rentExpire = newExpire
    Bridge.Notify(source, 'Kira yenilendi.', 'success')
    Units.BroadcastUpdate()
    return true, newExpire
end

function Economy.UpgradeWeight(source, unitId, targetTier)
    local unit = Units.Get(unitId)
    if not unit then return false, 'not_found' end
    local identifier = Bridge.GetIdentifier(source)
    if unit.owner ~= identifier then return false, 'not_owner' end
    local tier = Config.WeightTiers[targetTier]
    if not tier or targetTier <= unit.weightTier then return false, 'invalid_tier' end

    if not Bridge.RemoveMoney(source, tier.upgradeCost, Config.Economy.Account, 'fd-warehouse:upgrade') then
        return false, 'not_enough_money'
    end

    local fromTier = unit.weightTier
    DB.SetWeightTier(unitId, targetTier)
    DB.LogUpgrade(unitId, identifier, fromTier, targetTier, tier.upgradeCost)
    Units.cache[unitId].weightTier = targetTier
    Stashes.UpdateMaxWeight(unitId, targetTier)
    Bridge.Notify(source, ('Depo kapasitesi %s seviyesine yükseltildi.'):format(tier.label), 'success')
    Units.BroadcastUpdate()
    return true
end

function Economy.StartExpirySweep()
    CreateThread(function()
        while true do
            Wait(Config.Economy.SweepIntervalMs)
            local ok, expired = pcall(DB.GetExpiredRentals)
            if ok then
                for _, row in ipairs(expired) do
                    local graceEnd = Instances.ParseMySqlDate(row.rent_expire) + (Config.Economy.RentGraceHours * 3600)
                    if os.time() > graceEnd then
                        DB.LogRent(row.id, row.owner, 'expire', 0, nil)
                        DB.SetOwner(row.id, nil, nil, 'for_sale')
                        if Units.cache[row.id] then
                            Units.cache[row.id].owner = nil
                            Units.cache[row.id].rentExpire = nil
                            Units.cache[row.id].status = 'for_sale'
                        end
                        Instances.ForceEvict(row.id, 'Kira süresi doldu')
                        Units.BroadcastEntranceUpdate(row.id)
                    end
                end
                if #expired > 0 then Units.BroadcastUpdate() end
            end
        end
    end)
end
