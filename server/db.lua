-- Ham oxmysql sarmalayıcıları. Hiçbir yerde başka bir dosya doğrudan
-- MySQL.* çağırmaz, hepsi DB.* üzerinden geçer.

DB = {}

function DB.GetAllUnits()
    return MySQL.query.await('SELECT * FROM fdwh_storage_units ORDER BY id ASC') or {}
end

function DB.GetUnit(unitId)
    return MySQL.single.await('SELECT * FROM fdwh_storage_units WHERE id = ?', { unitId })
end

function DB.InsertUnit(data)
    return MySQL.insert.await([[
        INSERT INTO fdwh_storage_units
            (economy_mode, status, price, weight_tier, password, coords_x, coords_y, coords_z, heading, street_label)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ]], {
        data.economyMode, data.status or 'for_sale', data.price or 0, data.weightTier or 1,
        data.password or '0000', data.coordsX, data.coordsY, data.coordsZ, data.heading or 0.0,
        data.streetLabel or '',
    })
end

function DB.UpdateUnit(unitId, fields)
    local setParts, params = {}, {}
    for column, value in pairs(fields) do
        setParts[#setParts + 1] = ('`%s` = ?'):format(column)
        params[#params + 1] = value
    end
    if #setParts == 0 then return 0 end
    params[#params + 1] = unitId
    return MySQL.update.await(('UPDATE fdwh_storage_units SET %s WHERE id = ?'):format(table.concat(setParts, ', ')), params)
end

function DB.DeleteUnit(unitId)
    return MySQL.update.await('DELETE FROM fdwh_storage_units WHERE id = ?', { unitId })
end

function DB.SetOwner(unitId, identifier, rentExpire, status)
    return DB.UpdateUnit(unitId, { owner = identifier, rent_expire = rentExpire, status = status })
end

function DB.SetPassword(unitId, newPassword)
    return DB.UpdateUnit(unitId, { password = newPassword })
end

function DB.SetWeightTier(unitId, tier)
    return DB.UpdateUnit(unitId, { weight_tier = tier })
end

function DB.LogUpgrade(unitId, identifier, fromTier, toTier, cost)
    MySQL.insert('INSERT INTO fdwh_upgrade_log (unit_id, identifier, from_tier, to_tier, cost) VALUES (?, ?, ?, ?, ?)',
        { unitId, identifier, fromTier, toTier, cost })
end

function DB.LogRent(unitId, identifier, action, amount, expireAt)
    MySQL.insert('INSERT INTO fdwh_rent_log (unit_id, identifier, action, amount, expire_at) VALUES (?, ?, ?, ?, ?)',
        { unitId, identifier, action, amount or 0, expireAt })
end

function DB.LogPassword(unitId, identifier, oldPassword, newPassword, changedBy)
    MySQL.insert('INSERT INTO fdwh_password_log (unit_id, identifier, old_password, new_password, changed_by) VALUES (?, ?, ?, ?, ?)',
        { unitId, identifier, oldPassword, newPassword, changedBy })
end

function DB.GetExpiredRentals()
    return MySQL.query.await([[
        SELECT * FROM fdwh_storage_units
        WHERE economy_mode = 'rent' AND owner IS NOT NULL AND rent_expire IS NOT NULL AND rent_expire < NOW()
    ]]) or {}
end
