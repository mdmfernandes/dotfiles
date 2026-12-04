--- https://clangd.llvm.org/

local cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=iwyu" }
if vim.env.CLANGD_QUERY_DRIVER then
    table.insert(cmd, "--query-driver=" .. vim.env.CLANGD_QUERY_DRIVER)
end

---@type vim.lsp.Config
return {
    cmd = cmd,
    init_options = {
        clangdFileStatus = true,
    },
}
