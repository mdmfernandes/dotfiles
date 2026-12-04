-- nvim-lint: https://github.com/mfussenegger/nvim-lint
vim.pack.add({
    { src = "https://github.com/mfussenegger/nvim-lint", name = "lint" },
})

local lint = require("lint")

-- Linters
lint.linters_by_ft = {
    ansible = { "ansible_lint" },
    bitbake = { "oelint-adv" },
    dockerfile = { "hadolint" },
    markdown = { "markdownlint-cli2" },
    python = { "mypy" },
    -- sh = { "shellcheck" }, -- bashls (LSP) uses shellcheck for linting
    yaml = { "yamllint" },
    selinux = { "selint" },
}

---------------------
-- Linters options --
---------------------
-- The repo's root config symlinks (~/.config/nvim links to <repo>/nvim)
local repo = vim.fs.dirname(vim.fn.resolve(vim.fn.stdpath("config")))

-- markdownlint - the name of the config needs to be .markdownlint.yaml or .markdownlint.json
lint.linters["markdownlint-cli2"].args = {
    "--config",
    repo .. "/.markdownlint.yaml",
    "--",
}

-- yamllint
lint.linters.yamllint.args = {
    "--config-file",
    repo .. "/.yamllint.yaml",
    "--format",
    "parsable",
    "-",
}

-- oelint-adv
-- require("lint.linters.oelint-adv").cmd = "oelint.sh"

--------------------
-- Custom linters --
--------------------
-- SELint
lint.linters.selint = require("linters.selint")

-- Try to lint after reading the file into the buffer, after writing the file,
-- when leaving insert mode.
local lint_au = vim.api.nvim_create_augroup("LintGroup", { clear = true })
vim.api.nvim_create_autocmd({ "BufRead", "BufWritePost", "InsertLeave" }, {
    group = lint_au,
    callback = function()
        lint.try_lint()
    end,
})
