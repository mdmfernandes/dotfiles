-- harpoon: https://github.com/ThePrimeagen/harpoon
vim.pack.add({
    { src = "https://github.com/theprimeagen/harpoon", version = "harpoon2", name = "harpoon" },
    { src = "https://github.com/nvim-lua/plenary.nvim" },
})

-- Require and set up harpoon on the first key press
local harpoon
local function list()
    if not harpoon then
        harpoon = require("harpoon")
        harpoon.setup({
            settings = {
                save_on_toggle = true,
            },
        })
    end
    return harpoon:list()
end

-- Key Mappings
vim.keymap.set("n", "<Leader>H", function()
    list():add()
    vim.notify(string.format("File marked as '%s'", list():length()), vim.log.levels.INFO)
end, { desc = "Harpoon mark current file" })
vim.keymap.set("n", "<Leader>h", function()
    local l = list()
    harpoon.ui:toggle_quick_menu(l)
end, { desc = "Harpoon toggle quick menu" })
vim.keymap.set("", "<C-h>", function()
    list():prev()
end, { desc = "Harpoon goto pevious marker" })
vim.keymap.set("", "<C-l>", function()
    list():next()
end, { desc = "Harpoon goto next marker" })

-- Navigate windows
for i = 1, 9 do
    vim.keymap.set("n", string.format("<Leader>%s", i), function()
        list():select(i)
    end, { desc = string.format("Harpoon navigate to marker %d", i) })
end
