-- Her raf, ox_inventory'de kayıtlı bir stash'e karşılık gelir.
-- Stash kaydı kalıcıdır (resource lifetime boyunca durur); fiziksel raf
-- prop/target'ı ise sadece oyuncu instance'a girince client'ta spawn edilir.

Stashes = {}

function Stashes.NameFor(unitId, shelfIndex)
    return ('fdwh_%d_%d'):format(unitId, shelfIndex)
end

function Stashes.RegisterForUnit(unitId, weightTier)
    local tier = Config.WeightTiers[weightTier] or Config.WeightTiers[1]
    for shelfIndex in ipairs(Config.Shelves) do
        exports.ox_inventory:RegisterStash(
            Stashes.NameFor(unitId, shelfIndex),
            ('Storage #%d - Shelf %d'):format(unitId, shelfIndex),
            Config.ShelfSlots,
            tier.maxWeight,
            false,
            nil
        )
    end
end

function Stashes.UpdateMaxWeight(unitId, newTier)
    Stashes.RegisterForUnit(unitId, newTier)
end

function Stashes.RegisterAll()
    for id, unit in pairs(Units.GetAll()) do
        Stashes.RegisterForUnit(id, unit.weightTier)
    end
end

-- Admin panelindeki "Weight" kolonu için tüm raflardaki toplam ağırlığı toplar.
function Stashes.GetUsedWeight(unitId)
    local total = 0
    local ok, items = pcall(function()
        local sum = 0
        for shelfIndex in ipairs(Config.Shelves) do
            local stashItems = exports.ox_inventory:GetInventoryItems(Stashes.NameFor(unitId, shelfIndex))
            if stashItems then
                for _, item in pairs(stashItems) do
                    sum = sum + (item.weight or 0) * (item.count or 1)
                end
            end
        end
        return sum
    end)
    if ok then total = items end
    return total
end
