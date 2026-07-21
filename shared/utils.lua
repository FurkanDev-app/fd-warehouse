Utils = {}

-- Deterministik routing bucket: unit id başına çakışmasız.
function Utils.RoutingBucketFor(unitId)
    return Config.Interior.routingBucketOffset + unitId
end

-- Void'de her unit'i birbirinden uzak Z'ye (ve hafif X stagger'a) yerleştirir.
-- Routing bucket zaten network izolasyonu sağlıyor; bu offset de proximity
-- voice sızıntısına karşı bucket-farkında olmayan eklentilere ekstra güvence.
function Utils.VoidCoordsFor(unitId)
    local z = Config.Interior.voidZBase - (unitId * Config.Interior.voidZStep)
    local x = (unitId % 100) * 50.0
    return vector3(x, 0.0, z)
end

function Utils.FormatWeight(grams)
    return string.format('%.0fkg', (grams or 0) / 1000)
end

function Utils.NowIso()
    return os.date('!%Y-%m-%dT%H:%M:%SZ')
end

function Utils.IsValidCode(code)
    return type(code) == 'string' and #code == 4 and code:match('^%d%d%d%d$') ~= nil
end

function Utils.RandomCode()
    return string.format('%04d', math.random(0, 9999))
end

function Utils.ShallowCopy(t)
    local copy = {}
    for k, v in pairs(t) do copy[k] = v end
    return copy
end
