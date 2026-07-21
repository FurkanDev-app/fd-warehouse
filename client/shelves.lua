-- Raf prop'u -> ox_inventory stash açma. Sunucuya round-trip gerekmiyor,
-- yetkilendirme zaten sadece instance içindekilerin prop'u görebilmesiyle sağlanıyor.

function RegisterShelfTarget(entity, unitId, shelfIndex)
    exports.ox_target:addLocalEntity(entity, {
        {
            name = ('fdwh_shelf_%d_%d'):format(unitId, shelfIndex),
            label = 'Rafı Aç',
            icon = 'fa-solid fa-box-open',
            distance = 2.0,
            onSelect = function()
                exports.ox_inventory:openInventory('stash', { id = ('fdwh_%d_%d'):format(unitId, shelfIndex) })
            end,
        },
    })
end
