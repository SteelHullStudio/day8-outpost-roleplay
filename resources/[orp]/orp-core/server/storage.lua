-- orp-core database bridge: talks to the standalone d8-mysql resource (SteelHullStudio/day8-mysql) when installed,
-- so every ORP resource can use exports['orp-core']:DbQuery(...) without coupling directly to a DB driver.
-- Falls back cleanly (DbReady() == false) on KVP-only servers.

local function mysql()
    local ok, exp = pcall(function() return exports['d8-mysql'] end)
    if ok and exp then return exp end
    return nil
end

local function isReady()
    local db = mysql()
    if not db then return false end
    local ok, r = pcall(function() return db:isReady() end)
    return ok and r == true
end

local function callDb(method, ...)
    local db = mysql()
    if not db then
        local args = { ... }
        local cb = type(args[#args]) == 'function' and args[#args] or nil
        if cb then cb(nil, 'd8-mysql resource is not running') end
        return
    end
    db[method](db, ...)
end

exports('DbReady', isReady)
exports('DbQuery', function(sql, params, cb) callDb('query', sql, params, cb) end)
exports('DbSingle', function(sql, params, cb) callDb('single', sql, params, cb) end)
exports('DbScalar', function(sql, params, cb) callDb('scalar', sql, params, cb) end)
exports('DbInsert', function(sql, params, cb) callDb('insert', sql, params, cb) end)
exports('DbUpdate', function(sql, params, cb) callDb('update', sql, params, cb) end)
exports('DbExecute', function(sql, params, cb) callDb('execute', sql, params, cb) end)
exports('DbTransaction', function(queries, cb) callDb('transaction', queries, cb) end)
