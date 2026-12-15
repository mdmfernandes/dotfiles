--- https://github.com/rust-lang/rust-analyzer

---@type vim.lsp.Config
return {
    -- Disable semantic tokens (a server capability, so it can't be turned off via client `capabilities`)
    on_init = function(client)
        client.server_capabilities.semanticTokensProvider = nil
    end,
    settings = {
        ["rust-analyzer"] = {
            -- Analyze `#[cfg(kani)]` code (Kani proofs). Replacing the list drops the defaults, so keep them.
            cargo = { cfgs = { "debug_assertions", "miri", "kani" } },
        },
    },
}
