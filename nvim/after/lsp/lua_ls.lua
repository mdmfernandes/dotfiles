--- https://github.com/LuaLS/lua-language-server

-- Project-specific settings (runtime, library, globals) live in each project's .luarc.json,
-- e.g. nvim/.luarc.json and yazi/.luarc.json. Formatting is done by stylua (conform).
---@type vim.lsp.Config
return {
    settings = {
        Lua = {
            completion = {
                callSnippet = "Replace",
            },
            format = {
                enable = false,
            },
        },
    },
}
