-- Laptop NUI (kamera kilitli overlay) server callback'leri. ox_lib callback
-- kullanılıyor (ox_target/ox_inventory zaten ox_lib'i zorunlu kılıyor).

lib.callback.register(FDWH.Callbacks.LaptopGetStatus, function(source, unitId)
    local unit = Units.Get(unitId)
    if not unit then return nil end
    local identifier = Bridge.GetIdentifier(source)
    if unit.owner ~= identifier and not Bridge.HasPermission(source, Config.Admin.permission) then
        return nil
    end
    local tier = Config.WeightTiers[unit.weightTier]
    local nextTier = Config.WeightTiers[unit.weightTier + 1]
    return {
        unitId = unit.id,
        economyMode = unit.economyMode,
        rentExpire = unit.rentExpire,
        price = unit.price,
        weightUsed = Stashes.GetUsedWeight(unit.id),
        weightMax = tier and tier.maxWeight or 0,
        weightTier = unit.weightTier,
        nextTier = nextTier and { index = unit.weightTier + 1, label = nextTier.label, cost = nextTier.upgradeCost } or nil,
        streetLabel = unit.streetLabel,
    }
end)

lib.callback.register(FDWH.Callbacks.LaptopSetPassword, function(source, unitId, newCode)
    return Keypad.SetPassword(source, unitId, newCode, 'owner')
end)

lib.callback.register(FDWH.Callbacks.LaptopRenewRent, function(source, unitId)
    return Economy.RenewRent(source, unitId)
end)

lib.callback.register(FDWH.Callbacks.LaptopPurchaseUpgrade, function(source, unitId, targetTier)
    return Economy.UpgradeWeight(source, unitId, targetTier)
end)
