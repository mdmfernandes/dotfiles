-- Theme
-- On Omarchy, follow the system theme: read the current theme's `neovim.lua` (a lazy.nvim spec), install its
-- colorscheme plugin with vim.pack, and reload it whenever the theme changes (`omarchy theme set`).
-- Elsewhere, fall back to Catppuccin: https://github.com/catppuccin/nvim
vim.pack.add({
    { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
    { src = "https://github.com/nvim-tree/nvim-web-devicons" },
})

local OMARCHY_STATE = vim.fs.normalize("~/.local/state/omarchy/current")
local OMARCHY_SPEC = OMARCHY_STATE .. "/theme/neovim.lua"

-- Make the background transparent when following Omarchy (matches Omarchy's default Neovim look)
local TRANSPARENT = true

local FALLBACK = { colorscheme = "catppuccin-nvim", plugins = { { [1] = "catppuccin/nvim", name = "catppuccin" } } }

-- Options merged into specific plugins' setup(), keyed by Lua module name
local EXTRA_OPTS = {
    catppuccin = {
        flavour = "mocha",
        integrations = {
            blink_cmp = true,
            fidget = true,
            gitsigns = true,
            harpoon = true,
            mason = true,
            notify = true,
        },
    },
}

local TRANSPARENT_GROUPS = {
    "Normal",
    "NormalFloat",
    "NormalNC",
    "FloatBorder",
    "Pmenu",
    "Terminal",
    "EndOfBuffer",
    "FoldColumn",
    "Folded",
    "SignColumn",
    "LineNr",
    "CursorLineNr",
    "StatusLine",
    "StatusLineNC",
    "TelescopeBorder",
    "TelescopeNormal",
    "TelescopePromptBorder",
    "TelescopePromptTitle",
    "NotifyBackground",
    "NotifyINFOBody",
    "NotifyERRORBody",
    "NotifyWARNBody",
    "NotifyTRACEBody",
    "NotifyDEBUGBody",
    "NotifyINFOTitle",
    "NotifyERRORTitle",
    "NotifyWARNTitle",
    "NotifyTRACETitle",
    "NotifyDEBUGTitle",
    "NotifyINFOBorder",
    "NotifyERRORBorder",
    "NotifyWARNBorder",
    "NotifyTRACEBorder",
    "NotifyDEBUGBorder",
}

local loaded_modules = {} -- Lua modules of the active theme plugin, unloaded before a reload

-- Parse Omarchy's lazy.nvim theme spec into { colorscheme = string, plugins = { spec, ... } }
local function read_omarchy_theme()
    if vim.fn.filereadable(OMARCHY_SPEC) == 0 then
        return nil
    end

    local ok, specs = pcall(dofile, OMARCHY_SPEC)
    if not ok or type(specs) ~= "table" then
        vim.notify("Failed to read Omarchy theme: " .. tostring(specs), vim.log.levels.WARN)
        return nil
    end
    if type(specs[1]) == "string" then
        specs = { specs }
    end

    local theme = { plugins = {} }
    for _, spec in ipairs(specs) do
        if spec[1] == "LazyVim/LazyVim" then
            theme.colorscheme = spec.opts and spec.opts.colorscheme
        elseif type(spec[1]) == "string" then
            table.insert(theme.plugins, spec)
        end
    end

    return theme.colorscheme and theme or nil
end

-- Convert a lazy.nvim spec (and its dependencies) to vim.pack specs
local function to_pack_specs(spec, out)
    out = out or {}
    for _, dep in ipairs(spec.dependencies or {}) do
        to_pack_specs(type(dep) == "string" and { dep } or dep, out)
    end
    table.insert(out, {
        src = "https://github.com/" .. spec[1],
        name = spec.name or spec[1]:match("[^/]+$"),
        version = spec.branch or spec.tag or spec.commit,
    })
    return out
end

-- Guess a plugin's main Lua module the same way lazy.nvim roughly does (e.g. "tokyonight.nvim" -> "tokyonight")
local function main_module(spec)
    if spec.main then
        return spec.main
    end
    local name = spec.name or spec[1]:match("[^/]+$")
    local candidates = {
        name,
        (name:gsub("[-_.]n?e?o?vim$", "")),
        (name:gsub("^n?vim[-_.]", "")),
    }
    for _, mod in ipairs(candidates) do
        if vim.loader.find(mod)[1] then
            return mod
        end
    end
end

local function setup_plugin(spec)
    local mod = main_module(spec)
    local opts = vim.tbl_deep_extend("force", mod and EXTRA_OPTS[mod] or {}, spec.opts or {})

    if mod then
        loaded_modules[mod] = true
    end

    if type(spec.config) == "function" then
        spec.config(spec, opts)
    elseif mod and (spec.opts or spec.config == true or EXTRA_OPTS[mod]) then
        local ok, plugin = pcall(require, mod)
        if ok and type(plugin) == "table" and type(plugin.setup) == "function" then
            plugin.setup(opts)
        end
    end
end

local function apply(theme)
    local pack_specs = {}
    for _, spec in ipairs(theme.plugins) do
        to_pack_specs(spec, pack_specs)
    end
    vim.pack.add(pack_specs, { confirm = false })

    for _, spec in ipairs(theme.plugins) do
        local ok, err = pcall(setup_plugin, spec)
        if not ok then
            vim.notify("Theme setup failed: " .. err, vim.log.levels.WARN)
        end
    end

    local ok, err = pcall(vim.cmd.colorscheme, theme.colorscheme)
    if not ok then
        vim.notify("Failed to load colorscheme: " .. err, vim.log.levels.WARN)
    end
end

-- Clear the previous theme's highlights and cached modules so the new one applies cleanly
local function reset()
    vim.cmd("highlight clear")
    if vim.fn.exists("syntax_on") == 1 then
        vim.cmd("syntax reset")
    end
    vim.o.background = "dark"

    for mod in pairs(loaded_modules) do
        for name in pairs(package.loaded) do
            if name == mod or vim.startswith(name, mod .. ".") then
                package.loaded[name] = nil
            end
        end
    end
    loaded_modules = {}
end

local omarchy_theme = read_omarchy_theme()

if omarchy_theme and TRANSPARENT then
    vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("OmarchyTransparency", { clear = true }),
        callback = function()
            for _, name in ipairs(TRANSPARENT_GROUPS) do
                local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
                hl.bg = nil
                vim.api.nvim_set_hl(0, name, hl)
            end
        end,
    })
end

apply(omarchy_theme or FALLBACK)

-- Hot-reload when Omarchy switches themes (it rewrites `theme.generation` on every `omarchy theme set`)
if omarchy_theme then
    local watcher = vim.uv.new_fs_event()
    local debounce = vim.uv.new_timer()

    if watcher and debounce then
        watcher:start(OMARCHY_STATE, {}, function(err, filename)
            if err or filename ~= "theme.generation" then
                return
            end
            debounce:start(
                200,
                0,
                vim.schedule_wrap(function()
                    local theme = read_omarchy_theme()
                    if theme then
                        reset()
                        apply(theme)
                        vim.cmd("redraw!")
                    end
                end)
            )
        end)

        vim.api.nvim_create_autocmd("VimLeavePre", {
            callback = function()
                watcher:stop()
                debounce:stop()
            end,
        })
    end
end
