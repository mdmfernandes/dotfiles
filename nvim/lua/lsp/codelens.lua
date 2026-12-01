-- LSP code lenses
local C = {}

-- Neovim refreshes enabled code lenses itself
function C.setup(client, bufnr)
    if client:supports_method("textDocument/codeLens") then
        vim.lsp.codelens.enable(true, { bufnr = bufnr })
    end
end

return C
