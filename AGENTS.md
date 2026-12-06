# AGENTS.md

## Overview

This is a personal dotfiles repository containing configurations for development tools. When working in this repository,
follow these guidelines to maintain consistency and quality.

## Build/Lint/Test Commands

This repository does not use traditional build systems or test suites since it contains configuration files. However,
use these commands to validate configurations:

### Linting

**Python:**

```bash
# Run ruff linter (configured in lang/python/pyproject.toml)
ruff check .

# Format Python files with ruff
ruff format .

# Check specific file
ruff check path/to/file.py
```

**Lua:**

```bash
# Format Lua files with stylua (configured in lang/lua/stylua.toml)
stylua nvim/**/*.lua
stylua yazi/**/*.lua
stylua hypr/**/*.lua
```

**YAML:**

```bash
# Lint YAML files with yamllint (configured in lang/yaml/yamllint.yaml)
yamllint .
```

**Markdown:**

```bash
# Lint Markdown files with markdownlint-cli2 (configured in lang/markdown/markdownlint.yaml, linked as .markdownlint.yaml)
markdownlint-cli2 "*.md"
```

**Shell Scripts:**

```bash
# Check shell scripts with shellcheck
shellcheck claude/statusline.sh
```

## Code Style Guidelines

### General

- **Formatting** (indentation, line length, line endings, encoding, whitespace): follow `.editorconfig`; formatters
  (e.g. `.stylua.toml` for Lua) take precedence for their languages
- **Comments**: Use `--` for Lua, `#` for shell/config files
- **One branch for every machine**: the configs run on Omarchy, other Arch desktops, Debian/Ubuntu servers and
  locked-down work machines. Check for the tool or file a feature needs (`exists wl-copy`, `[[ -r file ]]`,
  `if "command -v ..."` in tmux) rather than for Omarchy. Document Omarchy-only setup in `OMARCHY.md`

### Lua Style (Neovim, Yazi, Hyprland)

- Use module pattern with local table exports
- Example: `local M = {}` or `local U = {}` then `return M`
- Prefer local functions over global
- Use double quotes for strings (stylua preference)
- Clear section comments above code blocks
- Use `vim.api.nvim_` functions for Neovim API calls

```lua
-- Good example
local M = {}

local function helper()
    -- implementation
end

function M.setup(config)
    -- setup logic
end

return M
```

### Shell Script Style (Zsh, Bash)

- Shebang: `#!/bin/env bash` or `#!/bin/env zsh`
- Use functions for reusable code
- Check command existence before using: `if exists command; then`
- Use descriptive error messages with color codes
- Add header comments describing function purpose

```bash
# Good example
function example() {
    if exists jq; then
        jq -R 'split(".") | .[0],.[1] | @base64d | fromjson' <<< "$1"
    else
        echo -e '\e[31m`jq` is not installed and is required\e[0m'
        return 1
    fi
}
```

### Configuration File Organization

- Group related configurations in directories by tool
- Use example files: `.example` suffix for custom configs
- Reference URLs for complex configurations (e.g., plugins, themes)
- Keep configuration files focused and modular

### Naming Conventions

- Directories: lowercase tool names (e.g., `nvim`, `tmux`, `zsh`)

### Error Handling

- Always check for command existence before use
- Use helper functions like `exists` in shell scripts
- Provide fallback behavior when optional tools are missing
- Clear error messages for users

### Git Configuration

- Commit title max length: 60 characters
- Commit message max length: 72 characters
- `git/gitconfig.example` is copied (not symlinked) to `~/.config/git/config`, which holds the `[user]` section and
  anything tools like `gh` add; it rebases on pull (`pull.rebase = true`)

## Repository Structure

```text
.
├── README.md           # Documentation
├── OMARCHY.md          # Omarchy differences and setup
├── .editorconfig       # Editor configuration
├── .gitignore          # Git exclusions
├── nvim/               # Neovim configurations
├── tmux/               # Tmux configurations
├── zsh/                # Zsh configurations
├── git/                # Git configurations
├── gdb/                # GDB configurations
├── yazi/               # Yazi configurations
├── hypr/               # Hyprland input settings and Omarchy keybindings
├── omarchy/            # Omarchy shell plugins (bar widgets)
├── starship/           # Starship prompt configuration
├── claude/             # Claude Code status line
└── lang/               # Language-specific linter/formatter configs
```

## Tool-Specific Notes

### Neovim

- Plugins managed by the built-in `vim.pack`: one file per plugin in `nvim/plugin/`, pinned in `nvim/nvim-pack-lock.json`
- LSP configured in `nvim/lua/lsp/`, per-server settings in `nvim/after/lsp/`
- Format on save enabled with conform.nvim
- Linting on save enable with nvim-lint

### Zsh

- Starship prompt, configured in `starship/starship.toml` (symlinked to `~/.config/starship.toml`)
- Aliases in `aliases.zsh`
- Functions in `functions.zsh`
- Machine-specific configs in `~/.config/zsh/custom.zsh` (not in the repo)
- Machine-specific environment modules in `~/.config/zsh/modules.zsh` (not in the repo), sourced before the aliases
- ZDOTDIR set to `$HOME/.config/zsh`
- Plugins from the system packages (`/usr/share/zsh/plugins`) or else clones in `~/.local/share/zsh/plugins`,
  found by `zsh_plugin`

### Hyprland

- Each machine links one input file as `~/.config/hypr/input.lua`: `input.lua` (generic touchpad) or
  `input.mac.lua` (Apple keyboard, MacBook trackpad); both use only Hyprland's API
- `bindings.lua` uses Omarchy's `o` helpers, so it is only linked on Omarchy
- Other machine-specific files (`monitors.lua`) stay in `~/.config/hypr/` and are not in the repo

## Adding New Configurations

1. Create directory for tool in root
2. Add configuration files following naming conventions
3. Symlink it into place and add the `ln -s` line to the Setup section of README.md
4. Create/update language-specific linting config if needed
5. Update README.md if tool is user-facing

## Testing Changes

Since this is a dotfiles repository:

1. **Test in isolation**: Create temporary directory to test changes
2. **Lint**: Run appropriate linters for changed files
3. **Validate**: Run tool-specific validation commands
4. **Document**: Update README.md if adding/removing tools

## Common Patterns

### Checking for Tool Installation

```bash
if ! exists toolname; then
    echo "  [!] Tool not found. Please install..."
fi
```

### Installing Configuration Files

Symlink from the repo, so edits apply without copying:

```bash
mkdir -p "$HOME/.config/tool"
ln -s "$PWD/tool/config" "$HOME/.config/tool/config"
```

## References

- [Ruff documentation](https://docs.astral.sh/ruff/)
- [Stylua documentation](https://github.com/JohnnyMorganz/StyLua)
- [Yamllint documentation](https://yamllint.readthedocs.io/)
- [Neovim Lua guide](https://neovim.io/doc/user/lua.html)
