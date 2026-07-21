if Config.Framework ~= 'esx' then return end

ESX = exports['es_extended']:getSharedObject()

function Bridge.GetPlayer(source)
    return ESX.GetPlayerFromId(source)
end

function Bridge.GetIdentifier(source)
    local xPlayer = Bridge.GetPlayer(source)
    return xPlayer and xPlayer.identifier or nil
end

function Bridge.GetPlayerName(source)
    local xPlayer = Bridge.GetPlayer(source)
    return xPlayer and (xPlayer.getName and xPlayer.getName() or (xPlayer.get('firstName') .. ' ' .. xPlayer.get('lastName'))) or ('source_' .. source)
end

function Bridge.Notify(source, message, type)
    if lib and lib.notify then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Storage', description = message, type = type or 'inform' })
    else
        TriggerClientEvent('esx:showNotification', source, message)
    end
end

local function accountName(account)
    account = account or Config.Economy.Account
    if account == 'bank' then return 'bank' end
    if account == 'cash' then return 'money' end
    return account
end

function Bridge.HasMoney(source, amount, account)
    local xPlayer = Bridge.GetPlayer(source)
    if not xPlayer then return false end
    return xPlayer.getAccount(accountName(account)).money >= amount
end

function Bridge.RemoveMoney(source, amount, account, reason)
    local xPlayer = Bridge.GetPlayer(source)
    if not xPlayer then return false end
    if not Bridge.HasMoney(source, amount, account) then return false end
    xPlayer.removeAccountMoney(accountName(account), amount, reason or 'fd-warehouse')
    return true
end

function Bridge.AddMoney(source, amount, account, reason)
    local xPlayer = Bridge.GetPlayer(source)
    if not xPlayer then return false end
    xPlayer.addAccountMoney(accountName(account), amount, reason or 'fd-warehouse')
    return true
end

function Bridge.GetJob(source)
    local xPlayer = Bridge.GetPlayer(source)
    if not xPlayer then return nil end
    local job = xPlayer.getJob()
    return { name = job.name, label = job.label, grade = job.grade, gradeLabel = job.grade_label }
end

function Bridge.IsAdmin(source)
    return IsPlayerAceAllowed(source, Config.Admin.permission) == true
end

function Bridge.HasPermission(source, permission)
    return IsPlayerAceAllowed(source, permission) == true
end

function Bridge.OnPlayerLoaded(callback)
    AddEventHandler('esx:playerLoaded', function(source) callback(source) end)
end

function Bridge.OnPlayerUnload(callback)
    AddEventHandler('esx:playerDropped', function(source) callback(source) end)
end
