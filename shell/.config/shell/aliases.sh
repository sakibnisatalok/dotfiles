# Shared aliases and shell functions (sourced by both Zsh and Bash)

# Reload / edit shell config depending on current running shell
if [ -n "${ZSH_VERSION:-}" ]; then
    alias rc='nano ~/.zshrc'
elif [ -n "${BASH_VERSION:-}" ]; then
    alias rc='nano ~/.bashrc'
fi

# Ghostty config shortcut (XDG path stowed on both macOS and Linux)
alias ghrc='nvim "$HOME/.config/ghostty/config"'

# C++ competitive programming helper
alias cpprun="g++ main.cpp -o main && ./main < input.txt > output.txt"

# System Power Control Aliases (macOS & Linux compatible)
alias sdown='sudo shutdown -h now'
alias sreboot='sudo shutdown -r now'
alias scancel='sudo killall shutdown 2>/dev/null || sudo shutdown -c'

if [ "$(uname -s)" = "Darwin" ]; then
    alias ssleep='sudo shutdown -s now'
else
    alias ssleep='systemctl suspend'
fi

sdin() {
    if [ -z "${1:-}" ]; then
        echo "Error: Please specify the number of minutes. (Example: sdin 30)"
        return 1
    fi
    sudo shutdown -h "+$1"
}

sdat() {
    if [ -z "${1:-}" ]; then
        echo "Error: Please specify the time in HH:MM format. (Example: sdat 23:30)"
        return 1
    fi
    sudo shutdown -h "$1"
}

# ------------------------------------------------------------------------------
# Modern CLI replacements: eza (ls), bat (cat), yazi (y)
# ------------------------------------------------------------------------------

# Remove any Oh My Zsh / distro default 'ls' alias before defining function
unalias ls 2>/dev/null || true

ls() {
    if ! command -v eza >/dev/null 2>&1; then
        command ls "$@"
        return
    fi

    local args=()
    while [ $# -gt 0 ]; do
        case "$1" in
            -tree)
                args+=(--tree)
                ;;
            -dir|-dirs)
                args+=(--only-dirs)
                ;;
            -file|-files)
                args+=(--only-files)
                ;;
            -depth)
                shift
                if [ $# -gt 0 ]; then
                    args+=(--level="$1")
                fi
                ;;
            -depth=*)
                args+=(--level="${1#-depth=}")
                ;;
            -long)
                args+=(--long --git --header)
                ;;
            -one)
                args+=(--oneline)
                ;;
            -all)
                args+=(--all)
                ;;
            -gi)
                args+=(--git-ignore)
                ;;
            -size)
                args+=(--sort=size)
                ;;
            -time)
                args+=(--sort=modified)
                ;;
            -rev)
                args+=(--reverse)
                ;;
            *)
                args+=("$1")
                ;;
        esac
        shift
    done

    if [ ${#args[@]} -gt 0 ]; then
        eza --icons=auto --group-directories-first "${args[@]}"
    else
        eza --icons=auto --group-directories-first
    fi
}

# Quick shortcuts built on the ls() function above
alias ll='ls -long -all'
alias la='ls -all'
alias lt='ls -tree -depth 2'
alias ld='ls -dir'
alias lf='ls -file'
alias l1='ls -one'

# Replace cat with bat (macOS: bat, Ubuntu: batcat)
if command -v bat >/dev/null 2>&1; then
    alias cat='bat --paging=never'
elif command -v batcat >/dev/null 2>&1; then
    alias cat='batcat --paging=never'
fi

# Yazi wrapper: press 'q' to quit & cd into the directory, 'Q' to quit without cd
if command -v yazi >/dev/null 2>&1; then
    y() {
        local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
        yazi "$@" --cwd-file="$tmp"
        if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
            builtin cd -- "$cwd"
        fi
        rm -f -- "$tmp"
    }
fi
