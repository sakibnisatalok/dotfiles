#!/usr/bin/env bash
# Cross-platform GNU Stow installer for dotfiles (macOS Zsh & Ubuntu/Linux Bash)
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OS="$(uname -s)"
BACKUP_DIR="$HOME/.dotfiles_backup/$(date +%Y%m%d_%H%M%S)"

info() { printf '\033[1;34m[dotfiles]\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[ok]\033[0m       %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m     %s\n' "$*"; }

# 1. Ensure Homebrew is in PATH on macOS if installed
if [ "$OS" = "Darwin" ]; then
    if [ -x /opt/homebrew/bin/brew ]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [ -x /usr/local/bin/brew ]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
fi

# 2. Install GNU Stow if missing
if ! command -v stow >/dev/null 2>&1; then
    info "GNU Stow not found. Installing stow..."
    if [ "$OS" = "Darwin" ]; then
        if command -v brew >/dev/null 2>&1; then
            brew install stow
        else
            warn "Homebrew is not installed. Install Homebrew first (https://brew.sh) then re-run ./install.sh"
            exit 1
        fi
    elif [ "$OS" = "Linux" ]; then
        if command -v apt-get >/dev/null 2>&1; then
            sudo apt-get update && sudo apt-get install -y stow
        elif command -v dnf >/dev/null 2>&1; then
            sudo dnf install -y stow
        elif command -v pacman >/dev/null 2>&1; then
            sudo pacman -Sy --noconfirm stow
        else
            warn "Please install GNU Stow using your distribution's package manager."
            exit 1
        fi
    fi
fi

# 3. Ensure Oh My Zsh is present inside zsh/.oh-my-zsh when using Zsh
if [ "$OS" = "Darwin" ] || command -v zsh >/dev/null 2>&1; then
    if [ ! -f "$DOTFILES_DIR/zsh/.oh-my-zsh/oh-my-zsh.sh" ]; then
        info "Downloading Oh My Zsh into zsh/.oh-my-zsh..."
        git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$DOTFILES_DIR/zsh/.oh-my-zsh"
    fi
fi

# 4. Pre-create target subdirectories so Stow links files rather than folding entire folders
# If ~/.config/nvim was previously folded into a symlink, unlink it first
if [ -L "$HOME/.config/nvim" ]; then
    rm -f "$HOME/.config/nvim"
fi

mkdir -p "$HOME/.config/shell" \
         "$HOME/.config/zsh" \
         "$HOME/.config/nvim" \
         "$HOME/.config/zed" \
         "$HOME/.config/ghostty"

if [ "$OS" = "Darwin" ]; then
    mkdir -p "$HOME/Library/Application Support/com.mitchellh.ghostty" \
             "$HOME/.config/rex"
fi

# 5. Clean up legacy symlinks or back up conflicting default files in $HOME
backup_or_unlink() {
    local target="$HOME/$1"
    if [ -L "$target" ]; then
        # Remove existing symlink so Stow can cleanly re-link
        rm -f "$target"
    elif [ -e "$target" ]; then
        mkdir -p "$(dirname "$BACKUP_DIR/$1")"
        mv "$target" "$BACKUP_DIR/$1"
        warn "Backed up existing $target -> $BACKUP_DIR/$1"
    fi
}

# Remove obsolete envman link if present
if [ -L "$HOME/.config/envman" ]; then
    rm -f "$HOME/.config/envman"
fi

COMMON_TARGETS=(
    ".vimrc"
    ".tmux.conf"
    ".config/nvim/init.lua"
    ".config/nvim/lazy-lock.json"
    ".config/nvim/lua"
    ".config/zed/settings.json"
    ".config/zed/keymap.json"
    ".config/zed/extensions.json"
    ".config/zed/themes"
    ".config/ghostty/config"
    ".config/shell/env.sh"
    ".config/shell/aliases.sh"
)

for item in "${COMMON_TARGETS[@]}"; do
    backup_or_unlink "$item"
done

if [ "$OS" = "Darwin" ]; then
    for item in ".zshrc" ".zprofile" ".oh-my-zsh" ".config/zsh/completions" ".config/rex/init.lua" "Brewfile" "Library/Application Support/com.mitchellh.ghostty/config"; do
        backup_or_unlink "$item"
    done
else
    for item in ".bashrc" ".bash_profile"; do
        backup_or_unlink "$item"
    done
    if command -v zsh >/dev/null 2>&1; then
        for item in ".zshrc" ".zprofile" ".oh-my-zsh" ".config/zsh/completions"; do
            backup_or_unlink "$item"
        done
    fi
fi

# 6. Run GNU Stow
cd "$DOTFILES_DIR"

PACKAGES=(shell vim nvim tmux zed)

if [ "$OS" = "Darwin" ]; then
    PACKAGES+=(zsh homebrew ghostty rex)
    info "Stowing macOS packages: ${PACKAGES[*]}"
    stow -v -R -t "$HOME" "${PACKAGES[@]}"
else
    PACKAGES+=(bash)
    if command -v zsh >/dev/null 2>&1; then
        PACKAGES+=(zsh)
    fi
    info "Stowing Linux packages: ${PACKAGES[*]} ghostty"
    stow -v -R -t "$HOME" "${PACKAGES[@]}"
    stow -v -R --ignore='(^Library$|\.DS_Store)' -t "$HOME" ghostty
fi

# 7. Install captured fonts if not already present
if [ -d "$DOTFILES_DIR/fonts/files" ]; then
    if [ "$OS" = "Darwin" ]; then
        FONT_DEST="$HOME/Library/Fonts"
    else
        FONT_DEST="$HOME/.local/share/fonts"
    fi
    mkdir -p "$FONT_DEST"
    copied_fonts=0
    for font in "$DOTFILES_DIR/fonts/files/"*.ttf; do
        [ -f "$font" ] || continue
        fname="$(basename "$font")"
        if [ ! -e "$FONT_DEST/$fname" ]; then
            cp "$font" "$FONT_DEST/$fname"
            copied_fonts=$((copied_fonts + 1))
        fi
    done
    if [ "$copied_fonts" -gt 0 ]; then
        if [ "$OS" = "Linux" ] && command -v fc-cache >/dev/null 2>&1; then
            fc-cache -f "$FONT_DEST"
        fi
        ok "Installed $copied_fonts font(s) to $FONT_DEST"
    fi
fi

ok "Dotfiles successfully stowed! Run 'exec \$SHELL' to reload your terminal."
