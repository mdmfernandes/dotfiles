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

-- markdownlint: --config is the base config, a project's .markdownlint.* overrides it ("-" reads stdin)
lint.linters["markdownlint-cli2"].args = {
    "--config",
    repo .. "/.markdownlint.yaml",
    "-",
}

-- yamllint: a project's .yamllint wins, else ~/.config/yamllint/config (see README)

--------------------
-- Custom linters --
--------------------
-- SELint
lint.linters.selint = require("linters.selint")

-- Lint after reading or writing the file. When leaving insert mode, only run the linters that read the buffer
-- (stdin): the others (mypy, ansible-lint...) read the file on disk, which has not changed.
local lint_au = vim.api.nvim_create_augroup("LintGroup", { clear = true })
vim.api.nvim_create_autocmd({ "BufRead", "BufWritePost", "InsertLeave" }, {
    group = lint_au,
    callback = function(ev)
        lint.try_lint(nil, ev.event == "InsertLeave" and { filter = "stdin" } or nil)
    end,
})
