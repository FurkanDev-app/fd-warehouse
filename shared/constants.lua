-- Tek doğruluk kaynağı: event/callback/export isimleri.
-- Server ve client dosyaları string literal yerine bu tabloyu kullanır.

FDWH = {}

FDWH.Events = {
    -- server -> client
    SpawnEntrances    = 'fd-warehouse:client:spawnEntrances',
    SpawnInterior      = 'fd-warehouse:client:spawnInterior',
    DespawnInterior     = 'fd-warehouse:client:despawnInterior',
    TeleportIn          = 'fd-warehouse:client:teleportIn',
    TeleportOut          = 'fd-warehouse:client:teleportOut',
    UnitsUpdated        = 'fd-warehouse:client:unitsUpdated',

    -- client -> server
    RequestUnits        = 'fd-warehouse:server:requestUnits',
    EnterUnit            = 'fd-warehouse:server:enterUnit',
    SubmitKeypadCode      = 'fd-warehouse:server:submitKeypadCode',
    PurchaseUnit           = 'fd-warehouse:server:purchaseUnit',
}

FDWH.Callbacks = {
    -- admin panel (NUI -> client -> server, ox_lib callbacks)
    AdminListUnits        = 'fd-warehouse:admin:listUnits',
    AdminCreateUnit         = 'fd-warehouse:admin:createUnit',
    AdminUpdateUnit          = 'fd-warehouse:admin:updateUnit',
    AdminDeleteUnit           = 'fd-warehouse:admin:deleteUnit',
    AdminTeleportPreview        = 'fd-warehouse:admin:teleportPreview',
    AdminResetPassword           = 'fd-warehouse:admin:resetPassword',

    -- laptop app
    LaptopGetStatus         = 'fd-warehouse:laptop:getStatus',
    LaptopSetPassword         = 'fd-warehouse:laptop:setPassword',
    LaptopRenewRent             = 'fd-warehouse:laptop:renewRent',
    LaptopPurchaseUpgrade         = 'fd-warehouse:laptop:purchaseUpgrade',
}

FDWH.Exports = {
    GetUnit               = 'GetUnit',
    GetAllUnits             = 'GetAllUnits',
    GetUnitsByOwner           = 'GetUnitsByOwner',
    GetAuctionableUnits         = 'GetAuctionableUnits',
    MarkUnitForAuction            = 'MarkUnitForAuction',
    AssignOwner                     = 'AssignOwner',
    ReleaseUnit                       = 'ReleaseUnit',
}

FDWH.Statebags = {
    KeypadDigits = 'fdwh_digits',
}
