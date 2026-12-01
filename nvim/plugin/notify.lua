-- nvim-notify: https://github.com/rcarriga/nvim-notify
vim.pack.add({
    { src = "https://github.com/rcarriga/nvim-notify", name = "notify" },
})

require("notify").setup({
    -- render = "minimal",
    -- Colour the fade animation blends towards: theme.lua makes NotifyBackground transparent, so it has none
    background_colour = "#000000",
    minimum_width = 30,
    timeout = 2000,
})

vim.notify = require("notify")
