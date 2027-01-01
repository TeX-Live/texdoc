#!/usr/bin/env texlua

-- alias_test.lua: unit tests for texdoclib-alias.tlu
--
-- This file public domain.

kpse.set_program_name(arg[-1], 'texdoc')
local texdoc = require('texdoclib')
local M = texdoc.alias

-- testing setup
local ok = true
local function printf(fmt, ...) print(fmt:format(...)) end

-- pseudo config
texdoc.config.setup_config_and_alias({})

-- directive alias
do
    local test_cases = {
        -- {<line>, <original>, <target>, <score>}
        {'alias foo = bar', 'foo', 'bar', nil},
        {'alias(101) foo1 = bar1', 'foo1', 'bar1', 101},
    }

    for _, c in ipairs(test_cases) do
        M.confline_to_alias(c[1])
        res = M.get_patterns(c[2], false)

        if res[1].name ~= c[2] then
            printf('confline_to_alias(%q) should register %q but failed',
                c[1], c[2])
            ok = false
        end

        if res[2].name ~= c[3] then
            printf('confline_to_alias(%q) should register %q but failed',
                c[1], c[3])
            ok = false
        end

        if res[2].score ~= c[4] then
            printf('confline_to_alias(%q) should register %q with score %q but failed',
                c[1], c[3], c[4])
            ok = false
        end
    end
end

-- directive stopalias
do
    -- {<lines>, <keyword>, <expected pattern names>}
    local test_cases = {
        -- the original keyword always remains
        {{'stopalias baz'}, 'baz', {'baz'}},
        -- aliases defined after the directive are ignored
        {{'stopalias baz1', 'alias baz1 = qux1'}, 'baz1', {'baz1'}},
        -- aliases defined before the directive are preserved
        {{'alias baz2 = qux2', 'stopalias baz2', 'alias baz2 = quux2'},
            'baz2', {'baz2', 'qux2'}},
    }

    for _, c in ipairs(test_cases) do
        for _, line in ipairs(c[1]) do M.confline_to_alias(line) end
        local res = M.get_patterns(c[2])

        local names = {}
        for _, pat in ipairs(res) do table.insert(names, pat.name) end
        local actual = table.concat(names, ', ')
        local expected = table.concat(c[3], ', ')

        if actual ~= expected then
            printf('patterns for %q should be {%s} but got {%s}',
                c[2], expected, actual)
            ok = false
        end

        if not (res[1] and res[1].original) then
            printf('the first pattern for %q should be the original keyword',
                c[2])
            ok = false
        end
    end
end

if not ok then
    os.exit(1)
end

