--- https://github.com/microsoft/pyright

---@type vim.lsp.Config
return {
    cmd = { "pyright-langserver", "--stdio" },
    filetypes = { "python" },
    -- Without a root, pyright misses the src/ layout and the project's [tool.pyright] config (venv)
    root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", "pyrightconfig.json", ".git" },
    -- pyright reads `settings` (workspace/configuration), not `init_options`
    settings = {
        pyright = {
            -- See: https://docs.astral.sh/ruff/editors/setup/#neovim
            disableOrganizeImports = true, -- ruff organizes imports
        },
    },
}
