-- GitSigns: https://github.com/lewis6991/gitsigns.nvim
vim.pack.add({
    { src = "https://github.com/lewis6991/gitsigns.nvim", name = "gitsigns" },
})

require("gitsigns").setup({
    on_attach = function(bufnr)
        local gs = package.loaded.gitsigns

        local function buf_map(mode, target, source, opts)
            opts = opts or {}
            opts.buffer = bufnr
            vim.keymap.set(mode, target, source, opts)
        end

        -- Navigation
        buf_map("n", "[g", function()
            gs.nav_hunk("prev")
        end, { desc = "Goto previous git hunk" })
        buf_map("n", "]g", function()
            gs.nav_hunk("next")
        end, { desc = "Goto next git hunk" })

        -- Actions
        buf_map({ "n", "v" }, "<Leader>ga", gs.stage_hunk, { desc = "Git stage/unstage hunk" })
        buf_map({ "n", "v" }, "<Leader>gr", gs.reset_hunk, { desc = "Git reset hunk" })
        buf_map("n", "<Leader>gp", gs.preview_hunk, { desc = "Git preview hunk" })
        buf_map("n", "<Leader>gA", gs.stage_buffer, { desc = "Git stage buffer" })
        buf_map("n", "<Leader>gR", gs.reset_buffer, { desc = "Git reset buffer" })
        buf_map("n", "<Leader>gd", function()
            -- diffthis opens a gitsigns:// split; close it to toggle off
            for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
                if vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(win)):match("^gitsigns://") then
                    vim.api.nvim_win_close(win, true)
                    vim.cmd.diffoff()
                    return
                end
            end
            gs.diffthis()
        end, { desc = "Git toggle diff against index" })
        buf_map("n", "<Leader>gb", function()
            gs.blame_line({ full = true })
        end, { desc = "Git blame current line" })
        buf_map("n", "<Leader>gt", gs.preview_hunk_inline, { desc = "Git preview hunk inline" })

        -- Text objects
        buf_map({ "o", "x" }, "ig", gs.select_hunk, { desc = "Git select current hunk" })
    end,
    -- Git signs
    signs = {
        add = { text = "+" },
        change = { text = ">" },
        delete = { text = "-" },
        topdelete = { text = "^" },
        changedelete = { text = "<" },
        untracked = { text = "┆" },
    },
})

-- Repo-wide diff panel (global: works without a git buffer open)
vim.keymap.set("n", "<Leader>gD", "<Cmd>Gitsigns diff<CR>", { desc = "Git diff all changes" })
