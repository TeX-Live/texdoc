#!/usr/bin/env texlua

-- texdoclib_test.lua: unit tests for the overall behavior of texdoclib
--
-- This file public domain.

kpse.set_program_name(arg[-1], 'texdoc')

-- testing setup
local ok = true
local function printf(fmt, ...) print(fmt:format(...)) end

-- no global variables should be added
do
    local function table_keys(tab)
        local res = {}
        for k, _ in pairs(tab) do
            res[k] = true
        end
        return res
    end

    local before_req = table_keys(_ENV)
    local texdoc = require('texdoclib')
    local after_req = table_keys(_ENV)

    for k, _ in pairs(after_req) do
        if not before_req[k] then
            print('Added global variable: ' .. k)
            ok = false
        end
    end
end

-- load texdoclib for the tests below
local texdoc = require('texdoclib')

-- Are all submodules successfully loaded?
do
    local names = {
        'const',
        'util',
        'alias',
        'score',
        'config',
        'search',
        'view',
        'cli',
    }

    for _, name in pairs(names) do
        if type(texdoc[name]) ~= 'table' then
            printf('Table "texdoc.%s" does not exist.', name)
            ok = false
        end
    end
end

-- texdoc.const is read-only
if pcall(function() texdoc.const.version = 'foo' end) then
    print('Modifying texdoc.const should raise an error.')
    ok = false
end

if not ok then
    os.exit(1)
end
