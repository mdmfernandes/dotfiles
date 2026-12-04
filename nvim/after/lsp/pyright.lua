--- https://github.com/microsoft/pyright

---@type vim.lsp.Config
return {
    -- pyright reads `settings` (workspace/configuration), not `init_options`
    settings = {
        pyright = {
            -- See: https://docs.astral.sh/ruff/editors/setup/#neovim
            disableOrganizeImports = true, -- ruff organizes imports
        },
    },
}
