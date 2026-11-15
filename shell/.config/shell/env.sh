#!/usr/bin/env sh
# Shared environment variables and PATH configuration (loaded by both Zsh and Bash)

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
    eval "$(pyenv init -)"
fi

# NVM (Node Version Manager)
export NVM_DIR="$HOME/.nvm"
if [ -s "$NVM_DIR/nvm.sh" ]; then
    . "$NVM_DIR/nvm.sh"
fi
if [ -s "$NVM_DIR/bash_completion" ]; then
    . "$NVM_DIR/bash_completion"
fi

# Database clients (macOS Homebrew & custom installs)
if [ -n "${HOMEBREW_PREFIX:-}" ]; then
    path_prepend "$HOMEBREW_PREFIX/opt/mysql-client/bin"
    path_prepend "$HOMEBREW_PREFIX/opt/postgresql@18/bin"
fi
path_append "/usr/local/mysql-9.6.0-macos15-arm64/bin"

# Developer Tools & IDEs
path_prepend "$HOME/.antigravity-ide/antigravity-ide/bin"
path_prepend "$HOME/.opencode/bin"
path_append "$HOME/.lmstudio/bin"
path_append "$HOME/Library/Application Support/JetBrains/Toolbox/scripts"
path_append "$HOME/.local/share/JetBrains/Toolbox/scripts"
