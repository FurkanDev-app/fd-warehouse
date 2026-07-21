CreateThread(function()
    while not NetworkIsSessionStarted() do Wait(100) end
    TriggerServerEvent(FDWH.Events.RequestUnits)
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    for unitId, entry in pairs(InteriorEntities or {}) do
        if entry.laptop and DoesEntityExist(entry.laptop) then DestroyLaptopDui(unitId) end
    end
    for unitId, entry in pairs(Entrances or {}) do
        if entry.keypad and DoesEntityExist(entry.keypad) then DestroyKeypadDui(unitId) end
    end
end)
