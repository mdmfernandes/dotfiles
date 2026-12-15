-- LSP configuration

vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("LspGroup", { clear = true }),
    callback = function(ev)
        -- Get client
        local client = vim.lsp.get_client_by_id(ev.data.client_id)

        -- If there's no client, return
        if not client then
            vim.notify("No LSP clients are attached", vim.log.levels.INFO)
            return
        end

        -- Get current buffer
        local bufnr = ev.buf

        -- Hover comes from Pyright, not ruff (https://docs.astral.sh/ruff/editors/setup/#neovim)
        if client.name == "ruff" then
            client.server_capabilities.hoverProvider = false
        end

        -- Key mappings
        require("lsp.mappings").setup(client, bufnr)

        -- Highlight code on hover
        require("lsp.highlighter").setup(client, bufnr)

        --  Code lenses
        require("lsp.codelens").setup(client, bufnr)

        -- Code context (navic)
        if client.server_capabilities.documentSymbolProvider then
            require("nvim-navic").attach(client, bufnr)
        end

        -- User commands
        require("lsp.commands").setup(client, bufnr)
    end,
})

-- Inlay hints for every buffer whose server supports them (toggle with <Leader>th)
vim.lsp.inlay_hint.enable(true)

-- Enable LSP servers
vim.lsp.enable({
    "asm_lsp",
    "bashls",
    "clangd",
    "gopls",
    "harper_ls",
    "jsonls",
    "just",
    "lua_ls",
    "pyright",
    "ruff",
    "rust_analyzer",
    "yamlls",
})
