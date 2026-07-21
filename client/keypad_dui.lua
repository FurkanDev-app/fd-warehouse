--[[
Keypad: gerçek DUI + raycast-to-UV tuş tıklama.
Kamera raycast'i prop'un local (entity-relative) uzayına düşürülüp
Config.KeypadPanel dikdörtgenine göre normalize UV'ye çevriliyor, UV bir
3x4 grid'e map ediliyor. Basılan tuş hem kendi DUI'sine (zero-latency) hem
de statebag üzerinden yakındaki oyunculara (canlı LCD senkronu) yansıyor.

NOT: Config.KeypadPanel'deki xMin/xMax/zMin/zMax değerleri prop_ld_keypad_01
modelinin gerçek tuş paneli alanına göre CodeWalker/OpenIV ile ölçülüp
kalibre edilmeli (implementasyon notu).
]]

local duiObjects = {}
local enteredDigits = {}   -- enteredDigits[unitId] = "123"
local activeLoops = {}     -- activeLoops[unitId] = true/false

local function createKeypadDui(unitId)
    if duiObjects[unitId] then return end
    local dui = CreateDui('nui://fd-warehouse/nui/keypad/dist/index.html', 256, 256)
    local handle = GetDuiHandle(dui)
    local runtimeTxdName = ('fdwh_keypad_txd_%d'):format(unitId)
    local runtimeTxd = CreateRuntimeTxd(runtimeTxdName)
    CreateRuntimeTextureFromDuiHandle(runtimeTxd, 'fdwh_keypad_screen', handle)
    duiObjects[unitId] = { dui = dui, runtimeTxdName = runtimeTxdName }
    enteredDigits[unitId] = ''
end

function DestroyKeypadDui(unitId)
    local entry = duiObjects[unitId]
    if not entry then return end
    RemoveReplaceTexture('prop_ld_keypad_01', 'prop_keypad_01_screen')
    DestroyDui(entry.dui)
    duiObjects[unitId] = nil
    enteredDigits[unitId] = nil
    activeLoops[unitId] = false
end

local function sendDisplay(unitId)
    local entry = duiObjects[unitId]
    if not entry then return end
    SendDuiMessage(entry.dui, json.encode({ action = 'updateDisplay', masked = string.rep('*', #enteredDigits[unitId]) }))
end

local function mapOffsetToButton(offset)
    local p = Config.KeypadPanel
    if offset.x < p.xMin or offset.x > p.xMax or offset.z < p.zMin or offset.z > p.zMax then
        return nil
    end
    local u = (offset.x - p.xMin) / (p.xMax - p.xMin)
    local v = 1.0 - (offset.z - p.zMin) / (p.zMax - p.zMin)
    local col = math.min(p.cols - 1, math.floor(u * p.cols))
    local row = math.min(p.rows - 1, math.floor(v * p.rows))
    local grid = p.grid[row + 1]
    return grid and grid[col + 1] or nil
end

local function handlePress(unitId, entity, btn)
    if btn == 'clear' then
        enteredDigits[unitId] = ''
    elseif btn == 'enter' then
        local code = enteredDigits[unitId]
        enteredDigits[unitId] = ''
        TriggerServerEvent(FDWH.Events.SubmitKeypadCode, unitId, code)
    else
        if #enteredDigits[unitId] < 4 then
            enteredDigits[unitId] = enteredDigits[unitId] .. btn
        end
    end
    sendDisplay(unitId)
    -- yakındaki tüm oyunculara canlı yansıma (statebag: sadece o instance'ı
    -- streamlemiş client'lara otomatik replike olur)
    Entity(entity).state:set(FDWH.Statebags.KeypadDigits, #enteredDigits[unitId], true)
end

function RegisterKeypadEntity(entity, unitId)
    createKeypadDui(unitId)

    exports.ox_target:addLocalEntity(entity, {
        {
            name = 'fdwh_keypad_look_' .. unitId,
            label = 'Keypad',
            icon = 'fa-solid fa-hashtag',
            distance = 1.5,
            onSelect = function() end, -- gerçek etkileşim aşağıdaki click-loop'ta
        },
    })

    if not activeLoops[unitId] then
        activeLoops[unitId] = true
        CreateThread(function()
            while activeLoops[unitId] and DoesEntityExist(entity) do
                Wait(0)
                local ped = PlayerPedId()
                local dist = #(GetEntityCoords(ped) - GetEntityCoords(entity))
                if dist <= 1.5 then
                    if IsControlJustPressed(0, 24) then -- INPUT_ATTACK (sol tık)
                        local camCoord = GetGameplayCamCoord()
                        local camRot = GetGameplayCamRot(2)
                        local destination = camCoord + (function()
                            local z = math.rad(camRot.z); local x = math.rad(camRot.x)
                            local num = math.abs(math.cos(x))
                            return vector3(-math.sin(z) * num, math.cos(z) * num, math.sin(x))
                        end)() * 3.0
                        local rayHandle = StartShapeTestRay(camCoord.x, camCoord.y, camCoord.z,
                            destination.x, destination.y, destination.z, 16, ped, 0)
                        local _, hit, hitCoords, _, entityHit = GetShapeTestResult(rayHandle)
                        if hit == 1 and entityHit == entity then
                            local offset = GetOffsetFromEntityGivenWorldCoords(entity, hitCoords.x, hitCoords.y, hitCoords.z)
                            local btn = mapOffsetToButton(offset)
                            if btn then handlePress(unitId, entity, btn) end
                        end
                    end
                else
                    Wait(400)
                end
            end
        end)
    end
end

AddStateBagChangeHandler(FDWH.Statebags.KeypadDigits, '', function(bagName, _, value)
    local entity = GetEntityFromStateBagName(bagName)
    if not DoesEntityExist(entity) then return end
    for unitId, entry in pairs(duiObjects) do
        local ent = InteriorEntities[unitId] and InteriorEntities[unitId].keypad
        if ent == entity then
            SendDuiMessage(entry.dui, json.encode({ action = 'updateDisplay', masked = string.rep('*', value or 0) }))
        end
    end
end)

function OpenKeypad(unitId)
    -- Dünyadaki (instance dışı) giriş kapısındaki "Şifre Gir" için basit
    -- ox_lib input tabanlı kısayol; instance içindeki gerçek keypad ise
    -- yukarıdaki raycast-click akışını kullanır.
    local input = lib.inputDialog('Depo Şifresi', {
        { type = 'number', label = '4 Haneli Kod', min = 0, max = 9999, required = true },
    })
    if not input or not input[1] then return end
    local code = ('%04d'):format(tonumber(input[1]) or 0)
    TriggerServerEvent(FDWH.Events.SubmitKeypadCode, unitId, code)
end
