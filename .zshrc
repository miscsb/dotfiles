# Path additions shared by macOS and Ubuntu.
export PATH="$HOME/.local/bin:$PATH"

# Homebrew locations differ between Apple Silicon, Intel macOS, and Linuxbrew.
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
elif [ -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="clean"

plugins=(
  git
  zoxide
)

if [ -f "$ZSH/oh-my-zsh.sh" ]; then
  source "$ZSH/oh-my-zsh.sh"
fi

# fzf completion only. Do not source fzf key bindings, so C-r keeps zsh history search.
if command -v fzf >/dev/null 2>&1; then
  if [ -f /opt/homebrew/opt/fzf/shell/completion.zsh ]; then
    source /opt/homebrew/opt/fzf/shell/completion.zsh
  elif [ -f /usr/share/doc/fzf/examples/completion.zsh ]; then
    source /usr/share/doc/fzf/examples/completion.zsh
  fi
fi

# Make `cd` use zoxide's smart directory jumping. Use `zi` for fzf-backed cd.
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh --cmd cd)"
fi

export EDITOR="nvim"
export VISUAL="nvim"

alias vim="nvim"
alias ll="ls -lah"
alias gs="git status --short"

export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init - zsh)"
