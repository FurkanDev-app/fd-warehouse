-- Admin lazer/raycast yerleştirme aracı.
-- Admin panelde "+" -> yeni depo formunda konum adımına gelince tetiklenir.

local function RotationToDirection(rot)
    local z = math.rad(rot.z)
    local x = math.rad(rot.x)
    local num = math.abs(math.cos(x))
    return vector3(
        -math.sin(z) * num,
        math.cos(z) * num,
        math.sin(x)
    )
end

local function RayCastGamePlayCamera(distance)
    local camCoord = GetGameplayCamCoord()
    local camRot = GetGameplayCamRot(2)
    local direction = RotationToDirection(camRot)
    local destination = camCoord + direction * distance
    local rayHandle = StartShapeTestRay(
        camCoord.x, camCoord.y, camCoord.z,
        destination.x, destination.y, destination.z,
        1 + 16 + 256, PlayerPedId(), 0
    )
    local _, hit, endCoords, surfaceNormal, entityHit = GetShapeTestResult(rayHandle)
    return hit, endCoords, surfaceNormal, entityHit, camCoord, destination
end

local function ReverseGeocode(coords)
    local zoneHash = GetNameOfZone(coords.x, coords.y, coords.z)
    local zoneLabel = GetLabelText(zoneHash)
    local streetHash, crossingHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local streetName = GetStreetNameFromHashKey(streetHash)
    if streetName and streetName ~= '' then
        return ('%s, %s'):format(streetName, zoneLabel ~= 'NULL' and zoneLabel or '')
    end
    return zoneLabel ~= 'NULL' and zoneLabel or 'Bilinmeyen Konum'
end

-- onConfirm(data) / onCancel() -- data = { x, y, z, heading, streetLabel }
function StartPlacementMode(onConfirm, onCancel)
    SetNuiFocus(false, false)
    local placing = true
    local hasHit = false
    local lockedCoords, lockedHeading

    CreateThread(function()
        while placing do
            Wait(0)
            DisableControlAction(0, 1, true)  -- LookLeftRight'ı kilitleme, sadece atış/etkileşimi kapat
            DisablePlayerFiring(PlayerId(), true)

            local hit, hitCoords, _, _, camCoord = RayCastGamePlayCamera(Config.Placement.maxDistance)
            local endPoint = hitCoords
            if hit ~= 1 then
                local rot = GetGameplayCamRot(2)
                endPoint = camCoord + RotationToDirection(rot) * Config.Placement.maxDistance
            end
            hasHit = hit == 1

            local c = Config.Placement.laserColor
            DrawLine(camCoord.x, camCoord.y, camCoord.z, endPoint.x, endPoint.y, endPoint.z, c.r, c.g, c.b, c.a)
            local m = Config.Placement.markerColor
            DrawMarker(28, endPoint.x, endPoint.y, endPoint.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                0.15, 0.15, 0.15, m.r, m.g, m.b, m.a, false, true, 2, false, nil, nil, false)

            lib.showTextUI(hasHit
                and '[E] Onayla   [Backspace] İptal'
                or 'Geçerli bir yüzeye bak', { position = 'bottom-center' })

            if hasHit and IsControlJustPressed(0, Config.Placement.confirmControl) then
                lockedCoords = endPoint
                lockedHeading = GetEntityHeading(PlayerPedId())
                placing = false
            elseif IsControlJustPressed(0, Config.Placement.cancelControl) then
                placing = false
            end
        end

        lib.hideTextUI()
        SetNuiFocus(true, true)

        if lockedCoords then
            local streetLabel = ReverseGeocode(lockedCoords)
            onConfirm({
                x = lockedCoords.x, y = lockedCoords.y, z = lockedCoords.z,
                heading = lockedHeading, streetLabel = streetLabel,
            })
        else
            onCancel()
        end
    end)
end

RegisterNUICallback('admin:startPlacement', function(_, cb)
    CreateThread(function()
        StartPlacementMode(function(data)
            SendNUIMessage({ action = 'placementResult', ok = true, data = data })
        end, function()
            SendNUIMessage({ action = 'placementResult', ok = false })
        end)
    end)
    cb('ok')
end)
