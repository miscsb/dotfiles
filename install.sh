#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d%H%M%S)"
BACKUP_ENABLED=0
FORCE_ENABLED=0

log() {
  printf '\n==> %s\n' "$1"
}

usage() {
  cat <<EOF
Usage: ./install.sh [--backup] [--force]

Options:
  --backup    Move existing dotfiles to $HOME/.dotfiles-backup/<timestamp>/ before linking.
  --force     Replace existing dotfile targets without backing them up.
  -h, --help  Show this help message.

By default, existing dotfile targets are left untouched and the installer exits with an error.
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --backup)
      BACKUP_ENABLED=1
      ;;
    --force)
      FORCE_ENABLED=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n\n' "$1" >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

if [ "$BACKUP_ENABLED" -eq 1 ] && [ "$FORCE_ENABLED" -eq 1 ]; then
  printf 'Choose either --backup or --force, not both.\n' >&2
  exit 1
fi

ensure_homebrew() {
  if command -v brew >/dev/null 2>&1; then
    return
  fi

  log "Installing Homebrew"
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  elif [ -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
  fi
}

install_macos() {
  ensure_homebrew
  log "Installing macOS packages"
  brew install git zsh neovim tmux fzf zoxide
  "$(brew --prefix)"/opt/fzf/install --key-bindings --completion --no-update-rc || true
}

install_ubuntu() {
  log "Installing Ubuntu packages"
  sudo apt-get update
  sudo apt-get install -y software-properties-common
  sudo add-apt-repository -y universe
  sudo apt-get update
  sudo apt-get install -y curl git zsh tmux fzf zoxide libfuse2

  if ! command -v nvim >/dev/null 2>&1; then
    case "$(uname -m)" in
      x86_64|amd64)
        ;;
      *)
        printf 'Neovim AppImage install is only configured for x86_64 Linux. Install nvim manually for this architecture: %s\n' "$(uname -m)" >&2
        exit 1
        ;;
    esac

    log "Installing Neovim stable AppImage"
    mkdir -p "$HOME/.local/bin"
    curl -fsSL -o "$HOME/.local/bin/nvim" \
      https://github.com/neovim/neovim/releases/latest/download/nvim.appimage
    chmod +x "$HOME/.local/bin/nvim"
  fi
}

ensure_nvim_dirs() {
  local dir

  for dir in \
    "$HOME/.cache/nvim" \
    "$HOME/.local/share/nvim" \
    "$HOME/.local/state/nvim" \
    "$HOME/.local/state/nvim/shada"
  do
    mkdir -p "$dir"

    if [ ! -w "$dir" ]; then
      printf 'Neovim directory is not writable: %s\n' "$dir" >&2
      printf 'Fix ownership, then rerun: sudo chown -R "$USER" "%s"\n' "$dir" >&2
      exit 1
    fi
  done
}

backup_path() {
  local target="$1"

  if [ "$BACKUP_ENABLED" -ne 1 ]; then
    return
  fi

  if [ -e "$target" ] || [ -L "$target" ]; then
    mkdir -p "$BACKUP_DIR"
    mv "$target" "$BACKUP_DIR/"
  fi
}

link_path() {
  local source="$1"
  local target="$2"

  if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
    return
  fi

  if [ "$BACKUP_ENABLED" -ne 1 ] && [ "$FORCE_ENABLED" -ne 1 ] && { [ -e "$target" ] || [ -L "$target" ]; }; then
    printf 'Refusing to replace existing target without --backup or --force: %s\n' "$target" >&2
    exit 1
  fi

  backup_path "$target"
  if [ -e "$target" ] || [ -L "$target" ]; then
    rm -rf "$target"
  fi
  mkdir -p "$(dirname "$target")"
  ln -s "$source" "$target"
}

install_oh_my_zsh() {
  if [ -d "$HOME/.oh-my-zsh" ]; then
    return
  fi

  log "Installing Oh My Zsh"
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
}

ensure_zsh_login_shell() {
  local zsh_path

  if ! command -v chsh >/dev/null 2>&1 || ! command -v zsh >/dev/null 2>&1; then
    return
  fi

  if [ "$(basename "${SHELL:-}")" = "zsh" ]; then
    return
  fi

  zsh_path="$(command -v zsh)"

  if [ "$(uname -s)" = "Darwin" ] && ! grep -qx "$zsh_path" /etc/shells; then
    log "Registering $zsh_path in /etc/shells"
    printf '%s\n' "$zsh_path" | sudo tee -a /etc/shells >/dev/null
  fi

  log "Changing login shell to zsh"
  chsh -s "$zsh_path"
}

case "$(uname -s)" in
  Darwin)
    install_macos
    ;;
  Linux)
    if [ -f /etc/os-release ] && grep -qi 'ubuntu' /etc/os-release; then
      install_ubuntu
    else
      printf 'Unsupported Linux distribution. This installer targets Ubuntu 22.04.\n' >&2
      exit 1
    fi
    ;;
  *)
    printf 'Unsupported OS: %s\n' "$(uname -s)" >&2
    exit 1
    ;;
esac

install_oh_my_zsh

log "Linking dotfiles"
link_path "$DOTFILES_DIR/.zshrc" "$HOME/.zshrc"
link_path "$DOTFILES_DIR/.tmux.conf" "$HOME/.tmux.conf"
link_path "$DOTFILES_DIR/tmux" "$HOME/.config/tmux"
link_path "$DOTFILES_DIR/nvim" "$HOME/.config/nvim"
ensure_nvim_dirs

ensure_zsh_login_shell

log "Done"
if [ "$BACKUP_ENABLED" -eq 1 ]; then
  printf 'Backups, if any, were written to: %s\n' "$BACKUP_DIR"
elif [ "$FORCE_ENABLED" -eq 1 ]; then
  printf 'Backups were disabled. Existing dotfile targets were replaced because --force was used.\n'
else
  printf 'Backups were disabled. Existing dotfile targets were left untouched unless already linked correctly.\n'
fi
