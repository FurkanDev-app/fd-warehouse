-- In-memory unit cache + CRUD + status resolution.
-- Units[id] daima DB satırının normalize edilmiş (camelCase) hali.

Units = {}

function Units.Normalize(row)
    return {
        id = row.id,
        owner = row.owner,
        economyMode = row.economy_mode,
        status = row.status,
        price = row.price,
        rentExpire = row.rent_expire,
        weightTier = row.weight_tier,
        password = row.password,
        coords = vector3(row.coords_x, row.coords_y, row.coords_z),
        heading = row.heading,
        streetLabel = row.street_label,
        createdAt = row.created_at,
    }
end

function Units.Load()
    local rows = DB.GetAllUnits()
    Units.cache = {}
    for _, row in ipairs(rows) do
        Units.cache[row.id] = Units.Normalize(row)
    end
    Stashes.RegisterAll()
end

function Units.Get(unitId)
    return Units.cache and Units.cache[unitId] or nil
end

function Units.GetAll()
    return Units.cache or {}
end

function Units.GetByOwner(identifier)
    local out = {}
    for _, unit in pairs(Units.GetAll()) do
        if unit.owner == identifier then out[#out + 1] = unit end
    end
    return out
end

function Units.Create(adminSource, payload)
    if not Bridge.HasPermission(adminSource, Config.Admin.permission) then
        return false, 'no_permission'
    end
    local tier = Config.WeightTiers[payload.weightTier or 1]
    if not tier then return false, 'invalid_tier' end

    local insertId = DB.InsertUnit({
        economyMode = payload.economyMode or Config.Economy.Mode,
        status = payload.economyMode == 'auction' and 'auction' or 'for_sale',
        price = payload.price or (payload.economyMode == 'owned' and Config.Economy.OwnedPrice or Config.Economy.RentPrice),
        weightTier = payload.weightTier or 1,
        password = Utils.RandomCode(),
        coordsX = payload.coords.x, coordsY = payload.coords.y, coordsZ = payload.coords.z,
        heading = payload.heading or 0.0,
        streetLabel = payload.streetLabel or '',
    })
    if not insertId then return false, 'db_error' end

    Units.cache[insertId] = Units.Normalize(DB.GetUnit(insertId))
    Stashes.RegisterForUnit(insertId, Units.cache[insertId].weightTier)
    Units.BroadcastEntranceUpdate(insertId)
    Units.BroadcastUpdate()
    return insertId
end

function Units.Update(adminSource, unitId, fields)
    if not Bridge.HasPermission(adminSource, Config.Admin.permission) then
        return false, 'no_permission'
    end
    local unit = Units.Get(unitId)
    if not unit then return false, 'not_found' end

    local dbFields = {}
    if fields.price ~= nil then dbFields.price = fields.price end
    if fields.economyMode ~= nil then dbFields.economy_mode = fields.economyMode end
    if fields.weightTier ~= nil then dbFields.weight_tier = fields.weightTier end
    if fields.streetLabel ~= nil then dbFields.street_label = fields.streetLabel end

    if next(dbFields) then DB.UpdateUnit(unitId, dbFields) end
    Units.cache[unitId] = Units.Normalize(DB.GetUnit(unitId))

    if fields.weightTier ~= nil then
        Stashes.UpdateMaxWeight(unitId, fields.weightTier)
    end

    Units.BroadcastEntranceUpdate(unitId)
    Units.BroadcastUpdate()
    return true
end

function Units.Delete(adminSource, unitId)
    if not Bridge.HasPermission(adminSource, Config.Admin.permission) then
        return false, 'no_permission'
    end
    local unit = Units.Get(unitId)
    if not unit then return false, 'not_found' end

    Instances.ForceEvict(unitId, 'unit_deleted')
    DB.DeleteUnit(unitId)
    Units.cache[unitId] = nil
    TriggerClientEvent(FDWH.Events.DespawnInterior, -1, unitId)
    TriggerClientEvent('fd-warehouse:client:removeEntrance', -1, unitId)
    Units.BroadcastUpdate()
    return true
end

function Units.ResolveStatus(unit)
    if unit.owner == nil then
        return unit.economyMode == 'auction' and 'auction' or 'for_sale'
    end
    if #Instances.GetOccupants(unit.id) > 0 then
        return 'online'
    end
    return 'offline'
end

-- Admin panel tablosunun beklediği satır şekli.
function Units.ToAdminRow(unit)
    local weightUsed = Stashes.GetUsedWeight and Stashes.GetUsedWeight(unit.id) or 0
    local tier = Config.WeightTiers[unit.weightTier]
    return {
        id = unit.id,
        owner = unit.owner and Units.OwnerDisplayName(unit.owner) or nil,
        status = Units.ResolveStatus(unit),
        economyMode = unit.economyMode,
        price = unit.price,
        rentExpire = unit.rentExpire,
        weightUsed = weightUsed,
        weightMax = tier and tier.maxWeight or 0,
        streetLabel = unit.streetLabel,
    }
end

-- Dünyada entrance prop/target spawn etmek için gereken veri. status/price/
-- economyMode dahil (owner identifier/password gibi hassas alanlar HARİÇ)
-- çünkü client bunlara bakarak "Depoya Gir" mi yoksa "Kirala/Satın Al" mı
-- göstereceğine karar veriyor -- bu yüzden TÜM oyunculara broadcast edilir.
function Units.ToEntranceRow(unit)
    return {
        id = unit.id,
        coords = unit.coords,
        heading = unit.heading,
        streetLabel = unit.streetLabel,
        status = Units.ResolveStatus(unit),
        economyMode = unit.economyMode,
        price = unit.price,
    }
end

-- Bir unit'in sahiplik/durumu değiştiğinde (satın alma, süre dolumu, mezat
-- ataması vb.) dünyadaki entrance target'ının etiketini güncel tutmak için
-- TÜM oyunculara (sadece adminlere değil) gönderilir.
function Units.BroadcastEntranceUpdate(unitId)
    local unit = Units.Get(unitId)
    if not unit then return end
    TriggerClientEvent(FDWH.Events.SpawnEntrances, -1, { Units.ToEntranceRow(unit) })
end

function Units.OwnerDisplayName(identifier)
    -- Çevrimiçiyse gerçek adı, değilse identifier'ı göster.
    for _, playerId in ipairs(GetPlayers()) do
        local source = tonumber(playerId)
        if Bridge.GetIdentifier(source) == identifier then
            return Bridge.GetPlayerName(source)
        end
    end
    return identifier
end

-- Sadece admin panelini görebilecek oyunculara gönderilir (owner isimleri
-- gibi bilgiler sızmasın diye herkese broadcast edilmiyor).
function Units.BroadcastUpdate()
    local rows = {}
    for id, unit in pairs(Units.GetAll()) do
        rows[#rows + 1] = Units.ToAdminRow(unit)
    end
    for _, playerId in ipairs(GetPlayers()) do
        local source = tonumber(playerId)
        if Bridge.HasPermission(source, Config.Admin.permission) then
            TriggerClientEvent(FDWH.Events.UnitsUpdated, source, rows)
        end
    end
end
