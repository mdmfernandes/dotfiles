# Miguel's Dotfiles

Personal dotfiles for Linux development environment automation.

## Overview

Configurations for:

- **Zsh** - Shell with Starship prompt and plugins
- **Starship** - Cross-shell prompt with Nerd Font git status icons
- **Tmux** - Terminal multiplexer (inspired by [.tmux](https://github.com/gpakosz/.tmux))
- **Neovim** - Modern text editor with LSP and plugin management
- **Git** - Example config with diff, rebase and sorting defaults
- **Yazi** - Terminal file manager with plugins
- **Ghostty** - Modern terminal emulator
- **Hyprland** - Per-machine input settings, plus keybindings for Omarchy
- **GDB** - Debugger with pwndbg integration
- **Language Tools** - Linters, formatters, and type checkers

## Setup

Clone the repository and symlink each config into place, so edits in the repo apply right away:

```bash
git clone https://github.com/mdmfernandes/dotfiles.git ~/Projects/dotfiles
cd ~/Projects/dotfiles

ln -s "$PWD/nvim" ~/.config/nvim
ln -s "$PWD/yazi" ~/.config/yazi
ln -s "$PWD/starship/starship.toml" ~/.config/starship.toml
# Claude Code: also set "statusLine": {"type": "command", "command": "~/.claude/statusline.sh"} in ~/.claude/settings.json
ln -s "$PWD/claude/statusline.sh" ~/.claude/statusline.sh
mkdir -p ~/.config/tmux && ln -s "$PWD/tmux/tmux.conf" ~/.config/tmux/tmux.conf
# yamllint config for projects without their own (Neovim's linter uses it too)
mkdir -p ~/.config/yamllint && ln -s "$PWD/lang/yaml/yamllint.yaml" ~/.config/yamllint/config
ln -s "$PWD/zsh/zshenv" ~/.zshenv
mkdir -p ~/.config/zsh
ln -s "$PWD/zsh/zshrc" ~/.config/zsh/.zshrc
for f in aliases.zsh functions.zsh completions; do ln -s "$PWD/zsh/$f" ~/.config/zsh/$f; done

# With Hyprland: this machine's input settings (input.lua: generic touchpad; input.mac.lua: Apple keyboard and
# MacBook trackpad), loaded from ~/.config/hypr/input.lua
mkdir -p ~/.config/hypr && ln -s "$PWD/hypr/input.lua" ~/.config/hypr/input.lua

# Copied, not linked: fill in the [user] section afterwards
mkdir -p ~/.config/git && cp git/gitconfig.example ~/.config/git/config
```

Neovim installs its plugins on the first start, and tmux installs tpm and its plugins on the first start. Yazi
installs its plugins with `ya pkg install`.

On Omarchy, see [OMARCHY.md](OMARCHY.md) for what differs.

Zsh loads each plugin from the system packages (`/usr/share/zsh/plugins`, e.g. Arch's `zsh-autosuggestions`), or
else from a clone in `~/.local/share/zsh/plugins`. It gets fzf's key bindings from `fzf --zsh` (fzf >= 0.48), and
puts `~/.local/bin` on the `PATH`. Without the packages, clone them:

```bash
for p in zsh-autosuggestions zsh-completions zsh-history-substring-search zsh-syntax-highlighting; do
    git clone --depth 1 "https://github.com/zsh-users/$p" ~/.local/share/zsh/plugins/$p
done
git clone --depth 1 https://github.com/jeffreytse/zsh-vi-mode ~/.local/share/zsh/plugins/zsh-vi-mode
git clone --depth 1 https://github.com/junegunn/fzf ~/.local/share/fzf && ~/.local/share/fzf/install --bin
ln -s ~/.local/share/fzf/bin/fzf ~/.local/bin/fzf
```

Debian/Ubuntu ship bat and fd as `batcat` and `fdfind`: link them under their usual names:

```bash
mkdir -p ~/.local/bin
ln -s "$(command -v batcat)" ~/.local/bin/bat
ln -s "$(command -v fdfind)" ~/.local/bin/fd
```

## Fonts

For a better visual experience, use the [Fira Code Nerd
Font](https://github.com/ryanoasis/nerd-fonts/tree/master/patched-fonts/FiraCode) or the [JetBrains Mono Nerd
Font](https://github.com/ryanoasis/nerd-fonts/tree/master/patched-fonts/JetBrainsMono).

## Documentation

- **README.md**: general information of the repository
- **OMARCHY.md** - What differs on [Omarchy](https://omarchy.org), and its extra setup
- **AGENTS.md** - Guidelines for contributors working on the repository. Contains build/lint/test commands and code
  style guidelines

## Language Tools

The repository includes configurations for:

- **Python**: ruff, mypy
- **Lua**: stylua
- **Markdown**: markdownlint
- **YAML**: yamllint
- **Shell**: shellcheck

See `AGENTS.md` for usage instructions.

## Repository Structure

```text
.
├── README.md           # This file
├── OMARCHY.md         # Omarchy notes and setup
├── AGENTS.md           # Developer guidelines
├── nvim/               # Neovim configurations
├── tmux/               # Tmux configurations
├── zsh/                # Zsh configurations
├── git/                # Git configurations
├── gdb/                # GDB configurations
├── yazi/               # Yazi configurations
├── ghostty/            # Ghostty configurations
├── hypr/               # Hyprland input settings and Omarchy keybindings
├── starship/           # Starship prompt configuration
└── lang/               # Language-specific linting configs
```

## Customization

### Zsh Customization

Put machine-specific aliases and settings in `~/.config/zsh/custom.zsh` (not tracked in the repo).

Put the environment modules a machine needs (`module use`, `module load`) in `~/.config/zsh/modules.zsh`: it runs
before the aliases.

### Neovim Plugins

Plugins are managed by Neovim's built-in `vim.pack`: one file per plugin in `nvim/plugin/`, with versions pinned
in `nvim/nvim-pack-lock.json`.

### Tmux Plugins

Plugins are managed by [tpm](https://github.com/tmux-plugins/tpm). Put machine-specific settings in
`~/.config/tmux/tmux.conf.local` (not tracked in the repo).

The CPU/memory and network-bandwidth items are off by default. To show them in the status bar, add to
`tmux.conf.local`:

```tmux
set -g @bar-sysstat on   # CPU and memory
set -g @bar-network on   # network bandwidth
```

To change the accent colour (blue by default) or the last active window's colour (`colour248`), set `@accent-color` or
`@last-color` in `tmux.conf.local`, e.g. `set -g @accent-color yellow`.
To show an icon or text before the session name, set `@machine-label`,
e.g. `set -g @machine-label "󰒋 "`.

## License

Personal dotfiles - use/modify as needed.
