# Dotfiles

Dotfiles for macOS and Ubuntu 22.04.

## Includes

- Zsh with Oh My Zsh, `clean` theme, `fzf`, and `zoxide`
- `cd` powered by `zoxide`; use `zi` for fzf-backed directory picking
- Neovim with `lazy.nvim` and the Xcode color theme
- Gradients for nvim and tmux statuslines
- tmux with vi keys, mouse support, sane pane/window bindings

## Install

Run:

```sh
./install.sh
```

By default, existing dotfile targets are left untouched. If a target already
exists, the installer exits and asks you to choose a replacement mode.

To move existing dotfiles to `~/.dotfiles-backup/<timestamp>/` before linking,
run:

```sh
./install.sh --backup
```

To replace existing dotfile targets without backing them up, run:

```sh
./install.sh --force
```

The installer installs dependencies, installs Oh My Zsh when missing, and links:

- `.zshrc` to `~/.zshrc`
- `.tmux.conf` to `~/.tmux.conf`
- `tmux/` to `~/.config/tmux`
- `nvim/` to `~/.config/nvim`

## Neovim Keybindings

Normal mode:

- `Option-Shift-Up`: copy current line up
- `Option-Shift-Down`: copy current line down
- `<A-k>`: move current line up
- `<A-j>`: move current line down

Visual mode:

- `Option-Shift-Up`: copy selection up
- `Option-Shift-Down`: copy selection down
- `<A-k>`: move selection up
- `<A-j>`: move selection down
