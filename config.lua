Config = {}

-- ─────────────────────────────────────────────────────────────────────────
-- Framework
-- 'esx' | 'qb' | 'qbx'  -- bridge/<name>.lua guards itself against this value
-- ─────────────────────────────────────────────────────────────────────────
Config.Framework = 'qbx'
Config.Locale = 'tr'

Config.Admin = {
    permission = 'fdwarehouse.admin', -- checked via Bridge.HasPermission(source, permission)
    openCommand = 'depoyonetim',
    openKeybind = nil, -- e.g. 'F6', optional
}

-- ─────────────────────────────────────────────────────────────────────────
-- Economy
-- Mode: 'rent' (süreli + laptop'tan yenileme), 'owned' (tek seferlik kalıcı),
-- 'auction' (dış mezat scripti server/exports.lua üzerinden entegre eder)
-- ─────────────────────────────────────────────────────────────────────────
Config.Economy = {
    Mode = 'rent',
    Account = 'bank',
    RentDurationDays = 7,
    RentPrice = 2500,
    RentGraceHours = 24, -- süre dolduktan sonra eşyalara erişim kilitlenir ama silinmez
    OwnedPrice = 15000,
    SweepIntervalMs = 60000,
}

-- ─────────────────────────────────────────────────────────────────────────
-- Ağırlık kademeleri (upgrade tier'ları) -- gram cinsinden (ox_inventory)
-- ─────────────────────────────────────────────────────────────────────────
Config.WeightTiers = {
    [1] = { label = '250kg',  maxWeight = 250 * 1000,  upgradeCost = 0 },
    [2] = { label = '500kg',  maxWeight = 500 * 1000,  upgradeCost = 5000 },
    [3] = { label = '1000kg', maxWeight = 1000 * 1000, upgradeCost = 12000 },
}

-- ─────────────────────────────────────────────────────────────────────────
-- Prefab interior -- her unit aynı raf/laptop/keypad düzenini kullanır,
-- sadece void'deki origin koordinatı unit'e göre değişir (bkz. shared/utils.lua RoutingBucketFor/VoidCoordsFor)
-- ─────────────────────────────────────────────────────────────────────────
Config.Shelves = {
    { name = 'shelf_1', coords = vector3(-1.6,  2.4, 0.0), heading = 0.0 },
    { name = 'shelf_2', coords = vector3(-1.6,  1.2, 0.0), heading = 0.0 },
    { name = 'shelf_3', coords = vector3(-1.6,  0.0, 0.0), heading = 0.0 },
    { name = 'shelf_4', coords = vector3( 1.6,  2.4, 0.0), heading = 180.0 },
    { name = 'shelf_5', coords = vector3( 1.6,  1.2, 0.0), heading = 180.0 },
    { name = 'shelf_6', coords = vector3( 1.6,  0.0, 0.0), heading = 180.0 },
}
Config.ShelfSlots = 50

Config.Interior = {
    entrancePropModel = `prop_ld_shutterdoor_01`,
    keypadPropModel = `prop_ld_keypad_01`,
    laptopPropModel = `prop_laptop_01a`,
    shelfPropModel = `prop_shelf_bag01`,
    -- Keypad giriş kapısının yanına (entrance prop'una göre local offset:
    -- x=sağ, y=ileri, z=yukarı), void interior'a DEĞİL -- sahip olmayan
    -- biri de instance'a girmeden koda erişebilmeli.
    entranceKeypadOffset = vector3(1.0, 0.0, 1.1),
    laptopCoords = vector3(0.0, 4.0, 0.0),
    laptopHeading = 0.0,
    voidZBase = -3000.0,
    voidZStep = 500.0,       -- unit id başına bu kadar aşağı
    routingBucketOffset = 100000,
}

-- ─────────────────────────────────────────────────────────────────────────
-- Admin lazer/raycast yerleştirme aracı
-- ─────────────────────────────────────────────────────────────────────────
Config.Placement = {
    maxDistance = 15.0,
    laserColor = { r = 255, g = 0, b = 0, a = 200 },
    markerColor = { r = 255, g = 60, b = 60, a = 150 },
    confirmControl = 38,  -- INPUT_PICKUP (E)
    cancelControl = 194,  -- INPUT_FRONTEND_CANCEL (Backspace)
}

-- ─────────────────────────────────────────────────────────────────────────
-- Keypad tuş paneli local-space ölçüleri (prop_ld_keypad_01 modelinden alınmalı)
-- ─────────────────────────────────────────────────────────────────────────
Config.KeypadPanel = {
    xMin = -0.045, xMax = 0.045,
    zMin = 0.02,   zMax = 0.14,
    cols = 3, rows = 4,
    grid = {
        { '1', '2', '3' },
        { '4', '5', '6' },
        { '7', '8', '9' },
        { 'clear', '0', 'enter' },
    },
}
