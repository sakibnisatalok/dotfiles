# Load shared cross-OS environment variables & PATHs for login shells
if [ -f "$HOME/.config/shell/env.sh" ]; then
    source "$HOME/.config/shell/env.sh"
fi
