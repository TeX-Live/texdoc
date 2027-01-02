#!/usr/bin/env texlua
-- best_results.lua: write the best search result for each query
--
-- This is an internal tool for "rake compare_results", and not a part of the
-- Texdoc distribution. Running all queries in a single process is much faster
-- than invoking Texdoc for each query.
--
-- Usage: texlua best_results.lua <query file> <output file>
-- Output format: <query> TAB <score> TAB <normalised name>, or only <query>
-- if no document is found.

local kpse = require 'kpse'
kpse.set_program_name(arg[-1], 'texdoc')

local texdoc = require 'texdoclib'

-- fuzzy search is disabled because its results are not always reproducible
texdoc.config.setup_config_and_alias({
    {'verbosity_level', '0', '-q'},
    {'fuzzy_level', '0', '-c fuzzy_level=0'},
    {'lang', 'en', '-c lang=en'},
})
texdoc.search.init_databases()

local output = assert(io.open(arg[2], 'w'))
for query in io.lines(arg[1]) do
    local best = texdoc.search.get_doclist(query)[1]
    if best then
        output:write(string.format('%s\t%.1f\t%s\n', query, best.score,
            best.normname))
    else
        output:write(query, '\n')
    end
end
output:close()
