fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'fd-warehouse'
author 'FurkanDev'
description 'Storage unit / warehouse rental system with instanced interiors, DUI laptop app and DUI keypad'
version '0.1.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'shared/constants.lua',
    'shared/utils.lua',
}

-- Bridge sadece server context'inde yaşar (para/kimlik/izin server-authoritative
-- olmalı) -- client tarafı framework detaylarını hiç bilmez, gerektiğinde
-- server callback'leri üzerinden veri alır.
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'bridge/shared.lua',
    'bridge/esx.lua',
    'bridge/qb.lua',
    'bridge/qbx.lua',
    'server/db.lua',
    'server/units.lua',
    'server/instances.lua',
    'server/stashes.lua',
    'server/economy.lua',
    'server/keypad.lua',
    'server/laptop.lua',
    'server/admin.lua',
    'server/exports.lua',
    'server/main.lua',
}

client_scripts {
    'client/placement.lua',
    'client/entrance.lua',
    'client/instance.lua',
    'client/shelves.lua',
    'client/laptop_dui.lua',
    'client/keypad_dui.lua',
    'client/admin_nui.lua',
    'client/main.lua',
}

ui_page 'nui/admin/dist/index.html'

files {
    'nui/admin/dist/index.html',
    'nui/admin/dist/**/*',
    'nui/laptop/dist/index.html',
    'nui/laptop/dist/**/*',
    'nui/keypad/dist/index.html',
    'nui/keypad/dist/**/*',
    'locales/*.json',
}

dependencies {
    'ox_lib',
    'ox_target',
    'ox_inventory',
    'oxmysql',
}
