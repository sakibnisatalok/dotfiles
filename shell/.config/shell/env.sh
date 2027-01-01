# Shared environment variables and PATH configuration (sourced by both Zsh and Bash)

# Guard against double-sourcing within the same shell process (e.g. .zprofile + .zshrc).
# Intentionally not exported so child shells still initialize shell functions (nvm, pyenv).
if [ -n "${_DOTFILES_ENV_LOADED:-}" ]; then
    return 0 2>/dev/null || exit 0
fi
_DOTFILES_ENV_LOADED=1

export PGPORT=5433

# Homebrew (macOS Apple Silicon, Intel Mac, or Linuxbrew)
if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
elif [ -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

path_prepend() {
    if [ -d "$1" ]; then
        case ":$PATH:" in
            *":$1:"*) ;;
            *) export PATH="$1:$PATH" ;;
        esac
    fi
}

path_append() {
    if [ -d "$1" ]; then
        case ":$PATH:" in
            *":$1:"*) ;;
            *) export PATH="$PATH:$1" ;;
        esac
    fi
}

# Standard user & local binaries
path_prepend "$HOME/.local/bin"
path_prepend "$HOME/bin"

# Go (Linux / macOS / webi locations)
path_prepend "/usr/local/go/bin"
path_prepend "$HOME/.local/opt/go/bin"
path_prepend "$HOME/go/bin"

# Pyenv
export PYENV_ROOT="$HOME/.pyenv"
path_prepend "$PYENV_ROOT/bin"
if command -v pyenv >/dev/null 2>&1; then
    if [ -n "${ZSH_VERSION:-}" ]; then
        eval "$(pyenv init - zsh)"
    elif [ -n "${BASH_VERSION:-}" ]; then
        eval "$(pyenv init - bash)"
    else
        eval "$(pyenv init -)"
    fi
fi

# NVM (Node Version Manager)
export NVM_DIR="$HOME/.nvm"
if [ -s "$NVM_DIR/nvm.sh" ]; then
    . "$NVM_DIR/nvm.sh"
fi
if [ -n "${BASH_VERSION:-}" ] && [ -s "$NVM_DIR/bash_completion" ]; then
    . "$NVM_DIR/bash_completion"
fi

# pnpm (macOS & Linux)
if [ "$(uname -s)" = "Darwin" ]; then
    export PNPM_HOME="$HOME/Library/pnpm"
else
    export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"
fi
path_prepend "$PNPM_HOME"
path_prepend "$PNPM_HOME/bin"

# Database clients & keg-only Homebrew tools
if [ -n "${HOMEBREW_PREFIX:-}" ]; then
    path_prepend "$HOMEBREW_PREFIX/opt/mysql-client/bin"
    path_prepend "$HOMEBREW_PREFIX/opt/postgresql@18/bin"
    path_prepend "$HOMEBREW_PREFIX/opt/trash-cli/bin"
fi
path_append "/usr/local/mysql-9.6.0-macos15-arm64/bin"

# Developer Tools & IDEs
path_prepend "$HOME/.antigravity-ide/antigravity-ide/bin"
path_prepend "$HOME/.opencode/bin"
path_append "$HOME/.lmstudio/bin"
path_append "$HOME/Library/Application Support/JetBrains/Toolbox/scripts"
path_append "$HOME/.local/share/JetBrains/Toolbox/scripts"
