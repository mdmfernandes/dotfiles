--- https://github.com/automattic/harper

---@type vim.lsp.Config
return {
    filetypes = {
        "c",
        "cmake",
        "cpp",
        "cs",
        "dart",
        "gitcommit",
        "go",
        "haskell",
        "html",
        "kotlin",
        "java",
        "javascript",
        "lua",
        "mail",
        "markdown",
        "nix",
        "php",
        "python",
        "rst",
        "ruby",
        "rust",
        "scala",
        "sh",
        "swift",
        "text",
        "toml",
        "typescript",
        "typescriptreact",
        "typst",
        "zsh",
    },
    settings = {
        ["harper-ls"] = {
            userDictPath = vim.fn.expand("~/.config/harper-ls/dictionary.txt"),
            fileDictPath = vim.fn.expand("~/.config/harper-ls/file-dictionaries"),
            linters = {
                BoringWords = true,
                SentenceCapitalization = false,
                SpellCheck = false,
                ToDoHyphen = false,
            },
        },
    },
}
