#!/usr/bin/env texlua

-- config_test.lua: unit tests for texdoclib-config.tlu
--
-- This file public domain.

kpse.set_program_name(arg[-1], 'texdoc')
local texdoc = require('texdoclib')
local M = texdoc.config

-- testing setup
local ok = true
local function printf(fmt, ...) print(fmt:format(...)) end

-- M.set_config_element
do
    local test_cases = {
        -- {<key>, <value>, <result>}
        {'interact_switch', 'true', true},
        {'machine_switch', 'false', false},
        {'lastfile_switch', 'yes', nil},
        {'fuzzy_level', '5', 5},
        {'max_lines', 'foo', nil},
        {'mode', 'list', 'list'},
        {'unknown_item', 'foo', nil},
        -- already set above, so the values are kept
        {'fuzzy_level', '7', 5},
        {'machine_switch', 'true', false},
    }

    for _, c in ipairs(test_cases) do
        M.set_config_element(c[1], c[2], {src='cl', name='-x'})
        local res = M.get_value(c[1])

        if res ~= c[3] then
            printf('%s should be %s after setting %q but got %s',
                c[1], tostring(c[3]), c[2], tostring(res))
            ok = false
        end
    end
end

-- M.set_config_element for lists
do
    M.set_config_element('suffix_list', 'foo, bar ,,baz', {src='cl', name='-x'})
    local res = table.concat(M.get_value('suffix_list'), '|')

    if res ~= 'foo|bar||baz' then
        printf('suffix_list should be "foo|bar||baz" but got %q', res)
        ok = false
    end
    if M.get_value('suffix_list_inv')['baz'] ~= 4 then
        print('suffix_list_inv should hold the positions of the elements')
        ok = false
    end
end

if not ok then
    os.exit(1)
end
