--[[
Laptop ekranı iki katmanlı:
  1) Kozmetik DUI dokusu (idle/lock-screen görseli, prop üzerinde her zaman
     görünür, diğer oyuncular da görür) -- nui/laptop/dist sayfasını render eder.
  2) Gerçek etkileşim: oyuncu "Kullan" seçince kamera laptop ekranına
     kilitlenir ve TEK ui_page'imiz olan nui/admin SPA'sı 'laptop' görünümüne
     geçip SetNuiFocus ile input alır (DUI mouse-event simüle etmiyoruz --
     bu teknik sadece klavye/mouse'un native NUI focus alabildiği, ekosistemdeki
     tüm laptop/ATM DUI script'lerinin kullandığı battle-tested yöntem).

NOT: AddReplaceTexture için kullanılan txd/texture adları prop_laptop_01a
modelinden CodeWalker/OpenIV ile doğrulanmalı; burada placeholder isimlerle
bırakıldı (implementasyon notu).
]]

local LAPTOP_TXD = 'prop_laptop_01a'
local LAPTOP_TEXTURE = 'laptop_01a_screen' -- TODO: gerçek texture adını modelden doğrula

local duiObjects = {} -- duiObjects[unitId] = { dui, txd, runtimeTxd }
local laptopCam = nil
local laptopOpenUnitId = nil

local function createLaptopDui(unitId)
    if duiObjects[unitId] then return end
    local dui = CreateDui('nui://fd-warehouse/nui/laptop/dist/index.html', 512, 512)
    local handle = GetDuiHandle(dui)
    local runtimeTxd = CreateRuntimeTxd(('fdwh_laptop_txd_%d'):format(unitId))
    CreateRuntimeTextureFromDuiHandle(runtimeTxd, 'fdwh_laptop_screen', handle)
    duiObjects[unitId] = { dui = dui, runtimeTxdName = ('fdwh_laptop_txd_%d'):format(unitId) }
end

function DestroyLaptopDui(unitId)
    local entry = duiObjects[unitId]
    if not entry then return end
    RemoveReplaceTexture(LAPTOP_TXD, LAPTOP_TEXTURE)
    DestroyDui(entry.dui)
    duiObjects[unitId] = nil
end

local function applyLaptopTexture(entity, unitId)
    local entry = duiObjects[unitId]
    if not entry then return end
    AddReplaceTexture(LAPTOP_TXD, LAPTOP_TEXTURE, entry.runtimeTxdName, 'fdwh_laptop_screen')
end

function RegisterLaptopTarget(entity, unitId)
    createLaptopDui(unitId)
    applyLaptopTexture(entity, unitId)

    exports.ox_target:addLocalEntity(entity, {
        {
            name = 'fdwh_laptop_' .. unitId,
            label = 'Laptopu Kullan',
            icon = 'fa-solid fa-laptop',
            distance = 1.5,
            onSelect = function()
                OpenLaptopApp(unitId, entity)
            end,
        },
    })
end

function OpenLaptopApp(unitId, entity)
    if laptopOpenUnitId then return end
    laptopOpenUnitId = unitId
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, true)

    local screenCoords = GetEntityCoords(entity)
    laptopCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamCoord(laptopCam, screenCoords.x, screenCoords.y, screenCoords.z + 0.35)
    PointCamAtCoord(laptopCam, screenCoords.x, screenCoords.y, screenCoords.z)
    SetCamActive(laptopCam, true)
    RenderScriptCams(true, true, 400, true, true)

    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'openLaptop', unitId = unitId })
end

function CloseLaptopApp()
    if not laptopOpenUnitId then return end
    laptopOpenUnitId = nil
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'closeLaptop' })
    RenderScriptCams(false, true, 400, true, true)
    if laptopCam then DestroyCam(laptopCam, false) laptopCam = nil end
    FreezeEntityPosition(PlayerPedId(), false)
end

RegisterNUICallback('laptop:close', function(_, cb)
    CloseLaptopApp()
    cb('ok')
end)

RegisterNUICallback('laptop:getStatus', function(data, cb)
    local ok, result = pcall(function() return lib.callback.await(FDWH.Callbacks.LaptopGetStatus, false, data.unitId) end)
    cb(ok and result or nil)
end)

RegisterNUICallback('laptop:setPassword', function(data, cb)
    local ok, res, err = pcall(function() return lib.callback.await(FDWH.Callbacks.LaptopSetPassword, false, data.unitId, data.code) end)
    cb({ ok = ok and res or false, error = err })
end)

RegisterNUICallback('laptop:renewRent', function(data, cb)
    local ok, res, expireOrErr = pcall(function() return lib.callback.await(FDWH.Callbacks.LaptopRenewRent, false, data.unitId) end)
    cb({ ok = ok and res or false, data = expireOrErr })
end)

RegisterNUICallback('laptop:purchaseUpgrade', function(data, cb)
    local ok, res, err = pcall(function() return lib.callback.await(FDWH.Callbacks.LaptopPurchaseUpgrade, false, data.unitId, data.targetTier) end)
    cb({ ok = ok and res or false, error = err })
end)
