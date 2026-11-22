# Path to your Oh My Zsh installation
export ZSH="$HOME/.oh-my-zsh"

# Custom zsh completions (e.g., _docker, _kubectl)
if [ -d "$HOME/.config/zsh/completions" ]; then
    fpath=("$HOME/.config/zsh/completions" $fpath)
fi

ZSH_THEME="robbyrussell"
plugins=(git)

if [ -f "$ZSH/oh-my-zsh.sh" ]; then
    source "$ZSH/oh-my-zsh.sh"
fi

# Load shared cross-OS environment variables & PATHs
if [ -f "$HOME/.config/shell/env.sh" ]; then
    source "$HOME/.config/shell/env.sh"
fi

# Load shared cross-OS aliases & functions
if [ -f "$HOME/.config/shell/aliases.sh" ]; then
    source "$HOME/.config/shell/aliases.sh"
fi

# Zsh-specific tool integrations (zoxide underneath 'cd')
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init --cmd cd zsh)"
fi

if command -v but >/dev/null 2>&1; then
    eval "$(but completions zsh)"
fi

# Network check (macOS built-in network quality & responsiveness test)
alias netc='networkQuality -v'

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  ":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end


