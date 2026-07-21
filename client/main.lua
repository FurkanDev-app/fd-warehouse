CreateThread(function()
    while not NetworkIsSessionStarted() do Wait(100) end
    TriggerServerEvent(FDWH.Events.RequestUnits)
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    for unitId in pairs(InteriorEntities or {}) do
        if DoesEntityExist(InteriorEntities[unitId].laptop) then DestroyLaptopDui(unitId) end
        if DoesEntityExist(InteriorEntities[unitId].keypad) then DestroyKeypadDui(unitId) end
    end
end)
