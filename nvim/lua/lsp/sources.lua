-- LSP sources
local S = {}

-- Returns the sorted, comma-separated names of the LSP clients attached to the current buffer ("" if none)
function S.active_sources()
    local names = vim.iter(vim.lsp.get_clients({ bufnr = 0 }))
        :map(function(client)
            return client.name
        end)
        :totable()
    table.sort(names)
    return table.concat(names, ", ")
end

return S
