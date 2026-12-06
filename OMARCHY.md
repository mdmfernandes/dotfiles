# Omarchy

The same configs run on [Omarchy](https://omarchy.org) and elsewhere: each feature checks for the tool or file it
needs, so there is no Omarchy switch. This file lists what differs on Omarchy and the extra setup it takes. Follow
the [README](README.md) setup, with the changes below.

## Setup

```bash
cd ~/Projects/dotfiles

# Zsh plugins from the Arch packages, and zsh-vi-mode from the AUR (or cloned, as in the README)
sudo pacman -S --needed zsh-autosuggestions zsh-completions zsh-history-substring-search zsh-syntax-highlighting
yay -S zsh-vi-mode

# Hyprland keybindings (they use the `o` helpers from Omarchy's Hyprland config, so they need Omarchy)
ln -s "$PWD/hypr/bindings.lua" ~/.config/hypr/bindings.lua

# Zen profile for the scratchpad browser on SUPER+ALT+B
zen-browser --CreateProfile scratch

# Bar widget that shows while the scratchpad is open
ln -s "$PWD/omarchy/plugins/mdmfernandes.scratchpad" ~/.config/omarchy/plugins/mdmfernandes.scratchpad
omarchy plugin enable mdmfernandes.scratchpad --section left
```

## What differs

- **Neovim** follows the Omarchy theme: `nvim/plugin/theme.lua` reads the current theme's `neovim.lua`, installs
  its colorscheme with `vim.pack`, and reloads it on `omarchy theme set`. Without Omarchy, it uses Catppuccin.
- **Zsh** loads its plugins from `/usr/share/zsh/plugins`, completes the `omarchy` dispatcher (`zsh/completions/_omarchy`)
  and hides the `omarchy-*` commands from completion, sets `BROWSER` to `omarchy-launch-browser`, copies with
  `wl-copy`, and confirms `gwr` with `gum`.
- **Tmux** binds `prefix ?` to Omarchy's searchable keybindings popup. The CPU/memory item is best left off, as
  Omarchy's top bar shows it; turn on the network item in `~/.config/tmux/tmux.conf.local` if wanted
  (`set -g @bar-network on`).
- **Hyprland** loads `~/.config/hypr/bindings.lua` and `~/.config/hypr/input.lua` on top of Omarchy's defaults
  (`/usr/share/omarchy/default/hypr/`). Other machine-specific files (`monitors.lua`) stay in `~/.config/hypr/` and
  are not in the repo.
- **Bar** shows a layers icon after the workspaces while the scratchpad (`special:scratchpad`) is open on that
  monitor; clicking it hides the scratchpad. The plugin is in `omarchy/plugins/mdmfernandes.scratchpad/`.

## Neovim plugin lock

Each Omarchy theme you switch to adds its colorscheme plugin to `nvim/nvim-pack-lock.json`. Those entries only
matter to this machine: leave them out of commits.
