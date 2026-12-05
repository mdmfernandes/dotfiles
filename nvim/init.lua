--   ____    ____  ________
--  |_   \  /   _||_   __  |
--    |   \/   |    | |_ \_|    Miguel Fernandes
--    | |\  /| |    |  _|       https://github.com/mdmfernandes/dotfiles
--   _| |_\/_| |_  _| |_
--  |_____||_____||_____|

-- Load core configurations
-- Experimental UI. Messages go to the msg window: with cmdheight=0, the default (cmdline) target expands repeated
-- messages into the pager and moves the cursor there.
require("vim._core.ui2").enable({ msg = { targets = "msg" } })
require("core.options")
require("core.mappings")
require("core.commands")
require("core.diagnostic")
require("core.filetype")
require("core.autocmd")

-- Load LSP
require("lsp")

-- Disable built-in plugins
-- ftplugin mappings may conflict with treesitter textobjects mappings
vim.g.no_plugin_maps = true
-- netrw: yazi is the file explorer; also stops its remote-path warnings
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
