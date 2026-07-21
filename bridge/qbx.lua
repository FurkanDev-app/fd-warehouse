if Config.Framework ~= 'qbx' then return end

function Bridge.GetPlayer(source)
    return exports.qbx_core:GetPlayer(source)
end

function Bridge.GetIdentifier(source)
    local Player = Bridge.GetPlayer(source)
    return Player and Player.PlayerData.citizenid or nil
end

function Bridge.GetPlayerName(source)
    local Player = Bridge.GetPlayer(source)
    if not Player then return ('source_' .. source) end
    local c = Player.PlayerData.charinfo
    return ('%s %s'):format(c.firstname, c.lastname)
end

function Bridge.Notify(source, message, type)
    if lib and lib.notify then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Storage', description = message, type = type or 'inform' })
    else
        exports.qbx_core:Notify(source, message, type or 'primary')
    end
end

local function accountName(account)
    return account or Config.Economy.Account -- 'bank' / 'cash'
end

function Bridge.HasMoney(source, amount, account)
    local Player = Bridge.GetPlayer(source)
    if not Player then return false end
    return Player.Functions.GetMoney(accountName(account)) >= amount
end

function Bridge.RemoveMoney(source, amount, account, reason)
    local Player = Bridge.GetPlayer(source)
    if not Player then return false end
    return Player.Functions.RemoveMoney(accountName(account), amount, reason or 'fd-warehouse')
end

function Bridge.AddMoney(source, amount, account, reason)
    local Player = Bridge.GetPlayer(source)
    if not Player then return false end
    return Player.Functions.AddMoney(accountName(account), amount, reason or 'fd-warehouse')
end

function Bridge.GetJob(source)
    local Player = Bridge.GetPlayer(source)
    if not Player then return nil end
    local job = Player.PlayerData.job
    return { name = job.name, label = job.label, grade = job.grade.level, gradeLabel = job.grade.name }
end

function Bridge.IsAdmin(source)
    return exports.qbx_core:HasPermission(source, 'admin')
end

function Bridge.HasPermission(source, permission)
    return exports.qbx_core:HasPermission(source, permission) or IsPlayerAceAllowed(source, permission)
end

function Bridge.OnPlayerLoaded(callback)
    RegisterNetEvent('QBCore:Server:PlayerLoaded', function(Player) callback(Player.PlayerData.source) end)
end

function Bridge.OnPlayerUnload(callback)
    AddEventHandler('qbx_core:server:playerUnloaded', function(source) callback(source) end)
end
