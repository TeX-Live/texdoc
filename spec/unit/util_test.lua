#!/usr/bin/env texlua

-- util_test.lua: unit tests for texdoclib-util.tlu
--
-- This file public domain.

kpse.set_program_name(arg[-1], 'texdoc')
local texdoc = require('texdoclib')
local M = texdoc.util

-- testing setup
local ok = true
local function printf(fmt, ...) print(fmt:format(...)) end

-- pseudo config
local pseudo_config = {
    {'zipext_list', 'zip,gz', '-x'},
}
texdoc.config.setup_config_and_alias(pseudo_config)

-- M.w32_path
do
    local test_cases = {
        -- {<arg>, <result on non-windows>, <result on windows>}
        {'foo', 'foo', 'foo'},
        {'foo/bar/baz', 'foo/bar/baz', 'foo\\bar\\baz'},
        {'foo\\bar\\baz', 'foo\\bar\\baz', 'foo\\bar\\baz'},
    }

    for _, c in ipairs(test_cases) do
        local res = M.w32_path(c[1])
        local ans = (os.type ~= 'windows') and c[2] or c[3]

        if res ~= ans then
            printf('w32_path(%q) should return %q but returned %q',
                c[1], ans, res)
            ok = false
        end
    end
end

-- M.path_parent
do
    local test_cases = {
        -- {<arg>, <result on non-windows>, <result on windows>}
        {'foo/bar', 'foo', 'foo'},
        {'foo/bar/baz', 'foo/bar', 'foo/bar'},
        {'foo\\bar', '', 'foo'},
        {'foo\\bar\\baz', '', 'foo\\bar'},
    }

    for _, c in ipairs(test_cases) do
        local res = M.path_parent(c[1]) or ''
        local ans = (os.type ~= 'windows') and c[2] or c[3]

        if res ~= ans then
            printf('path_parent(%q) should return %q but returned %q',
                c[1], ans, res)
            ok = false
        end
    end
end

-- M.parse_zip
do
    local test_cases = {
        -- {<arg>, <result>}
        {'foo.zip', 'foo'},
        {'foo.txt', 'foo.txt'},
    }

    for _, c in ipairs(test_cases) do
        local res = M.parse_zip(c[1])

        if res ~= c[2] then
            printf('parse_zip(%q) should return %q but returned %q',
                c[1], c[2], res)
            ok = false
        end
    end
end

-- M.get_ext
do
    local test_cases = {
        -- {<arg>, <result>}
        {'foo.txt', 'txt'},
        {'bar.pdf', 'pdf'},
        {'baz', ''},
    }

    for _, c in ipairs(test_cases) do
        local res = M.get_ext(c[1])

        if res ~= c[2] then
            printf('get_ext(%q) should return %q but returned %q',
                c[1], c[2], res)
            ok = false
        end
    end
end

-- M.get_ext with the special value "*" in ext_list
do
    local test_cases = {
        -- {<arg>, <result>}
        {'ab.pdf', 'pdf'},
        {'manual.pdf', 'pdf'},
        {'foo.bar.xyz', 'xyz'},
        {'foo.txt.gz', 'txt'},
        {'dir.d/manual.pdf', 'pdf'},
        {'dir.d/README', ''},
        {'baz', ''},
    }

    -- config items cannot be overwritten, so replace the accessor temporarily
    local get_value = texdoc.config.get_value
    texdoc.config.get_value = function(key)
        if key == 'ext_list' then return {'*'} end
        return get_value(key)
    end

    for _, c in ipairs(test_cases) do
        local res = M.get_ext(c[1])

        if res ~= c[2] then
            printf('get_ext(%q) with "*" should return %q but returned %q',
                c[1], c[2], res)
            ok = false
        end
    end

    texdoc.config.get_value = get_value
end

if not ok then
    os.exit(1)
end
