--- https://github.com/golang/tools/tree/master/gopls

---@type vim.lsp.Config
return {
    -- https://github.com/golang/tools/blob/master/gopls/doc/settings.md
    settings = {
        gopls = {
            gofumpt = true,
            -- Code lenses off by default (generate, tidy, upgrade_dependency and vendor are on already)
            codelenses = {
                run_govulncheck = true,
                test = true,
            },
            -- Enable all inlay hints
            hints = {
                assignVariableTypes = true,
                compositeLiteralFields = true,
                compositeLiteralTypes = true,
                constantValues = true,
                functionTypeParameters = true,
                parameterNames = true,
                rangeVariableTypes = true,
            },
            -- Analyzers off by default that are worth enabling
            -- See: https://github.com/golang/tools/blob/master/gopls/doc/analyzers.md
            analyses = {
                unusedvariable = true,
                useany = true,
            },
            staticcheck = true,
        },
    },
}
