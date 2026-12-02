-- Editor options
local o = vim.opt

-------------
-- General --
-------------
o.mouse = "" -- disable mouse
o.updatetime = 100 -- Refresh time
o.history = 50 -- Command line history
o.clipboard = "unnamedplus" -- Sync with system clipboard
if vim.env.SSH_CONNECTION then
    local osc52 = require("vim.ui.clipboard.osc52")
    -- Copy via OSC 52; paste from nvim's own register, since many terminals don't answer OSC 52 reads
    local function paste()
        return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
    end
    vim.g.clipboard = {
        name = "OSC 52 (copy only)",
        copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
        paste = { ["+"] = paste, ["*"] = paste },
    }
end
-- Better buffer splitting
o.splitright = true
o.splitbelow = true
o.completeopt = { "menu", "menuone", "noselect" }

-------------
-- Display --
-------------
-- o.termguicolors = true -- GUI colors (automatically detected since Neovim 0.10.0)
o.showcmd = true -- Show commands on bottom right corner (default). Disable if slow
o.number = true
o.relativenumber = true
o.scrolloff = 10 -- Show at least 10 lines above/below the cursor
-- o.smoothscroll = true -- Scroll by screen lines instead of text lines
o.cursorline = true
o.signcolumn = "yes"
o.showmatch = true -- When a bracket is inserted, briefly jump to the matching one
o.cmdheight = 0 -- Don't show the cmdline

-- Empty characters
-- o.list = true
--o.listchars = "eol:¬"

------------
-- Editor --
------------
-- Indentation
o.tabstop = 4
o.softtabstop = 4
o.shiftwidth = 4
o.shiftround = true
o.expandtab = true
-- Line wrapping
o.wrap = true
o.linebreak = true
o.showbreak = "▶"
-- Text width
o.textwidth = 120 -- Default
o.colorcolumn = "+1"

------------
-- Search --
------------
o.ignorecase = true
o.smartcase = true
o.hlsearch = true
o.incsearch = true
o.inccommand = "nosplit" -- Live highlight substitutions

-------------------
-- Swap & Backup --
-------------------
o.backup = false
o.undofile = true
o.swapfile = false

--------------------
-- Spell Checking --
--------------------
o.spell = true
o.spelllang = "en"
o.spellsuggest = "10"
